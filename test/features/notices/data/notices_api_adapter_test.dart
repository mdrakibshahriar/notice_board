import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:notice_board/core/mock_failure_switch.dart';
import 'package:notice_board/core/read_flags_storage.dart';
import 'package:notice_board/features/notices/data/datasources/notices_api_adapter.dart';
import 'package:notice_board/features/notices/data/repositories/notices_repository_impl.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('notices mock API', () {
    late MemoryReadFlagsStorage storage;
    late DebugFailureSwitch failureSwitch;
    late List<Duration> delays;
    late Dio dio;

    setUp(() {
      storage = MemoryReadFlagsStorage();
      failureSwitch = DebugFailureSwitch();
      delays = [];
      dio = Dio()
        ..httpClientAdapter = NoticesMockAdapter(
          storage: storage,
          failureSwitch: failureSwitch,
          checkConnectivity: () async => [ConnectivityResult.wifi],
          delay: (duration) async {
            delays.add(duration);
          },
        );
    });

    tearDown(() {
      dio.close(force: true);
    });

    test(
      'GET /notices returns all 12 notices and a local 8 PM server time',
      () async {
        final beforeRequest = DateTime.now();
        final response = await dio.get<Map<String, dynamic>>('/notices');
        final data = response.data!;
        final serverTime = DateTime.parse(data['server_time'] as String);

        expect(response.statusCode, 200);
        expect(data['notices'], hasLength(12));
        expect(
          serverTime,
          DateTime(
            beforeRequest.year,
            beforeRequest.month,
            beforeRequest.day,
            20,
          ),
        );
        expect(delays, [mockNoticesResponseDelay]);
      },
    );

    test('GET /notices?filter=unread returns only unread notices', () async {
      final response = await dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: {'filter': 'unread'},
      );
      final notices = response.data!['notices'] as List<dynamic>;

      expect(notices, isNotEmpty);
      expect(
        notices.every(
          (notice) => (notice as Map<String, dynamic>)['is_read'] == false,
        ),
        isTrue,
      );
    });

    test(
      'repository converts time-only publication values using server time',
      () async {
        final feed = await NoticesRepositoryImpl(dio).getNotices();
        final serverTime = feed.serverTime;
        final notice = feed.notices.first;

        expect(notice.publishedAt.year, serverTime.year);
        expect(notice.publishedAt.month, serverTime.month);
        expect(notice.publishedAt.day, serverTime.day);
        expect(notice.publishedAt.hour, 9);
        expect(notice.publishedAt.minute, 45);
        final previousDayNotice = feed.notices.singleWhere(
          (item) => item.id == 'n_008',
        );
        expect(
          previousDayNotice.publishedAt,
          DateTime(
            serverTime.year,
            serverTime.month,
            serverTime.day - 2,
            12,
            10,
          ),
        );
      },
    );

    test(
      'POST /notices/{id}/read updates memory and persistent flags',
      () async {
        final result = await dio.post<Map<String, dynamic>>(
          '/notices/n_001/read',
        );
        expect(result.data, {'id': 'n_001', 'is_read': true});

        final restartedDio = Dio()
          ..httpClientAdapter = NoticesMockAdapter(
            storage: storage,
            failureSwitch: failureSwitch,
            checkConnectivity: () async => [ConnectivityResult.wifi],
            delay: (duration) async {
              delays.add(duration);
            },
          );
        addTearDown(() => restartedDio.close(force: true));
        final response = await restartedDio.get<Map<String, dynamic>>(
          '/notices',
        );
        final notices = response.data!['notices'] as List<dynamic>;
        final updated = notices.cast<Map<String, dynamic>>().singleWhere(
          (notice) => notice['id'] == 'n_001',
        );

        expect(updated['is_read'], isTrue);
        expect(storage.flags!['n_001'], isTrue);
      },
    );

    test(
      'POST /notices/read-all returns changed count and persists flags',
      () async {
        final response = await dio.post<Map<String, dynamic>>(
          '/notices/read-all',
        );
        final result = response.data!;
        final updated = await dio.get<Map<String, dynamic>>('/notices');
        final notices = updated.data!['notices'] as List<dynamic>;

        expect(result['updated'], 6);
        expect(
          notices.every(
            (notice) => (notice as Map<String, dynamic>)['is_read'] == true,
          ),
          isTrue,
        );
        expect(storage.flags!.length, 12);
      },
    );

    test('fail-once switch fails one request and then clears', () async {
      failureSwitch.failNextRequest();

      await expectLater(
        dio.get<Map<String, dynamic>>('/notices'),
        throwsA(
          isA<DioException>().having(
            (error) => error.response?.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
      final response = await dio.get<Map<String, dynamic>>('/notices');

      expect(response.statusCode, 200);
      expect(failureSwitch.isArmed, isFalse);
    });

    test('failed save does not persist or change read flags', () async {
      failureSwitch.failNextRequest();

      await expectLater(
        dio.post<Map<String, dynamic>>('/notices/n_001/read'),
        throwsA(isA<DioException>()),
      );
      expect(storage.flags, isNull);

      final response = await dio.get<Map<String, dynamic>>('/notices');
      final notices = response.data!['notices'] as List<dynamic>;
      final unchanged = notices.cast<Map<String, dynamic>>().singleWhere(
        (notice) => notice['id'] == 'n_001',
      );
      expect(unchanged['is_read'], isFalse);
    });

    test('offline requests fail with a connection error', () async {
      final offlineDio = Dio()
        ..httpClientAdapter = NoticesMockAdapter(
          storage: storage,
          failureSwitch: failureSwitch,
          checkConnectivity: () async => [ConnectivityResult.none],
          delay: (duration) async {
            delays.add(duration);
          },
        );
      addTearDown(() => offlineDio.close(force: true));

      final requests = [
        () => offlineDio.get<Map<String, dynamic>>('/notices'),
        () => offlineDio.get<Map<String, dynamic>>(
          '/notices',
          queryParameters: {'filter': 'unread'},
        ),
        () => offlineDio.post<Map<String, dynamic>>('/notices/n_001/read'),
        () => offlineDio.post<Map<String, dynamic>>('/notices/read-all'),
      ];
      for (final request in requests) {
        await expectLater(
          request(),
          throwsA(
            isA<DioException>().having(
              (error) => error.type,
              'type',
              DioExceptionType.connectionError,
            ),
          ),
        );
      }
      expect(delays, isEmpty);
    });
  });
}

class MemoryReadFlagsStorage implements ReadFlagsStorage {
  Map<String, bool>? flags;

  @override
  Future<Map<String, bool>?> loadReadFlags() async =>
      flags == null ? null : Map<String, bool>.from(flags!);

  @override
  Future<void> saveReadFlags(Map<String, bool> flags) async {
    this.flags = Map<String, bool>.from(flags);
  }
}
