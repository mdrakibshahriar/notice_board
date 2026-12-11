import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:notice_board/app/theme.dart';
import 'package:notice_board/core/mock_failure_switch.dart';
import 'package:notice_board/features/notices/domain/entities/notices_feed.dart';
import 'package:notice_board/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_board/features/notices/domain/providers/notices_repository_provider.dart';
import 'package:notice_board/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Task 1 theme uses the brief palette', () {
    expect(primaryColor.toARGB32(), 0xFF0891B2);
    expect(tintColor.toARGB32(), 0xFFE6F6FA);
    expect(inkColor.toARGB32(), 0xFF0F2530);
    expect(errorColor.toARGB32(), 0xFFE5484D);
    expect(appSpacing.md, 16);
  });

  testWidgets('app builds with localization enabled', (tester) async {
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        fallbackLocale: const Locale('en'),
        startLocale: const Locale('en'),
        saveLocale: false,
        child: ProviderScope(
          overrides: [
            noticesRepositoryProvider.overrideWithValue(
              _EmptyNoticesRepository(),
            ),
            debugFailureSwitchProvider.overrideWithValue(DebugFailureSwitch()),
          ],
          child: const NoticeBoardApp(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.takeException(), isNull);
  });
}

class _EmptyNoticesRepository implements NoticesRepository {
  @override
  Future<NoticesFeed> getNotices({bool unreadOnly = false}) async {
    return NoticesFeed(serverTime: DateTime(2026, 12, 11, 20), notices: []);
  }

  @override
  Future<void> markRead(String noticeId) async {}

  @override
  Future<int> markAllRead() async => 0;
}
