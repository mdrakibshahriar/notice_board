import 'package:easy_localization/easy_localization.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../domain/entities/notice.dart';

class NoticeCard extends StatelessWidget {
  const NoticeCard({super.key, required this.notice, required this.serverTime});

  final Notice notice;
  final DateTime serverTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontWeight: notice.isRead ? FontWeight.normal : FontWeight.bold,
    );
    final category = context.tr('categories.${notice.category}');
    final publishedTime = _relativeTime(
      context,
      notice.publishedAt,
      serverTime,
    );

    return Opacity(
      key: ValueKey('notice-read-state-${notice.id}'),
      opacity: notice.isRead ? 0.42 : 1,
      child: Card(
        elevation: 2,
        key: ValueKey('notice-card-${notice.id}'),
        color: theme.colorScheme.surface,
        child: ListTile(
          onTap: () {
            context.goNamed('detailed_notice', extra: notice);
          },
          key: ValueKey('notice-tile-${notice.id}'),
          contentPadding: EdgeInsets.symmetric(
            horizontal: spacing.md,
            vertical: spacing.xs,
          ),
          leading: ClipRRect(
            key: ValueKey('notice-thumbnail-${notice.id}'),
            borderRadius: BorderRadius.circular(spacing.sm),
            child: Container(
              width: spacing.lg * 2,
              height: spacing.lg * 2,
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              child: Icon(
                _categoryIcon(notice.category),
                color: theme.colorScheme.primary,
                size: spacing.lg,
              ),
            ),
          ),
          title: Text(
            context.locale.languageCode == 'bn'
                ? notice.titleBn
                : notice.titleEn,
            style: titleStyle,
          ),
          subtitle: Row(
            children: [
              Flexible(
                child: Text(
                  publishedTime,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.xs),
                child: Icon(
                  Icons.circle,
                  size: spacing.xs,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Flexible(
                child: Text(
                  category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          trailing: notice.isRead
              ? null
              : Text(
                  context.tr('notices.new'),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'classes' => Icons.school_outlined,
      'exams' => Icons.assignment_outlined,
      _ => Icons.campaign_outlined,
    };
  }
}

String _relativeTime(
  BuildContext context,
  DateTime publishedAt,
  DateTime serverTime,
) {
  final elapsed = serverTime.difference(publishedAt);
  if (elapsed.isNegative) {
    return context.tr('relativeTime.justNow');
  }
  if (elapsed.inDays > 0) {
    return context.plural(
      'relativeTime.daysAgo',
      elapsed.inDays,
      args: ['${elapsed.inDays}'],
    );
  }
  if (elapsed.inHours > 0) {
    return context.plural(
      'relativeTime.hoursAgo',
      elapsed.inHours,
      args: ['${elapsed.inHours}'],
    );
  }
  if (elapsed.inMinutes > 0) {
    return context.plural(
      'relativeTime.minutesAgo',
      elapsed.inMinutes,
      args: ['${elapsed.inMinutes}'],
    );
  }
  return context.tr('relativeTime.justNow');
}
