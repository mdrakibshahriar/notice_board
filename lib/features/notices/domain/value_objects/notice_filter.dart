import '../entities/notice.dart';

enum NoticeFilter {
  all,
  unread,
  classes,
  exams,
  general;

  bool matches(Notice notice) {
    return switch (this) {
      NoticeFilter.all => true,
      NoticeFilter.unread => !notice.isRead,
      _ => notice.category == name,
    };
  }
}
