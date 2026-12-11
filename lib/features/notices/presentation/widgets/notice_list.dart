import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../domain/value_objects/notice_filter.dart';
import '../state/notices_view_state.dart';
import 'notice_card.dart';

class NoticeList extends StatelessWidget {
  const NoticeList({
    super.key,
    required this.viewState,
    required this.onRefresh,
  });

  final NoticesViewState viewState;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    final notices = viewState.visibleNotices;
    final emptyMessage = viewState.selectedFilter == NoticeFilter.unread
        ? context.tr('notices.allCaughtUp')
        : viewState.feed.notices.isEmpty &&
              viewState.selectedFilter == NoticeFilter.all
        ? context.tr('notices.empty')
        : context.tr('notices.noMatches');

    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          color: Theme.of(context).colorScheme.primary,
          onRefresh: onRefresh,
          child: ListView.separated(
            key: const ValueKey('notice-list'),
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(spacing.md),
            itemCount: notices.isEmpty ? 1 : notices.length,
            separatorBuilder: (context, index) => SizedBox(height: spacing.sm),
            itemBuilder: (context, index) {
              if (notices.isEmpty) {
                return NoticeEmptyState(
                  height: constraints.maxHeight,
                  message: emptyMessage,
                );
              }
              return NoticeCard(
                notice: notices[index],
                serverTime: viewState.feed.serverTime,
              );
            },
          ),
        );
      },
    );
  }
}

class NoticeEmptyState extends StatelessWidget {
  const NoticeEmptyState({
    super.key,
    required this.height,
    required this.message,
  });

  final double height;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      height: height,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                color: theme.primaryColorLight,
                borderRadius: BorderRadius.circular(50),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(45),
                child: const Icon(Icons.campaign_outlined, size: 50),
              ),
            ),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            Text(
              'New notices from your school\nshow up here',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
