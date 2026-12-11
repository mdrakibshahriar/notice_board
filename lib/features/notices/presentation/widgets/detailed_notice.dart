import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notice_board/app/theme.dart';
import 'package:notice_board/features/notices/domain/entities/notice.dart';
import 'package:notice_board/features/notices/presentation/controller/notices_controller.dart';

class DetailedNotice extends ConsumerStatefulWidget {
  const DetailedNotice({super.key, required this.notice});

  final Notice notice;

  @override
  ConsumerState<DetailedNotice> createState() => _DetailedNoticeState();
}

class _DetailedNoticeState extends ConsumerState<DetailedNotice> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_markAsRead());
    });
  }

  Future<void> _markAsRead() async {
    final markedRead = await ref
        .read(noticesControllerProvider.notifier)
        .markRead(widget.notice.id);
    if (!mounted || markedRead) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(context.tr('errors.markReadFailed')),
        action: SnackBarAction(
          label: context.tr('actions.retry'),
          onPressed: () => unawaited(_markAsRead()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = theme.extension<AppSpacing>()!;
    final isBangla = context.locale.languageCode == 'bn';
    final notice = widget.notice;
    final title = isBangla ? notice.titleBn : notice.titleEn;
    final body = isBangla ? notice.bodyBn : notice.bodyEn;
    final category = context.tr('categories.${notice.category}');
    final publishedTime = MaterialLocalizations.of(context)
        .formatTimeOfDay(TimeOfDay.fromDateTime(notice.publishedAt));

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('notices.detailTitle'))),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: theme.colorScheme.primaryContainer,
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: spacing.lg * 3,
                      height: spacing.lg * 3,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        borderRadius: BorderRadius.circular(spacing.md),
                      ),
                      child: Icon(
                        _categoryIcon(notice.category),
                        color: theme.colorScheme.onPrimary,
                        size: spacing.lg * 1.5,
                      ),
                    ),
                    SizedBox(height: spacing.md),
                    Chip(
                      avatar: Icon(
                        _categoryIcon(notice.category),
                        size: spacing.md,
                        color: theme.colorScheme.primary,
                      ),
                      label: Text(category),
                    ),
                    SizedBox(height: spacing.sm),
                    Text(title, style: theme.textTheme.headlineSmall),
                    SizedBox(height: spacing.md),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_outlined,
                          size: spacing.md,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        SizedBox(width: spacing.xs),
                        Text(
                          context.tr(
                            'notices.publishedAt',
                            args: [publishedTime],
                          ),
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: spacing.md),
            Card(
              child: Padding(
                padding: EdgeInsets.all(spacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('notices.message'),
                      style: theme.textTheme.titleMedium,
                    ),
                    SizedBox(height: spacing.sm),
                    Text(body, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
            ),
          ],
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
