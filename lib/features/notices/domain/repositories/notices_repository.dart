import '../entities/notices_feed.dart';

abstract interface class NoticesRepository {
  Future<NoticesFeed> getNotices({bool unreadOnly = false});

  Future<void> markRead(String noticeId);

  Future<int> markAllRead();
}
