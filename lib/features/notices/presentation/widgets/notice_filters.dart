import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme.dart';
import '../../domain/value_objects/notice_filter.dart';

class NoticeFilters extends StatelessWidget {
  const NoticeFilters({
    super.key,
    required this.selectedFilter,
    required this.unreadCount,
    required this.onSelected,
  });

  final NoticeFilter selectedFilter;
  final int unreadCount;
  final ValueChanged<NoticeFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final spacing = Theme.of(context).extension<AppSpacing>()!;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: spacing.md),
      child: Wrap(
        spacing: spacing.sm,
        runSpacing: spacing.xs,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ChoiceChip(
            key: const ValueKey('filter-chip-all'),
            label: Text(context.tr('filters.all')),
            selected: selectedFilter == NoticeFilter.all,
            onSelected: (_) => onSelected(NoticeFilter.all),
            showCheckmark: false,
            visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
            labelPadding: const EdgeInsets.symmetric(horizontal: 4),
            shape: const StadiumBorder(),
          ),
          Badge(
            label: Text('$unreadCount'),
            child: ChoiceChip(
              key: const ValueKey('filter-chip-unread'),
              label: Text(context.tr('filters.unread')),
              selected: selectedFilter == NoticeFilter.unread,
              onSelected: (_) => onSelected(NoticeFilter.unread),
              showCheckmark: false,
              visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
              labelPadding: const EdgeInsets.symmetric(horizontal: 4),
              shape: const StadiumBorder(),
            ),
          ),
          ...NoticeFilter.values
              .where(
                (option) =>
                    option != NoticeFilter.all && option != NoticeFilter.unread,
              )
              .map((option) {
                return ChoiceChip(
                  key: ValueKey('category-chip-${option.name}'),
                  label: Text(context.tr('categories.${option.name}')),
                  selected: selectedFilter == option,
                  onSelected: (_) => onSelected(option),
                  showCheckmark: false,
                  visualDensity: const VisualDensity(
                    horizontal: 0,
                    vertical: -2,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 0,
                  ),
                  labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                  shape: const StadiumBorder(),
                );
              }),
        ],
      ),
    );
  }
}
