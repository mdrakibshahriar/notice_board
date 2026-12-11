import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';
import '../../domain/entities/notices_feed.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    @JsonKey(name: 'title_en') required String titleEn,
    @JsonKey(name: 'title_bn') required String titleBn,
    @JsonKey(name: 'body_en') required String bodyEn,
    @JsonKey(name: 'body_bn') required String bodyBn,
    @JsonKey(name: 'published_at') required String publishedAt,
    @JsonKey(name: 'is_read') required bool isRead,
    @JsonKey(name: 'days_ago') @Default(0) int daysAgo,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  const NoticeDto._();

  Notice toEntity(DateTime serverTime) {
    final parts = publishedAt.split(':').map(int.parse).toList();
    if (parts.length != 3 || parts[0] > 23 || parts[1] > 59 || parts[2] > 59) {
      throw FormatException('Invalid notice time: $publishedAt');
    }
    final day = DateTime(
      serverTime.year,
      serverTime.month,
      serverTime.day - daysAgo,
    );
    return Notice(
      id: id,
      category: category,
      titleEn: titleEn,
      titleBn: titleBn,
      bodyEn: bodyEn,
      bodyBn: bodyBn,
      publishedAt: DateTime(
        day.year,
        day.month,
        day.day,
        parts[0],
        parts[1],
        parts[2],
      ),
      isRead: isRead,
    );
  }
}

@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    @JsonKey(name: 'server_time') required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);

  const NoticesResponseDto._();

  NoticesFeed toEntity() => NoticesFeed(
    serverTime: serverTime,
    notices: notices.map((notice) => notice.toEntity(serverTime)).toList(),
  );
}

@freezed
abstract class NoticeReadResponseDto with _$NoticeReadResponseDto {
  const factory NoticeReadResponseDto({
    required String id,
    @JsonKey(name: 'is_read') required bool isRead,
  }) = _NoticeReadResponseDto;

  factory NoticeReadResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeReadResponseDtoFromJson(json);
}

@freezed
abstract class NoticesReadAllResponseDto with _$NoticesReadAllResponseDto {
  const factory NoticesReadAllResponseDto({required int updated}) =
      _NoticesReadAllResponseDto;

  factory NoticesReadAllResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesReadAllResponseDtoFromJson(json);
}
