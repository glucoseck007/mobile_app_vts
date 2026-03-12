// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'verify_response_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

VerifyResponseDto _$VerifyResponseDtoFromJson(Map<String, dynamic> json) {
  return _VerifyResponseDto.fromJson(json);
}

/// @nodoc
mixin _$VerifyResponseDto {
  bool get accountActivated => throw _privateConstructorUsedError;
  bool get verified => throw _privateConstructorUsedError;
  String get message => throw _privateConstructorUsedError;
  String get email => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  String? get accessToken => throw _privateConstructorUsedError;
  String? get refreshToken => throw _privateConstructorUsedError;

  /// Serializes this VerifyResponseDto to a JSON map.
  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;

  /// Create a copy of VerifyResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $VerifyResponseDtoCopyWith<VerifyResponseDto> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $VerifyResponseDtoCopyWith<$Res> {
  factory $VerifyResponseDtoCopyWith(
    VerifyResponseDto value,
    $Res Function(VerifyResponseDto) then,
  ) = _$VerifyResponseDtoCopyWithImpl<$Res, VerifyResponseDto>;
  @useResult
  $Res call({
    bool accountActivated,
    bool verified,
    String message,
    String email,
    String status,
    String? accessToken,
    String? refreshToken,
  });
}

/// @nodoc
class _$VerifyResponseDtoCopyWithImpl<$Res, $Val extends VerifyResponseDto>
    implements $VerifyResponseDtoCopyWith<$Res> {
  _$VerifyResponseDtoCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of VerifyResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accountActivated = null,
    Object? verified = null,
    Object? message = null,
    Object? email = null,
    Object? status = null,
    Object? accessToken = freezed,
    Object? refreshToken = freezed,
  }) {
    return _then(
      _value.copyWith(
            accountActivated: null == accountActivated
                ? _value.accountActivated
                : accountActivated // ignore: cast_nullable_to_non_nullable
                      as bool,
            verified: null == verified
                ? _value.verified
                : verified // ignore: cast_nullable_to_non_nullable
                      as bool,
            message: null == message
                ? _value.message
                : message // ignore: cast_nullable_to_non_nullable
                      as String,
            email: null == email
                ? _value.email
                : email // ignore: cast_nullable_to_non_nullable
                      as String,
            status: null == status
                ? _value.status
                : status // ignore: cast_nullable_to_non_nullable
                      as String,
            accessToken: freezed == accessToken
                ? _value.accessToken
                : accessToken // ignore: cast_nullable_to_non_nullable
                      as String?,
            refreshToken: freezed == refreshToken
                ? _value.refreshToken
                : refreshToken // ignore: cast_nullable_to_non_nullable
                      as String?,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$VerifyResponseDtoImplCopyWith<$Res>
    implements $VerifyResponseDtoCopyWith<$Res> {
  factory _$$VerifyResponseDtoImplCopyWith(
    _$VerifyResponseDtoImpl value,
    $Res Function(_$VerifyResponseDtoImpl) then,
  ) = __$$VerifyResponseDtoImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({
    bool accountActivated,
    bool verified,
    String message,
    String email,
    String status,
    String? accessToken,
    String? refreshToken,
  });
}

/// @nodoc
class __$$VerifyResponseDtoImplCopyWithImpl<$Res>
    extends _$VerifyResponseDtoCopyWithImpl<$Res, _$VerifyResponseDtoImpl>
    implements _$$VerifyResponseDtoImplCopyWith<$Res> {
  __$$VerifyResponseDtoImplCopyWithImpl(
    _$VerifyResponseDtoImpl _value,
    $Res Function(_$VerifyResponseDtoImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of VerifyResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? accountActivated = null,
    Object? verified = null,
    Object? message = null,
    Object? email = null,
    Object? status = null,
    Object? accessToken = freezed,
    Object? refreshToken = freezed,
  }) {
    return _then(
      _$VerifyResponseDtoImpl(
        accountActivated: null == accountActivated
            ? _value.accountActivated
            : accountActivated // ignore: cast_nullable_to_non_nullable
                  as bool,
        verified: null == verified
            ? _value.verified
            : verified // ignore: cast_nullable_to_non_nullable
                  as bool,
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        email: null == email
            ? _value.email
            : email // ignore: cast_nullable_to_non_nullable
                  as String,
        status: null == status
            ? _value.status
            : status // ignore: cast_nullable_to_non_nullable
                  as String,
        accessToken: freezed == accessToken
            ? _value.accessToken
            : accessToken // ignore: cast_nullable_to_non_nullable
                  as String?,
        refreshToken: freezed == refreshToken
            ? _value.refreshToken
            : refreshToken // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc
@JsonSerializable()
class _$VerifyResponseDtoImpl implements _VerifyResponseDto {
  const _$VerifyResponseDtoImpl({
    required this.accountActivated,
    required this.verified,
    required this.message,
    required this.email,
    required this.status,
    this.accessToken,
    this.refreshToken,
  });

  factory _$VerifyResponseDtoImpl.fromJson(Map<String, dynamic> json) =>
      _$$VerifyResponseDtoImplFromJson(json);

  @override
  final bool accountActivated;
  @override
  final bool verified;
  @override
  final String message;
  @override
  final String email;
  @override
  final String status;
  @override
  final String? accessToken;
  @override
  final String? refreshToken;

  @override
  String toString() {
    return 'VerifyResponseDto(accountActivated: $accountActivated, verified: $verified, message: $message, email: $email, status: $status, accessToken: $accessToken, refreshToken: $refreshToken)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$VerifyResponseDtoImpl &&
            (identical(other.accountActivated, accountActivated) ||
                other.accountActivated == accountActivated) &&
            (identical(other.verified, verified) ||
                other.verified == verified) &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.email, email) || other.email == email) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.accessToken, accessToken) ||
                other.accessToken == accessToken) &&
            (identical(other.refreshToken, refreshToken) ||
                other.refreshToken == refreshToken));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(
    runtimeType,
    accountActivated,
    verified,
    message,
    email,
    status,
    accessToken,
    refreshToken,
  );

  /// Create a copy of VerifyResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$VerifyResponseDtoImplCopyWith<_$VerifyResponseDtoImpl> get copyWith =>
      __$$VerifyResponseDtoImplCopyWithImpl<_$VerifyResponseDtoImpl>(
        this,
        _$identity,
      );

  @override
  Map<String, dynamic> toJson() {
    return _$$VerifyResponseDtoImplToJson(this);
  }
}

abstract class _VerifyResponseDto implements VerifyResponseDto {
  const factory _VerifyResponseDto({
    required final bool accountActivated,
    required final bool verified,
    required final String message,
    required final String email,
    required final String status,
    final String? accessToken,
    final String? refreshToken,
  }) = _$VerifyResponseDtoImpl;

  factory _VerifyResponseDto.fromJson(Map<String, dynamic> json) =
      _$VerifyResponseDtoImpl.fromJson;

  @override
  bool get accountActivated;
  @override
  bool get verified;
  @override
  String get message;
  @override
  String get email;
  @override
  String get status;
  @override
  String? get accessToken;
  @override
  String? get refreshToken;

  /// Create a copy of VerifyResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$VerifyResponseDtoImplCopyWith<_$VerifyResponseDtoImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
