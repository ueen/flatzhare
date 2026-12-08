// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'error_detail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ErrorDetail {

/// Machine-readable code, e.g. unauthorized, not_found, validation_failed, conflict, code_taken, key_taken, no_device, own_request, request_closed, rate_limited, name_taken, name_unclaimed, app_update_required, server_error.
 String get code;/// Human-readable message (English).
 String get message;/// For validation_failed and name_taken, the offending field.
 String? get field;/// For app_update_required, the minimum supported app version.
@JsonKey(name: 'min_app_version') String? get minAppVersion;
/// Create a copy of ErrorDetail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ErrorDetailCopyWith<ErrorDetail> get copyWith => _$ErrorDetailCopyWithImpl<ErrorDetail>(this as ErrorDetail, _$identity);

  /// Serializes this ErrorDetail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ErrorDetail&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message)&&(identical(other.field, field) || other.field == field)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message,field,minAppVersion);

@override
String toString() {
  return 'ErrorDetail(code: $code, message: $message, field: $field, minAppVersion: $minAppVersion)';
}


}

/// @nodoc
abstract mixin class $ErrorDetailCopyWith<$Res>  {
  factory $ErrorDetailCopyWith(ErrorDetail value, $Res Function(ErrorDetail) _then) = _$ErrorDetailCopyWithImpl;
@useResult
$Res call({
 String code, String message, String? field,@JsonKey(name: 'min_app_version') String? minAppVersion
});




}
/// @nodoc
class _$ErrorDetailCopyWithImpl<$Res>
    implements $ErrorDetailCopyWith<$Res> {
  _$ErrorDetailCopyWithImpl(this._self, this._then);

  final ErrorDetail _self;
  final $Res Function(ErrorDetail) _then;

/// Create a copy of ErrorDetail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? message = null,Object? field = freezed,Object? minAppVersion = freezed,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String?,minAppVersion: freezed == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ErrorDetail].
extension ErrorDetailPatterns on ErrorDetail {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ErrorDetail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ErrorDetail() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ErrorDetail value)  $default,){
final _that = this;
switch (_that) {
case _ErrorDetail():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ErrorDetail value)?  $default,){
final _that = this;
switch (_that) {
case _ErrorDetail() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String message,  String? field, @JsonKey(name: 'min_app_version')  String? minAppVersion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ErrorDetail() when $default != null:
return $default(_that.code,_that.message,_that.field,_that.minAppVersion);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String message,  String? field, @JsonKey(name: 'min_app_version')  String? minAppVersion)  $default,) {final _that = this;
switch (_that) {
case _ErrorDetail():
return $default(_that.code,_that.message,_that.field,_that.minAppVersion);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String message,  String? field, @JsonKey(name: 'min_app_version')  String? minAppVersion)?  $default,) {final _that = this;
switch (_that) {
case _ErrorDetail() when $default != null:
return $default(_that.code,_that.message,_that.field,_that.minAppVersion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ErrorDetail implements ErrorDetail {
  const _ErrorDetail({required this.code, required this.message, this.field, @JsonKey(name: 'min_app_version') this.minAppVersion});
  factory _ErrorDetail.fromJson(Map<String, dynamic> json) => _$ErrorDetailFromJson(json);

/// Machine-readable code, e.g. unauthorized, not_found, validation_failed, conflict, code_taken, key_taken, no_device, own_request, request_closed, rate_limited, name_taken, name_unclaimed, app_update_required, server_error.
@override final  String code;
/// Human-readable message (English).
@override final  String message;
/// For validation_failed and name_taken, the offending field.
@override final  String? field;
/// For app_update_required, the minimum supported app version.
@override@JsonKey(name: 'min_app_version') final  String? minAppVersion;

/// Create a copy of ErrorDetail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ErrorDetailCopyWith<_ErrorDetail> get copyWith => __$ErrorDetailCopyWithImpl<_ErrorDetail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ErrorDetailToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ErrorDetail&&(identical(other.code, code) || other.code == code)&&(identical(other.message, message) || other.message == message)&&(identical(other.field, field) || other.field == field)&&(identical(other.minAppVersion, minAppVersion) || other.minAppVersion == minAppVersion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,message,field,minAppVersion);

@override
String toString() {
  return 'ErrorDetail(code: $code, message: $message, field: $field, minAppVersion: $minAppVersion)';
}


}

/// @nodoc
abstract mixin class _$ErrorDetailCopyWith<$Res> implements $ErrorDetailCopyWith<$Res> {
  factory _$ErrorDetailCopyWith(_ErrorDetail value, $Res Function(_ErrorDetail) _then) = __$ErrorDetailCopyWithImpl;
@override @useResult
$Res call({
 String code, String message, String? field,@JsonKey(name: 'min_app_version') String? minAppVersion
});




}
/// @nodoc
class __$ErrorDetailCopyWithImpl<$Res>
    implements _$ErrorDetailCopyWith<$Res> {
  __$ErrorDetailCopyWithImpl(this._self, this._then);

  final _ErrorDetail _self;
  final $Res Function(_ErrorDetail) _then;

/// Create a copy of ErrorDetail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? message = null,Object? field = freezed,Object? minAppVersion = freezed,}) {
  return _then(_ErrorDetail(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,field: freezed == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String?,minAppVersion: freezed == minAppVersion ? _self.minAppVersion : minAppVersion // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
