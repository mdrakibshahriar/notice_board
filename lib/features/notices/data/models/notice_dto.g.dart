// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeDto _$NoticeDtoFromJson(Map<String, dynamic> json) => _NoticeDto(
  id: json['id'] as String,
  category: json['category'] as String,
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: json['published_at'] as String,
  isRead: json['is_read'] as bool,
  daysAgo: (json['days_ago'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$NoticeDtoToJson(_NoticeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': instance.publishedAt,
      'is_read': instance.isRead,
      'days_ago': instance.daysAgo,
    };

_NoticesResponseDto _$NoticesResponseDtoFromJson(Map<String, dynamic> json) =>
    _NoticesResponseDto(
      serverTime: DateTime.parse(json['server_time'] as String),
      notices: (json['notices'] as List<dynamic>)
          .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NoticesResponseDtoToJson(_NoticesResponseDto instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime.toIso8601String(),
      'notices': instance.notices,
    };

_NoticeReadResponseDto _$NoticeReadResponseDtoFromJson(
  Map<String, dynamic> json,
) => _NoticeReadResponseDto(
  id: json['id'] as String,
  isRead: json['is_read'] as bool,
);

Map<String, dynamic> _$NoticeReadResponseDtoToJson(
  _NoticeReadResponseDto instance,
) => <String, dynamic>{'id': instance.id, 'is_read': instance.isRead};

_NoticesReadAllResponseDto _$NoticesReadAllResponseDtoFromJson(
  Map<String, dynamic> json,
) => _NoticesReadAllResponseDto(updated: (json['updated'] as num).toInt());

Map<String, dynamic> _$NoticesReadAllResponseDtoToJson(
  _NoticesReadAllResponseDto instance,
) => <String, dynamic>{'updated': instance.updated};
