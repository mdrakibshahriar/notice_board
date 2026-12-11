import 'package:dio/dio.dart';

import '../../domain/entities/notices_feed.dart';
import '../../domain/repositories/notices_repository.dart';
import '../models/notice_dto.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  const NoticesRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<NoticesFeed> getNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/notices',
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Notices response body is empty.');
    }
    return NoticesResponseDto.fromJson(data).toEntity();
  }

  @override
  Future<void> markRead(String noticeId) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/notices/$noticeId/read',
    );
    final data = response.data;
    if (data == null) {
      throw const FormatException('Mark-read response body is empty.');
    }
    final result = NoticeReadResponseDto.fromJson(data);
    if (result.id != noticeId || !result.isRead) {
      throw const FormatException('Mark-read response is invalid.');
    }
  }

  @override
  Future<int> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>('/notices/read-all');
    final data = response.data;
    if (data == null) {
      throw const FormatException('Mark-all response body is empty.');
    }
    return NoticesReadAllResponseDto.fromJson(data).updated;
  }
}
