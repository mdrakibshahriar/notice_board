import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notices_feed.dart';
import '../../domain/value_objects/notice_filter.dart';

part 'notices_view_state.freezed.dart';

@freezed
sealed class NoticesViewState with _$NoticesViewState {
  const factory NoticesViewState({
    required NoticesFeed feed,
    @Default(NoticeFilter.all) NoticeFilter selectedFilter,
    @Default(false) bool isMarkingAllRead,
    @Default(false) bool hasPendingReadSaves,
  }) = _NoticesViewState;
}

extension NoticesViewStateProperties on NoticesViewState {
  int get unreadCount => feed.notices.where((notice) => !notice.isRead).length;

  List<Notice> get visibleNotices =>
      feed.notices.where(selectedFilter.matches).toList();
}
