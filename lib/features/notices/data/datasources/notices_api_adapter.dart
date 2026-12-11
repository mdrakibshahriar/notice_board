import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import '../../../../core/mock_failure_switch.dart';
import '../../../../core/read_flags_storage.dart';
import '../models/notice_dto.dart';

const mockNoticesResponseDelay = Duration(seconds: 5);

typedef ConnectivityCheck = Future<List<ConnectivityResult>> Function();
typedef MockResponseDelay = Future<void> Function(Duration duration);

class NoticesMockAdapter implements HttpClientAdapter {
  NoticesMockAdapter({
    required this.storage,
    required this.failureSwitch,
    required this.checkConnectivity,
    AssetBundle? assetBundle,
    MockResponseDelay? delay,
  }) : _assetBundle = assetBundle ?? rootBundle,
       _delay = delay ?? ((duration) => Future<void>.delayed(duration));

  static const _assetPath = 'assets/mock/notices.json';
  static final _readPath = RegExp(r'^/notices/([^/]+)/read$');

  final ReadFlagsStorage storage;
  final DebugFailureSwitch failureSwitch;
  final ConnectivityCheck checkConnectivity;
  final AssetBundle _assetBundle;
  final MockResponseDelay _delay;
  Future<List<NoticeDto>>? _noticesFuture;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final connectivity = await checkConnectivity();
    if (connectivity.isEmpty ||
        connectivity.contains(ConnectivityResult.none)) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'The device is offline.',
      );
    }

    await _delay(mockNoticesResponseDelay);

    final path = options.uri.path;
    if (options.method == 'GET' && path == '/notices' ||
        options.method == 'POST' && path == '/notices/read-all' ||
        options.method == 'POST' && _readPath.hasMatch(path)) {
      if (failureSwitch.consumeFailure()) {
        throw _serverError(options, 'Mock request failed once.');
      }
    }

    if (options.method == 'GET' && path == '/notices') {
      return _getNotices(options);
    }
    if (options.method == 'POST' && path == '/notices/read-all') {
      return _markAllRead(options);
    }
    if (options.method == 'POST' && _readPath.hasMatch(path)) {
      final id = _readPath.firstMatch(path)!.group(1)!;
      return _markRead(options, id);
    }
    return _jsonResponse(options, 404, {'error': 'Not found'});
  }

  Future<ResponseBody> _getNotices(RequestOptions options) async {
    final notices = await _loadNotices();
    final unreadOnly = options.uri.queryParameters['filter'] == 'unread';
    // Empty-state demo: replace this list with <NoticeDto>[].
    final responseNotices = unreadOnly
        ? notices.where((notice) => !notice.isRead).toList()
        : notices;
    final now = DateTime.now();
    final response = NoticesResponseDto(
      serverTime: DateTime(now.year, now.month, now.day, 20),
      notices: responseNotices,
    );
    return _jsonResponse(options, 200, response.toJson());
  }

  Future<ResponseBody> _markRead(RequestOptions options, String id) async {
    final notices = await _loadNotices();
    final index = notices.indexWhere((notice) => notice.id == id);
    if (index == -1) {
      return _jsonResponse(options, 404, {'error': 'Notice not found'});
    }

    final updatedNotices = [...notices];
    updatedNotices[index] = updatedNotices[index].copyWith(isRead: true);
    await _persistReadFlags(updatedNotices);
    _noticesFuture = Future.value(updatedNotices);
    return _jsonResponse(
      options,
      200,
      NoticeReadResponseDto(id: id, isRead: true).toJson(),
    );
  }

  Future<ResponseBody> _markAllRead(RequestOptions options) async {
    final notices = await _loadNotices();
    final updated = notices.where((notice) => !notice.isRead).length;
    final updatedNotices = notices
        .map((notice) => notice.copyWith(isRead: true))
        .toList();
    await _persistReadFlags(updatedNotices);
    _noticesFuture = Future.value(updatedNotices);
    return _jsonResponse(
      options,
      200,
      NoticesReadAllResponseDto(updated: updated).toJson(),
    );
  }

  Future<List<NoticeDto>> _loadNotices() {
    return _noticesFuture ??= _readNoticesFromAssets();
  }

  Future<List<NoticeDto>> _readNoticesFromAssets() async {
    final decoded = jsonDecode(await _assetBundle.loadString(_assetPath));
    if (decoded is! Map<String, dynamic> || decoded['notices'] is! List) {
      throw const FormatException('Mock notices asset has an invalid shape.');
    }

    final storedFlags = await storage.loadReadFlags();
    final notices = (decoded['notices'] as List).map((value) {
      if (value is! Map<String, dynamic>) {
        throw const FormatException('Mock notice entry is not an object.');
      }
      final notice = NoticeDto.fromJson(value);
      if (storedFlags != null && storedFlags.containsKey(notice.id)) {
        return notice.copyWith(isRead: storedFlags[notice.id]!);
      }
      return notice;
    }).toList();
    _noticesFuture = Future.value(notices);
    return notices;
  }

  Future<void> _persistReadFlags(List<NoticeDto> notices) {
    return storage.saveReadFlags({
      for (final notice in notices) notice.id: notice.isRead,
    });
  }

  ResponseBody _jsonResponse(
    RequestOptions options,
    int statusCode,
    Object body,
  ) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  DioException _serverError(RequestOptions options, String message) {
    return DioException.badResponse(
      statusCode: 500,
      requestOptions: options,
      response: Response(
        requestOptions: options,
        statusCode: 500,
        statusMessage: message,
      ),
    );
  }

  @override
  void close({bool force = false}) {}
}
