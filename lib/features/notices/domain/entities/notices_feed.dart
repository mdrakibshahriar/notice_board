import 'package:freezed_annotation/freezed_annotation.dart';

import 'notice.dart';

part 'notices_feed.freezed.dart';

@freezed
sealed class NoticesFeed with _$NoticesFeed {
  const factory NoticesFeed({
    required DateTime serverTime,
    required List<Notice> notices,
  }) = _NoticesFeed;
}
