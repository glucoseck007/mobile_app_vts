// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'api_error.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
  'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models',
);

/// @nodoc
mixin _$ApiError {
  String get message => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) => throw _privateConstructorUsedError;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  $ApiErrorCopyWith<ApiError> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ApiErrorCopyWith<$Res> {
  factory $ApiErrorCopyWith(ApiError value, $Res Function(ApiError) then) =
      _$ApiErrorCopyWithImpl<$Res, ApiError>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class _$ApiErrorCopyWithImpl<$Res, $Val extends ApiError>
    implements $ApiErrorCopyWith<$Res> {
  _$ApiErrorCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null}) {
    return _then(
      _value.copyWith(
            message: null == message
                ? _value.message
                : message // ignore: cast_nullable_to_non_nullable
                      as String,
          )
          as $Val,
    );
  }
}

/// @nodoc
abstract class _$$NetworkErrorImplCopyWith<$Res>
    implements $ApiErrorCopyWith<$Res> {
  factory _$$NetworkErrorImplCopyWith(
    _$NetworkErrorImpl value,
    $Res Function(_$NetworkErrorImpl) then,
  ) = __$$NetworkErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$NetworkErrorImplCopyWithImpl<$Res>
    extends _$ApiErrorCopyWithImpl<$Res, _$NetworkErrorImpl>
    implements _$$NetworkErrorImplCopyWith<$Res> {
  __$$NetworkErrorImplCopyWithImpl(
    _$NetworkErrorImpl _value,
    $Res Function(_$NetworkErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null}) {
    return _then(
      _$NetworkErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$NetworkErrorImpl implements NetworkError {
  const _$NetworkErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'ApiError.networkError(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NetworkErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$NetworkErrorImplCopyWith<_$NetworkErrorImpl> get copyWith =>
      __$$NetworkErrorImplCopyWithImpl<_$NetworkErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) {
    return networkError(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) {
    return networkError?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) {
    if (networkError != null) {
      return networkError(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) {
    return networkError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) {
    return networkError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) {
    if (networkError != null) {
      return networkError(this);
    }
    return orElse();
  }
}

abstract class NetworkError implements ApiError {
  const factory NetworkError({required final String message}) =
      _$NetworkErrorImpl;

  @override
  String get message;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$NetworkErrorImplCopyWith<_$NetworkErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ServerErrorImplCopyWith<$Res>
    implements $ApiErrorCopyWith<$Res> {
  factory _$$ServerErrorImplCopyWith(
    _$ServerErrorImpl value,
    $Res Function(_$ServerErrorImpl) then,
  ) = __$$ServerErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, int statusCode});
}

/// @nodoc
class __$$ServerErrorImplCopyWithImpl<$Res>
    extends _$ApiErrorCopyWithImpl<$Res, _$ServerErrorImpl>
    implements _$$ServerErrorImplCopyWith<$Res> {
  __$$ServerErrorImplCopyWithImpl(
    _$ServerErrorImpl _value,
    $Res Function(_$ServerErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null, Object? statusCode = null}) {
    return _then(
      _$ServerErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        statusCode: null == statusCode
            ? _value.statusCode
            : statusCode // ignore: cast_nullable_to_non_nullable
                  as int,
      ),
    );
  }
}

/// @nodoc

class _$ServerErrorImpl implements ServerError {
  const _$ServerErrorImpl({required this.message, required this.statusCode});

  @override
  final String message;
  @override
  final int statusCode;

  @override
  String toString() {
    return 'ApiError.serverError(message: $message, statusCode: $statusCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ServerErrorImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.statusCode, statusCode) ||
                other.statusCode == statusCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, statusCode);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ServerErrorImplCopyWith<_$ServerErrorImpl> get copyWith =>
      __$$ServerErrorImplCopyWithImpl<_$ServerErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) {
    return serverError(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) {
    return serverError?.call(message, statusCode);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) {
    if (serverError != null) {
      return serverError(message, statusCode);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) {
    return serverError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) {
    return serverError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) {
    if (serverError != null) {
      return serverError(this);
    }
    return orElse();
  }
}

abstract class ServerError implements ApiError {
  const factory ServerError({
    required final String message,
    required final int statusCode,
  }) = _$ServerErrorImpl;

  @override
  String get message;
  int get statusCode;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ServerErrorImplCopyWith<_$ServerErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ValidationErrorImplCopyWith<$Res>
    implements $ApiErrorCopyWith<$Res> {
  factory _$$ValidationErrorImplCopyWith(
    _$ValidationErrorImpl value,
    $Res Function(_$ValidationErrorImpl) then,
  ) = __$$ValidationErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, Map<String, List<String>>? fieldErrors});
}

/// @nodoc
class __$$ValidationErrorImplCopyWithImpl<$Res>
    extends _$ApiErrorCopyWithImpl<$Res, _$ValidationErrorImpl>
    implements _$$ValidationErrorImplCopyWith<$Res> {
  __$$ValidationErrorImplCopyWithImpl(
    _$ValidationErrorImpl _value,
    $Res Function(_$ValidationErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null, Object? fieldErrors = freezed}) {
    return _then(
      _$ValidationErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        fieldErrors: freezed == fieldErrors
            ? _value._fieldErrors
            : fieldErrors // ignore: cast_nullable_to_non_nullable
                  as Map<String, List<String>>?,
      ),
    );
  }
}

/// @nodoc

class _$ValidationErrorImpl implements ValidationError {
  const _$ValidationErrorImpl({
    required this.message,
    required final Map<String, List<String>>? fieldErrors,
  }) : _fieldErrors = fieldErrors;

  @override
  final String message;
  final Map<String, List<String>>? _fieldErrors;
  @override
  Map<String, List<String>>? get fieldErrors {
    final value = _fieldErrors;
    if (value == null) return null;
    if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableMapView(value);
  }

  @override
  String toString() {
    return 'ApiError.validationError(message: $message, fieldErrors: $fieldErrors)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ValidationErrorImpl &&
            (identical(other.message, message) || other.message == message) &&
            const DeepCollectionEquality().equals(
              other._fieldErrors,
              _fieldErrors,
            ));
  }

  @override
  int get hashCode => Object.hash(
    runtimeType,
    message,
    const DeepCollectionEquality().hash(_fieldErrors),
  );

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$ValidationErrorImplCopyWith<_$ValidationErrorImpl> get copyWith =>
      __$$ValidationErrorImplCopyWithImpl<_$ValidationErrorImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) {
    return validationError(message, fieldErrors);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) {
    return validationError?.call(message, fieldErrors);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) {
    if (validationError != null) {
      return validationError(message, fieldErrors);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) {
    return validationError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) {
    return validationError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) {
    if (validationError != null) {
      return validationError(this);
    }
    return orElse();
  }
}

abstract class ValidationError implements ApiError {
  const factory ValidationError({
    required final String message,
    required final Map<String, List<String>>? fieldErrors,
  }) = _$ValidationErrorImpl;

  @override
  String get message;
  Map<String, List<String>>? get fieldErrors;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$ValidationErrorImplCopyWith<_$ValidationErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AuthenticationErrorImplCopyWith<$Res>
    implements $ApiErrorCopyWith<$Res> {
  factory _$$AuthenticationErrorImplCopyWith(
    _$AuthenticationErrorImpl value,
    $Res Function(_$AuthenticationErrorImpl) then,
  ) = __$$AuthenticationErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$AuthenticationErrorImplCopyWithImpl<$Res>
    extends _$ApiErrorCopyWithImpl<$Res, _$AuthenticationErrorImpl>
    implements _$$AuthenticationErrorImplCopyWith<$Res> {
  __$$AuthenticationErrorImplCopyWithImpl(
    _$AuthenticationErrorImpl _value,
    $Res Function(_$AuthenticationErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null}) {
    return _then(
      _$AuthenticationErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$AuthenticationErrorImpl implements AuthenticationError {
  const _$AuthenticationErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'ApiError.authenticationError(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AuthenticationErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AuthenticationErrorImplCopyWith<_$AuthenticationErrorImpl> get copyWith =>
      __$$AuthenticationErrorImplCopyWithImpl<_$AuthenticationErrorImpl>(
        this,
        _$identity,
      );

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) {
    return authenticationError(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) {
    return authenticationError?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) {
    if (authenticationError != null) {
      return authenticationError(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) {
    return authenticationError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) {
    return authenticationError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) {
    if (authenticationError != null) {
      return authenticationError(this);
    }
    return orElse();
  }
}

abstract class AuthenticationError implements ApiError {
  const factory AuthenticationError({required final String message}) =
      _$AuthenticationErrorImpl;

  @override
  String get message;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AuthenticationErrorImplCopyWith<_$AuthenticationErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SpecificErrorImplCopyWith<$Res>
    implements $ApiErrorCopyWith<$Res> {
  factory _$$SpecificErrorImplCopyWith(
    _$SpecificErrorImpl value,
    $Res Function(_$SpecificErrorImpl) then,
  ) = __$$SpecificErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message, String? errorCode});
}

/// @nodoc
class __$$SpecificErrorImplCopyWithImpl<$Res>
    extends _$ApiErrorCopyWithImpl<$Res, _$SpecificErrorImpl>
    implements _$$SpecificErrorImplCopyWith<$Res> {
  __$$SpecificErrorImplCopyWithImpl(
    _$SpecificErrorImpl _value,
    $Res Function(_$SpecificErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null, Object? errorCode = freezed}) {
    return _then(
      _$SpecificErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
        errorCode: freezed == errorCode
            ? _value.errorCode
            : errorCode // ignore: cast_nullable_to_non_nullable
                  as String?,
      ),
    );
  }
}

/// @nodoc

class _$SpecificErrorImpl implements SpecificError {
  const _$SpecificErrorImpl({required this.message, required this.errorCode});

  @override
  final String message;
  @override
  final String? errorCode;

  @override
  String toString() {
    return 'ApiError.specificError(message: $message, errorCode: $errorCode)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SpecificErrorImpl &&
            (identical(other.message, message) || other.message == message) &&
            (identical(other.errorCode, errorCode) ||
                other.errorCode == errorCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message, errorCode);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$SpecificErrorImplCopyWith<_$SpecificErrorImpl> get copyWith =>
      __$$SpecificErrorImplCopyWithImpl<_$SpecificErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) {
    return specificError(message, errorCode);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) {
    return specificError?.call(message, errorCode);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) {
    if (specificError != null) {
      return specificError(message, errorCode);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) {
    return specificError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) {
    return specificError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) {
    if (specificError != null) {
      return specificError(this);
    }
    return orElse();
  }
}

abstract class SpecificError implements ApiError {
  const factory SpecificError({
    required final String message,
    required final String? errorCode,
  }) = _$SpecificErrorImpl;

  @override
  String get message;
  String? get errorCode;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$SpecificErrorImplCopyWith<_$SpecificErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$AccountNotActivatedErrorImplCopyWith<$Res>
    implements $ApiErrorCopyWith<$Res> {
  factory _$$AccountNotActivatedErrorImplCopyWith(
    _$AccountNotActivatedErrorImpl value,
    $Res Function(_$AccountNotActivatedErrorImpl) then,
  ) = __$$AccountNotActivatedErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$AccountNotActivatedErrorImplCopyWithImpl<$Res>
    extends _$ApiErrorCopyWithImpl<$Res, _$AccountNotActivatedErrorImpl>
    implements _$$AccountNotActivatedErrorImplCopyWith<$Res> {
  __$$AccountNotActivatedErrorImplCopyWithImpl(
    _$AccountNotActivatedErrorImpl _value,
    $Res Function(_$AccountNotActivatedErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null}) {
    return _then(
      _$AccountNotActivatedErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$AccountNotActivatedErrorImpl implements AccountNotActivatedError {
  const _$AccountNotActivatedErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'ApiError.accountNotActivated(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AccountNotActivatedErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$AccountNotActivatedErrorImplCopyWith<_$AccountNotActivatedErrorImpl>
  get copyWith =>
      __$$AccountNotActivatedErrorImplCopyWithImpl<
        _$AccountNotActivatedErrorImpl
      >(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) {
    return accountNotActivated(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) {
    return accountNotActivated?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) {
    if (accountNotActivated != null) {
      return accountNotActivated(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) {
    return accountNotActivated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) {
    return accountNotActivated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) {
    if (accountNotActivated != null) {
      return accountNotActivated(this);
    }
    return orElse();
  }
}

abstract class AccountNotActivatedError implements ApiError {
  const factory AccountNotActivatedError({required final String message}) =
      _$AccountNotActivatedErrorImpl;

  @override
  String get message;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$AccountNotActivatedErrorImplCopyWith<_$AccountNotActivatedErrorImpl>
  get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$UnknownErrorImplCopyWith<$Res>
    implements $ApiErrorCopyWith<$Res> {
  factory _$$UnknownErrorImplCopyWith(
    _$UnknownErrorImpl value,
    $Res Function(_$UnknownErrorImpl) then,
  ) = __$$UnknownErrorImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$UnknownErrorImplCopyWithImpl<$Res>
    extends _$ApiErrorCopyWithImpl<$Res, _$UnknownErrorImpl>
    implements _$$UnknownErrorImplCopyWith<$Res> {
  __$$UnknownErrorImplCopyWithImpl(
    _$UnknownErrorImpl _value,
    $Res Function(_$UnknownErrorImpl) _then,
  ) : super(_value, _then);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({Object? message = null}) {
    return _then(
      _$UnknownErrorImpl(
        message: null == message
            ? _value.message
            : message // ignore: cast_nullable_to_non_nullable
                  as String,
      ),
    );
  }
}

/// @nodoc

class _$UnknownErrorImpl implements UnknownError {
  const _$UnknownErrorImpl({required this.message});

  @override
  final String message;

  @override
  String toString() {
    return 'ApiError.unknownError(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$UnknownErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  @pragma('vm:prefer-inline')
  _$$UnknownErrorImplCopyWith<_$UnknownErrorImpl> get copyWith =>
      __$$UnknownErrorImplCopyWithImpl<_$UnknownErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(String message) networkError,
    required TResult Function(String message, int statusCode) serverError,
    required TResult Function(
      String message,
      Map<String, List<String>>? fieldErrors,
    )
    validationError,
    required TResult Function(String message) authenticationError,
    required TResult Function(String message, String? errorCode) specificError,
    required TResult Function(String message) accountNotActivated,
    required TResult Function(String message) unknownError,
  }) {
    return unknownError(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(String message)? networkError,
    TResult? Function(String message, int statusCode)? serverError,
    TResult? Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult? Function(String message)? authenticationError,
    TResult? Function(String message, String? errorCode)? specificError,
    TResult? Function(String message)? accountNotActivated,
    TResult? Function(String message)? unknownError,
  }) {
    return unknownError?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(String message)? networkError,
    TResult Function(String message, int statusCode)? serverError,
    TResult Function(String message, Map<String, List<String>>? fieldErrors)?
    validationError,
    TResult Function(String message)? authenticationError,
    TResult Function(String message, String? errorCode)? specificError,
    TResult Function(String message)? accountNotActivated,
    TResult Function(String message)? unknownError,
    required TResult orElse(),
  }) {
    if (unknownError != null) {
      return unknownError(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(NetworkError value) networkError,
    required TResult Function(ServerError value) serverError,
    required TResult Function(ValidationError value) validationError,
    required TResult Function(AuthenticationError value) authenticationError,
    required TResult Function(SpecificError value) specificError,
    required TResult Function(AccountNotActivatedError value)
    accountNotActivated,
    required TResult Function(UnknownError value) unknownError,
  }) {
    return unknownError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(NetworkError value)? networkError,
    TResult? Function(ServerError value)? serverError,
    TResult? Function(ValidationError value)? validationError,
    TResult? Function(AuthenticationError value)? authenticationError,
    TResult? Function(SpecificError value)? specificError,
    TResult? Function(AccountNotActivatedError value)? accountNotActivated,
    TResult? Function(UnknownError value)? unknownError,
  }) {
    return unknownError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(NetworkError value)? networkError,
    TResult Function(ServerError value)? serverError,
    TResult Function(ValidationError value)? validationError,
    TResult Function(AuthenticationError value)? authenticationError,
    TResult Function(SpecificError value)? specificError,
    TResult Function(AccountNotActivatedError value)? accountNotActivated,
    TResult Function(UnknownError value)? unknownError,
    required TResult orElse(),
  }) {
    if (unknownError != null) {
      return unknownError(this);
    }
    return orElse();
  }
}

abstract class UnknownError implements ApiError {
  const factory UnknownError({required final String message}) =
      _$UnknownErrorImpl;

  @override
  String get message;

  /// Create a copy of ApiError
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  _$$UnknownErrorImplCopyWith<_$UnknownErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
