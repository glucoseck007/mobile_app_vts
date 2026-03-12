// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cached_notification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_$CachedNotificationImpl _$$CachedNotificationImplFromJson(
  Map<String, dynamic> json,
) => _$CachedNotificationImpl(
  id: json['id'] as String,
  title: json['title'] as String,
  body: json['body'] as String,
  type: json['type'] as String,
  receivedAt: DateTime.parse(json['receivedAt'] as String),
  data: json['data'] as Map<String, dynamic>?,
  isRead: json['isRead'] as bool? ?? false,
);

Map<String, dynamic> _$$CachedNotificationImplToJson(
  _$CachedNotificationImpl instance,
) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'body': instance.body,
  'type': instance.type,
  'receivedAt': instance.receivedAt.toIso8601String(),
  'data': instance.data,
  'isRead': instance.isRead,
};
