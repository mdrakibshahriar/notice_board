import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';

class NoticeLoadingList extends StatelessWidget {
  const NoticeLoadingList({super.key});

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.all(spacing.md),
      itemCount: 6,
      separatorBuilder: (context, index) => SizedBox(height: spacing.sm),
      itemBuilder: (context, index) =>
          _NoticeSkeleton(key: ValueKey('notice-skeleton-$index')),
    );
  }
}

class _NoticeSkeleton extends StatelessWidget {
  const _NoticeSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final baseColor = theme.colorScheme.surfaceContainerHighest;

    return Card(
      color: theme.colorScheme.surface,
      child: Padding(
        padding: EdgeInsets.all(spacing.md),
        child: Row(
          spacing: spacing.md,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: spacing.lg * 2,
              width: spacing.lg * 2,
              decoration: BoxDecoration(
                color: baseColor,
                borderRadius: BorderRadius.circular(spacing.sm),
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: spacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: spacing.sm,
                  children: [
                    _SkeletonBar(
                      widthFactor: 0.85,
                      height: spacing.sm,
                      color: baseColor,
                      spacing: spacing,
                    ),
                    _SkeletonBar(
                      widthFactor: 0.45,
                      height: spacing.sm,
                      color: baseColor,
                      spacing: spacing,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SkeletonBar extends StatelessWidget {
  const _SkeletonBar({
    required this.widthFactor,
    required this.height,
    required this.color,
    required this.spacing,
  });

  final double widthFactor;
  final double height;
  final Color color;
  final AppSpacing spacing;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      alignment: Alignment.centerLeft,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(spacing.xs),
        ),
      ),
    );
  }
}

class FirstLoadError extends StatelessWidget {
  const FirstLoadError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_outlined,
              size: spacing.lg * 2,
              color: theme.colorScheme.error,
            ),
            SizedBox(height: spacing.md),
            Text(
              context.tr('errors.loadTitle'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: spacing.xs),
            Text(
              context.tr('errors.loadMessage'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            SizedBox(height: spacing.md),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: Text(context.tr('actions.retry')),
            ),
          ],
        ),
      ),
    );
  }
}
