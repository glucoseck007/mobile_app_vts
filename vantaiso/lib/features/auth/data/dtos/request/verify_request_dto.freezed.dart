// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'verify_request_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

VerifyRequestDto _$VerifyRequestDtoFromJson(Map<String, dynamic> json) {
  return _VerifyRequestDto.fromJson(json);
}

/// @nodoc
mixin _$VerifyRequestDto {
  String get email => throw _privateConstructorUsedError;
  String get otpCode => throw _privateConstructorUsedError;

  /// Serializes this VerifyRequestDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VerifyRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VerifyRequestDtoCopyWith<VerifyRequestDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VerifyRequestDtoCopyWith<$Res> {
  factory $VerifyRequestDtoCopyWith(
    VerifyRequestDto value,
    $Res Function(VerifyRequestDto) then,
  ) = _$VerifyRequestDtoCopyWithImpl<$Res, VerifyRequestDto>;
  @useResult
  $Res call({String email, String otpCode});
}

/// @nodoc
class _$VerifyRequestDtoCopyWithImpl<$Res, $Val extends VerifyRequestDto>
    implements $VerifyRequestDtoCopyWith<$Res> {
  _$VerifyRequestDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VerifyRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = null, Object? otpCode = null}) {
    return _then(
      _value.copyWith(
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            otpCode: null == otpCode
                ? _value.otpCode
                : otpCode // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$VerifyRequestDtoImplCopyWith<$Res>
    implements $VerifyRequestDtoCopyWith<$Res> {
  factory _$$VerifyRequestDtoImplCopyWith(
    _$VerifyRequestDtoImpl value,
    $Res Function(_$VerifyRequestDtoImpl) then,
  ) = __$$VerifyRequestDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String email, String otpCode});
}

/// @nodoc
class __$$VerifyRequestDtoImplCopyWithImpl<$Res>
    extends _$VerifyRequestDtoCopyWithImpl<$Res, _$VerifyRequestDtoImpl>
    implements _$$VerifyRequestDtoImplCopyWith<$Res> {
  __$$VerifyRequestDtoImplCopyWithImpl(
    _$VerifyRequestDtoImpl _value,
    $Res Function(_$VerifyRequestDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of VerifyRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? email = null, Object? otpCode = null}) {
    return _then(
      _$VerifyRequestDtoImpl(
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        otpCode: null == otpCode
            ? _value.otpCode
            : otpCode // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$VerifyRequestDtoImpl implements _VerifyRequestDto {
  const _$VerifyRequestDtoImpl({required this.email, required this.otpCode});

  factory _$VerifyRequestDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$VerifyRequestDtoImplFromJson(json);

  @override
  final String email;
  @override
  final String otpCode;

  @override
  String toString() {
    return 'VerifyRequestDto(email: $email, otpCode: $otpCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VerifyRequestDtoImpl &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.otpCode, otpCode) || other.otpCode == otpCode));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, email, otpCode);

  /// Create a copy of VerifyRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VerifyRequestDtoImplCopyWith<_$VerifyRequestDtoImpl> get copyWith =>
      __$$VerifyRequestDtoImplCopyWithImpl<_$VerifyRequestDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$VerifyRequestDtoImplToJson(this);
  }
}

abstract class _VerifyRequestDto implements VerifyRequestDto {
  const factory _VerifyRequestDto({
    required final String email,
    required final String otpCode,
  }) = _$VerifyRequestDtoImpl;

  factory _VerifyRequestDto.fromJson(Map<String, dynamic> json) =
      _$VerifyRequestDtoImpl.fromJson;

  @override
  String get email;
  @override
  String get otpCode;

  /// Create a copy of VerifyRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VerifyRequestDtoImplCopyWith<_$VerifyRequestDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
