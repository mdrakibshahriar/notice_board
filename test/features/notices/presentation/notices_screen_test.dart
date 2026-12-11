import 'dart:async';
import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:notice_board/app/theme.dart';
import 'package:notice_board/core/mock_failure_switch.dart';
import 'package:notice_board/features/notices/domain/entities/notice.dart';
import 'package:notice_board/features/notices/domain/entities/notices_feed.dart';
import 'package:notice_board/features/notices/domain/repositories/notices_repository.dart';
import 'package:notice_board/features/notices/domain/providers/notices_repository_provider.dart';
import 'package:notice_board/features/notices/presentation/controller/notices_controller.dart';
import 'package:notice_board/features/notices/presentation/pages/notices_screen.dart';
import 'package:notice_board/features/notices/presentation/widgets/detailed_notice.dart';

late Map<String, Map<String, dynamic>> _translations;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    _translations = {
      'en': jsonDecode(
        await rootBundle.loadString('assets/translations/en.json'),
      ) as Map<String, dynamic>,
      'bn': jsonDecode(
        await rootBundle.loadString('assets/translations/bn.json'),
      ) as Map<String, dynamic>,
    };
  });

  testWidgets('shows skeletons until notices load and displays unread cues', (
    tester,
  ) async {
    final completer = Completer<NoticesFeed>();
    final repository = _FakeNoticesRepository((_) => completer.future);
    await _pumpApp(tester, repository);

    expect(find.byKey(const ValueKey('notice-skeleton-0')), findsOneWidget);

    completer.complete(_feed());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.byKey(const ValueKey('category-chip-classes')), findsOneWidget);
    expect(find.byKey(const ValueKey('notice-tile-n_001')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notice-thumbnail-n_001')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('notice-tile-n_002')), findsOneWidget);
    expect(find.text('30 minutes ago'), findsOneWidget);
    expect(find.text('Holiday notice'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);

    final timeRect = tester.getRect(find.text('30 minutes ago'));
    final categoryRect = tester.getRect(
      find.descendant(
        of: find.byKey(const ValueKey('notice-tile-n_001')),
        matching: find.text('Classes'),
      ),
    );
    expect(timeRect.left, lessThan(categoryRect.left));

    final readState = tester.widget<Opacity>(
      find.byKey(const ValueKey('notice-read-state-n_002')),
    );
    expect(readState.opacity, 0.42);
  });

  testWidgets('shows empty and unread caught-up states using local filters', (
    tester,
  ) async {
    final repository = _FakeNoticesRepository((_) async => _feed(notices: []));
    await _pumpApp(tester, repository);

    expect(find.text('No notices yet.'), findsOneWidget);
    await tester.tap(find.text('Unread'));
    await _pumpFrames(tester);

    expect(find.text("You're all caught up."), findsOneWidget);
    expect(repository.loadCount, 1);
  });

  testWidgets('mark all read updates notices and disables while saving', (
    tester,
  ) async {
    final completer = Completer<int>();
    final repository = _FakeNoticesRepository((_) async => _feed())
      ..onMarkAllRead = () => completer.future;
    await _pumpApp(tester, repository);

    final button = find.byKey(const ValueKey('mark-all-read-button'));
    expect(tester.widget<TextButton>(button).onPressed, isNotNull);

    await tester.tap(button);
    await tester.pump();

    expect(repository.markAllReadCallCount, 1);
    expect(tester.widget<TextButton>(button).onPressed, isNull);
    expect(find.text('New'), findsNothing);

    completer.complete(1);
    await _pumpFrames(tester);

    expect(tester.widget<TextButton>(button).onPressed, isNull);
  });

  testWidgets('mark all read is disabled when there are no unread notices', (
    tester,
  ) async {
    final feed = _feed(
      notices: _feed().notices
          .map((notice) => notice.copyWith(isRead: true))
          .toList(),
    );
    final repository = _FakeNoticesRepository((_) async => feed);
    await _pumpApp(tester, repository);

    expect(
      tester
          .widget<TextButton>(
            find.byKey(const ValueKey('mark-all-read-button')),
          )
          .onPressed,
      isNull,
    );
    expect(repository.markAllReadCallCount, 0);
  });

  testWidgets('failed mark-all rolls back and offers retry', (tester) async {
    final repository = _FakeNoticesRepository(
      (_) async => _feed(),
      failNextMarkAllRead: true,
    );
    await _pumpApp(tester, repository);

    await tester.tap(find.byKey(const ValueKey('mark-all-read-button')));
    await _pumpFrames(tester);

    expect(find.text("Couldn't mark all notices as read."), findsOneWidget);
    expect(find.text('New'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await _pumpFrames(tester);

    expect(repository.markAllReadCallCount, 2);
    expect(find.text('New'), findsNothing);
  });

  testWidgets('category chips filter loaded notices without reloading', (
    tester,
  ) async {
    final repository = _FakeNoticesRepository((_) async => _feed());
    await _pumpApp(tester, repository);

    expect(find.byKey(const ValueKey('category-chip-all')), findsNothing);
    expect(find.byKey(const ValueKey('category-chip-classes')), findsOneWidget);
    expect(find.byKey(const ValueKey('category-chip-exams')), findsOneWidget);
    expect(find.byKey(const ValueKey('category-chip-general')), findsOneWidget);
    _expectOnlySelectedChip(tester, const ValueKey('filter-chip-all'));

    await tester.tap(find.byKey(const ValueKey('category-chip-classes')));
    await _pumpFrames(tester);

    _expectOnlySelectedChip(tester, const ValueKey('category-chip-classes'));
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('Holiday notice'), findsNothing);
    expect(repository.loadCount, 1);

    await tester.tap(find.byKey(const ValueKey('category-chip-general')));
    await _pumpFrames(tester);

    _expectOnlySelectedChip(tester, const ValueKey('category-chip-general'));
    expect(find.text('Holiday notice'), findsOneWidget);
    expect(find.text('Class rescheduled'), findsNothing);
    expect(repository.loadCount, 1);

    await tester.tap(find.text('Unread'));
    await _pumpFrames(tester);

    _expectOnlySelectedChip(tester, const ValueKey('filter-chip-unread'));
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('Holiday notice'), findsNothing);
    expect(repository.loadCount, 1);

    await tester.tap(find.byKey(const ValueKey('category-chip-general')));
    await _pumpFrames(tester);

    _expectOnlySelectedChip(tester, const ValueKey('category-chip-general'));
    expect(find.text('Class rescheduled'), findsNothing);
    expect(find.text('Holiday notice'), findsOneWidget);
    expect(repository.loadCount, 1);

    await tester.tap(find.text('All'));
    await _pumpFrames(tester);

    _expectOnlySelectedChip(tester, const ValueKey('filter-chip-all'));
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('Holiday notice'), findsOneWidget);
    expect(repository.loadCount, 1);
  });

  testWidgets('detail localizes notice and marks it read when opened', (
    tester,
  ) async {
    final notice = _feed().notices.first;
    final repository = _FakeNoticesRepository((_) async => _feed());

    await _pumpApp(
      tester,
      repository,
      home: DetailedNotice(notice: notice),
      startLocale: const Locale('bn'),
    );

    expect(find.text('নোটিসের বিস্তারিত'), findsOneWidget);
    expect(find.text(notice.titleBn), findsOneWidget);
    expect(find.text(notice.bodyBn), findsOneWidget);
    expect(find.text('ক্লাস'), findsOneWidget);
    expect(repository.markReadCallCount, 1);
    final controller = ProviderScope.containerOf(
      tester.element(find.byType(DetailedNotice)),
    );
    expect(
      controller
          .read(noticesControllerProvider)
          .requireValue
          .feed
          .notices
          .firstWhere((item) => item.id == notice.id)
          .isRead,
      isTrue,
    );
  });

  testWidgets('opening an already-read notice does not send a save', (
    tester,
  ) async {
    final notice = _feed().notices.last;
    final repository = _FakeNoticesRepository((_) async => _feed());

    await _pumpApp(tester, repository, home: DetailedNotice(notice: notice));

    expect(repository.markReadCallCount, 0);
  });

  testWidgets('failed read save rolls back and offers retry', (tester) async {
    final notice = _feed().notices.first;
    final repository = _FakeNoticesRepository(
      (_) async => _feed(),
      failNextMarkRead: true,
    );

    await _pumpApp(tester, repository, home: DetailedNotice(notice: notice));

    expect(find.text("Couldn't mark this notice as read."), findsOneWidget);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(DetailedNotice)),
    );
    expect(
      container
          .read(noticesControllerProvider)
          .requireValue
          .feed
          .notices
          .firstWhere((item) => item.id == notice.id)
          .isRead,
      isFalse,
    );

    await tester.tap(find.text('Retry'));
    await _pumpFrames(tester);

    expect(repository.markReadCallCount, 2);
    expect(
      container
          .read(noticesControllerProvider)
          .requireValue
          .feed
          .notices
          .firstWhere((item) => item.id == notice.id)
          .isRead,
      isTrue,
    );
  });

  testWidgets('refresh keeps the selected filter in controller state', (
    tester,
  ) async {
    final repository = _FakeNoticesRepository((_) async => _feed());
    await _pumpApp(tester, repository);

    await tester.tap(find.byKey(const ValueKey('category-chip-classes')));
    await _pumpFrames(tester);
    await tester.drag(
      find.byKey(const ValueKey('notice-list')),
      const Offset(0, 400),
    );
    await _pumpFrames(tester);

    _expectOnlySelectedChip(tester, const ValueKey('category-chip-classes'));
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('Holiday notice'), findsNothing);
    expect(repository.loadCount, 2);
  });

  testWidgets('filter chips wrap onto another line on narrow screens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final repository = _FakeNoticesRepository((_) async => _feed(notices: []));
    await _pumpApp(tester, repository);

    final allChip = tester.getRect(
      find.byKey(const ValueKey('filter-chip-all')),
    );
    final unreadChip = tester.getRect(
      find.byKey(const ValueKey('filter-chip-unread')),
    );
    final classesChip = tester.getRect(
      find.byKey(const ValueKey('category-chip-classes')),
    );

    expect(unreadChip.top, allChip.top);
    expect(classesChip.top, greaterThan(unreadChip.top));
  });

  testWidgets('first-load error offers Retry and recovers', (tester) async {
    final repository = _FakeNoticesRepository((call) {
      if (call == 1) {
        throw StateError('internal test error');
      }
      return Future.value(_feed());
    });
    await _pumpApp(tester, repository);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('internal test error'), findsNothing);

    await tester.tap(find.text('Retry'));
    await _pumpFrames(tester);

    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('failed refresh preserves notices and shows a generic message', (
    tester,
  ) async {
    final repository = _FakeNoticesRepository((call) {
      if (call > 1) {
        throw StateError('internal refresh error');
      }
      return Future.value(_feed());
    });
    await _pumpApp(tester, repository);

    await tester.drag(
      find.byKey(const ValueKey('notice-list')),
      const Offset(0, 400),
    );
    await _pumpFrames(tester);

    expect(
      find.text("Couldn't refresh notices. Your list is unchanged."),
      findsOneWidget,
    );
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('internal refresh error'), findsNothing);
  });

  testWidgets('debug menu arms the fail-once switch', (tester) async {
    final failureSwitch = DebugFailureSwitch();
    await _pumpApp(
      tester,
      _FakeNoticesRepository((_) async => _feed()),
      failureSwitch: failureSwitch,
    );

    await tester.tap(find.byTooltip('Debug options'));
    await _pumpFrames(tester);
    await tester.tap(find.text('Fail the next request once'));
    await _pumpFrames(tester);

    expect(failureSwitch.isArmed, isTrue);
    expect(find.text('The next load or save will fail once.'), findsOneWidget);
  });
}

Future<void> _pumpApp(
  WidgetTester tester,
  NoticesRepository repository, {
  DebugFailureSwitch? failureSwitch,
  Widget? home,
  Locale startLocale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      saveLocale: false,
      assetLoader: _TestAssetLoader(_translations),
      child: Builder(
        builder: (context) => ProviderScope(
          overrides: [
            noticesRepositoryProvider.overrideWithValue(repository),
            debugFailureSwitchProvider.overrideWithValue(
              failureSwitch ?? DebugFailureSwitch(),
            ),
          ],
          child: MaterialApp(
            home: home ?? const NoticesScreen(),
            theme: lightTheme,
            locale: context.locale,
            supportedLocales: context.supportedLocales,
            localizationsDelegates: [
              context.localizationDelegates.first,
              ...GlobalMaterialLocalizations.delegates,
            ],
          ),
        ),
      ),
    ),
  );
  await _pumpFrames(tester);
  expect(tester.takeException(), isNull);
}

Future<void> _pumpFrames(
  WidgetTester tester, {
  Duration frameDuration = const Duration(milliseconds: 100),
}) async {
  for (var frame = 0; frame < 5; frame++) {
    await tester.pump(frameDuration);
  }
}

void _expectOnlySelectedChip(
  WidgetTester tester,
  ValueKey<String> selectedKey,
) {
  final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));
  expect(chips.where((chip) => chip.selected), hasLength(1));
  expect(tester.widget<ChoiceChip>(find.byKey(selectedKey)).selected, isTrue);
}

class _TestAssetLoader extends AssetLoader {
  const _TestAssetLoader(this.translations);

  final Map<String, Map<String, dynamic>> translations;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    return translations[locale.languageCode];
  }
}

NoticesFeed _feed({List<Notice>? notices}) {
  return NoticesFeed(
    serverTime: DateTime(2026, 12, 11, 20),
    notices:
        notices ??
        [
          Notice(
            id: 'n_001',
            category: 'classes',
            titleEn: 'Class rescheduled',
            titleBn: 'ক্লাসের সময় পরিবর্তন',
            bodyEn: "Tomorrow's Math class moves from 4 PM to 5 PM.",
            bodyBn: 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
            publishedAt: DateTime(2026, 12, 11, 19, 30),
            isRead: false,
          ),
          Notice(
            id: 'n_002',
            category: 'general',
            titleEn: 'Holiday notice',
            titleBn: 'ছুটির বিজ্ঞপ্তি',
            bodyEn: 'Classes will be off on Monday for the national holiday.',
            bodyBn: 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
            publishedAt: DateTime(2026, 12, 11, 18),
            isRead: true,
          ),
        ],
  );
}

class _FakeNoticesRepository implements NoticesRepository {
  _FakeNoticesRepository(
    this._load, {
    this.failNextMarkRead = false,
    this.failNextMarkAllRead = false,
  });

  final Future<NoticesFeed> Function(int call) _load;
  int loadCount = 0;
  int markReadCallCount = 0;
  int markAllReadCallCount = 0;
  bool failNextMarkRead;
  bool failNextMarkAllRead;
  Future<int> Function()? onMarkAllRead;

  @override
  Future<NoticesFeed> getNotices({bool unreadOnly = false}) {
    loadCount++;
    return _load(loadCount);
  }

  @override
  Future<void> markRead(String noticeId) async {
    markReadCallCount++;
    if (failNextMarkRead) {
      failNextMarkRead = false;
      throw StateError('internal test error');
    }
  }

  @override
  Future<int> markAllRead() async {
    markAllReadCallCount++;
    if (failNextMarkAllRead) {
      failNextMarkAllRead = false;
      throw StateError('internal test error');
    }
    return await (onMarkAllRead?.call() ?? Future<int>.value(1));
  }
}
