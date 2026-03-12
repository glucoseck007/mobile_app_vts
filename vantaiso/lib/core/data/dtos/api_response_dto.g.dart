// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_response_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiResponseDto<T> _$ApiResponseDtoFromJson<T>(
  Map<String, dynamic> json,
  T Function(Object? json) fromJsonT,
) => ApiResponseDto<T>(
  status: StatusDto.fromJson(json['status'] as Map<String, dynamic>),
  data: _$nullableGenericFromJson(json['data'], fromJsonT),
  meta: json['meta'] == null
      ? null
      : MetaDto.fromJson(json['meta'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ApiResponseDtoToJson<T>(
  ApiResponseDto<T> instance,
  Object? Function(T value) toJsonT,
) => <String, dynamic>{
  'status': instance.status,
  'data': _$nullableGenericToJson(instance.data, toJsonT),
  'meta': instance.meta,
};

T? _$nullableGenericFromJson<T>(
  Object? input,
  T Function(Object? json) fromJson,
) => input == null ? null : fromJson(input);

Object? _$nullableGenericToJson<T>(
  T? input,
  Object? Function(T value) toJson,
) => input == null ? null : toJson(input);

StatusDto _$StatusDtoFromJson(Map<String, dynamic> json) => StatusDto(
  code: (json['code'] as num).toInt(),
  message: json['message'] as String,
);

Map<String, dynamic> _$StatusDtoToJson(StatusDto instance) => <String, dynamic>{
  'code': instance.code,
  'message': instance.message,
};

MetaDto _$MetaDtoFromJson(Map<String, dynamic> json) => MetaDto(
  timestamp: json['timestamp'] as String?,
  requestId: json['requestId'] as String?,
  path: json['path'] as String?,
  page: (json['page'] as num?)?.toInt(),
  size: (json['size'] as num?)?.toInt(),
  totalPages: (json['totalPages'] as num?)?.toInt(),
  totalElements: (json['totalElements'] as num?)?.toInt(),
);

Map<String, dynamic> _$MetaDtoToJson(MetaDto instance) => <String, dynamic>{
  'timestamp': instance.timestamp,
  'requestId': instance.requestId,
  'path': instance.path,
  'page': instance.page,
  'size': instance.size,
  'totalPages': instance.totalPages,
  'totalElements': instance.totalElements,
};
