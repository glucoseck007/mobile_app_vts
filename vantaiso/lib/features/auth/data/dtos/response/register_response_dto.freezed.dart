// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'register_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

RegisterResponseDto _$RegisterResponseDtoFromJson(Map<String, dynamic> json) {
  return _RegisterResponseDto.fromJson(json);
}

/// @nodoc
mixin _$RegisterResponseDto {
  String? get email =>
      throw _privateConstructorUsedError; // Made nullable - API can return null
  String get role => throw _privateConstructorUsedError;

  /// Serializes this RegisterResponseDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of RegisterResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $RegisterResponseDtoCopyWith<RegisterResponseDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RegisterResponseDtoCopyWith<$Res> {
  factory $RegisterResponseDtoCopyWith(
    RegisterResponseDto value,
    $Res Function(RegisterResponseDto) then,
  ) = _$RegisterResponseDtoCopyWithImpl<$Res, RegisterResponseDto>;
  @useResult
  $Res call({String? email, String role});
}

/// @nodoc
class _$RegisterResponseDtoCopyWithImpl<$Res, $Val extends RegisterResponseDto>
    implements $RegisterResponseDtoCopyWith<$Res> {
  _$RegisterResponseDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of RegisterResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = freezed, Object? role = null}) {
    return _then(
      _value.copyWith(
            email: freezed == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String?,
            role: null == role
                ? _value.role
                : role // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$RegisterResponseDtoImplCopyWith<$Res>
    implements $RegisterResponseDtoCopyWith<$Res> {
  factory _$$RegisterResponseDtoImplCopyWith(
    _$RegisterResponseDtoImpl value,
    $Res Function(_$RegisterResponseDtoImpl) then,
  ) = __$$RegisterResponseDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String? email, String role});
}

/// @nodoc
class __$$RegisterResponseDtoImplCopyWithImpl<$Res>
    extends _$RegisterResponseDtoCopyWithImpl<$Res, _$RegisterResponseDtoImpl>
    implements _$$RegisterResponseDtoImplCopyWith<$Res> {
  __$$RegisterResponseDtoImplCopyWithImpl(
    _$RegisterResponseDtoImpl _value,
    $Res Function(_$RegisterResponseDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of RegisterResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = freezed, Object? role = null}) {
    return _then(
      _$RegisterResponseDtoImpl(
        email: freezed == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String?,
        role: null == role
            ? _value.role
            : role // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$RegisterResponseDtoImpl implements _RegisterResponseDto {
  const _$RegisterResponseDtoImpl({this.email, required this.role});

  factory _$RegisterResponseDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$RegisterResponseDtoImplFromJson(json);

  @override
  final String? email;
  // Made nullable - API can return null
  @override
  final String role;

  @override
  String toString() {
    return 'RegisterResponseDto(email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RegisterResponseDtoImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.role, role) || other.role == role));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, email, role);

  /// Create a copy of RegisterResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$RegisterResponseDtoImplCopyWith<_$RegisterResponseDtoImpl> get copyWith =>
      __$$RegisterResponseDtoImplCopyWithImpl<_$RegisterResponseDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$RegisterResponseDtoImplToJson(this);
  }
}

abstract class _RegisterResponseDto implements RegisterResponseDto {
  const factory _RegisterResponseDto({
    final String? email,
    required final String role,
  }) = _$RegisterResponseDtoImpl;

  factory _RegisterResponseDto.fromJson(Map<String, dynamic> json) =
      _$RegisterResponseDtoImpl.fromJson;

  @override
  String? get email; // Made nullable - API can return null
  @override
  String get role;

  /// Create a copy of RegisterResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$RegisterResponseDtoImplCopyWith<_$RegisterResponseDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
