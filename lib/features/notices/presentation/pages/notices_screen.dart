import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../../../core/mock_failure_switch.dart';
import '../../domain/value_objects/notice_filter.dart';
import '../controller/notices_controller.dart';
import '../state/notices_view_state.dart';
import '../widgets/notice_filters.dart';
import '../widgets/notice_list.dart';
import '../widgets/notice_loading_states.dart';

enum _DebugMenuAction { failNextRequest }

class NoticesScreen extends ConsumerStatefulWidget {
  const NoticesScreen({super.key});

  @override
  ConsumerState<NoticesScreen> createState() => _NoticesScreenState();
}

class _NoticesScreenState extends ConsumerState<NoticesScreen> {
  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final noticesState = ref.watch(noticesControllerProvider);
    final viewState = noticesState.value;
    final selectedFilter = viewState?.selectedFilter ?? NoticeFilter.all;
    final unreadCount = viewState?.unreadCount ?? 0;
    final canMarkAllRead =
        viewState != null &&
        unreadCount > 0 &&
        !viewState.isMarkingAllRead &&
        !viewState.hasPendingReadSaves;
    final chooseLanguageLabel = context.tr('language.choose');
    final englishLabel = context.tr('language.english');
    final banglaLabel = context.tr('language.bangla');
    final markAllReadLabel = context.tr(
      MediaQuery.sizeOf(context).width < 360
          ? 'actions.markAllReadCompact'
          : 'actions.markAllRead',
    );
    final debugMenuLabel = context.tr('debug.menu');
    final failNextLabel = context.tr('debug.failNext');
    final failureArmedMessage = context.tr('debug.failureArmed');

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.onPrimary,
      appBar: AppBar(
        title: Text(context.tr('app.title')),
        actions: [
          TextButton(
            key: const ValueKey('mark-all-read-button'),
            onPressed: canMarkAllRead ? () => unawaited(_markAllRead()) : null,
            child: Text(markAllReadLabel),
          ),
          PopupMenuButton<Locale>(
            tooltip: chooseLanguageLabel,
            onSelected: context.setLocale,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: const Locale('en'),
                child: Text(englishLabel),
              ),
              PopupMenuItem(
                value: const Locale('bn'),
                child: Text(banglaLabel),
              ),
            ],
          ),
          // if (kDebugMode)
          //   PopupMenuButton<_DebugMenuAction>(
          //     tooltip: debugMenuLabel,
          //     onSelected: (_) {
          //       ref.read(debugFailureSwitchProvider).failNextRequest();
          //       ScaffoldMessenger.of(context)
          //           .showSnackBar(SnackBar(content: Text(failureArmedMessage)));
          //     },
          //     itemBuilder: (_) => [
          //       PopupMenuItem(
          //         value: _DebugMenuAction.failNextRequest,
          //         child: Text(failNextLabel),
          //       ),
          //     ],
          //     icon: const Icon(Icons.bug_report_outlined),
          //   ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.only(top: spacing.md),
        child: Column(
          children: [
            NoticeFilters(
              selectedFilter: selectedFilter,
              unreadCount: unreadCount,
              onSelected: ref
                  .read(noticesControllerProvider.notifier)
                  .selectFilter,
            ),
            SizedBox(height: spacing.sm),
            Expanded(
              child: viewState == null
                  ? noticesState.hasError
                        ? FirstLoadError(
                            onRetry: () => ref
                                .read(noticesControllerProvider.notifier)
                                .retry(),
                          )
                        : const NoticeLoadingList()
                  : NoticeList(viewState: viewState, onRefresh: _refresh),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _refresh() async {
    final refreshed = await ref
        .read(noticesControllerProvider.notifier)
        .refresh();
    if (!mounted || refreshed) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.tr('errors.refreshFailed'))));
  }

  Future<void> _markAllRead() async {
    final markedRead = await ref
        .read(noticesControllerProvider.notifier)
        .markAllRead();
    if (!mounted || markedRead) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('errors.markAllReadFailed')),
        action: SnackBarAction(
          label: context.tr('actions.retry'),
          onPressed: () => unawaited(_markAllRead()),
        ),
      ),
    );
  }
}
