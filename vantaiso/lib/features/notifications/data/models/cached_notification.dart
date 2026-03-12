import 'package:freezed_annotation/freezed_annotation.dart';

part 'cached_notification.freezed.dart';
part 'cached_notification.g.dart';

@freezed
class CachedNotification with _$CachedNotification {
  const factory CachedNotification({
    required String id,
    required String title,
    required String body,
    required String type,
    required DateTime receivedAt,
    Map<String, dynamic>? data,
    @Default(false) bool isRead,
  }) = _CachedNotification;

  factory CachedNotification.fromJson(Map<String, dynamic> json) =>
      _$CachedNotificationFromJson(json);
}
