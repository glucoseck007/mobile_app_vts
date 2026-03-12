import 'package:json_annotation/json_annotation.dart';

part 'api_response_dto.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class ApiResponseDto<T> {
  final StatusDto status;
  final T? data;
  final MetaDto? meta;

  ApiResponseDto({required this.status, this.data, this.meta});

  factory ApiResponseDto.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) => _$ApiResponseDtoFromJson(json, fromJsonT);

  Map<String, dynamic> toJson(Object Function(T value) toJsonT) =>
      _$ApiResponseDtoToJson(this, toJsonT);
}

@JsonSerializable()
class StatusDto {
  final int code;
  final String message;

  StatusDto({required this.code, required this.message});

  factory StatusDto.fromJson(Map<String, dynamic> json) =>
      _$StatusDtoFromJson(json);
  Map<String, dynamic> toJson() => _$StatusDtoToJson(this);
}

@JsonSerializable()
class MetaDto {
  final String? timestamp;
  final String? requestId;
  final String? path;
  final int? page;
  final int? size;
  final int? totalPages;
  final int? totalElements;

  MetaDto({
    this.timestamp,
    this.requestId,
    this.path,
    this.page,
    this.size,
    this.totalPages,
    this.totalElements,
  });

  factory MetaDto.fromJson(Map<String, dynamic> json) =>
      _$MetaDtoFromJson(json);
  Map<String, dynamic> toJson() => _$MetaDtoToJson(this);
}
