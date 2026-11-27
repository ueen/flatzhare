// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flat_code.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FlatCode {

 String get code;@JsonKey(name: 'join_url') String? get joinUrl;
/// Create a copy of FlatCode
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlatCodeCopyWith<FlatCode> get copyWith => _$FlatCodeCopyWithImpl<FlatCode>(this as FlatCode, _$identity);

  /// Serializes this FlatCode to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlatCode&&(identical(other.code, code) || other.code == code)&&(identical(other.joinUrl, joinUrl) || other.joinUrl == joinUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,joinUrl);

@override
String toString() {
  return 'FlatCode(code: $code, joinUrl: $joinUrl)';
}


}

/// @nodoc
abstract mixin class $FlatCodeCopyWith<$Res>  {
  factory $FlatCodeCopyWith(FlatCode value, $Res Function(FlatCode) _then) = _$FlatCodeCopyWithImpl;
@useResult
$Res call({
 String code,@JsonKey(name: 'join_url') String? joinUrl
});




}
/// @nodoc
class _$FlatCodeCopyWithImpl<$Res>
    implements $FlatCodeCopyWith<$Res> {
  _$FlatCodeCopyWithImpl(this._self, this._then);

  final FlatCode _self;
  final $Res Function(FlatCode) _then;

/// Create a copy of FlatCode
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? joinUrl = freezed,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,joinUrl: freezed == joinUrl ? _self.joinUrl : joinUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FlatCode].
extension FlatCodePatterns on FlatCode {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlatCode value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlatCode() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlatCode value)  $default,){
final _that = this;
switch (_that) {
case _FlatCode():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlatCode value)?  $default,){
final _that = this;
switch (_that) {
case _FlatCode() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'join_url')  String? joinUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlatCode() when $default != null:
return $default(_that.code,_that.joinUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'join_url')  String? joinUrl)  $default,) {final _that = this;
switch (_that) {
case _FlatCode():
return $default(_that.code,_that.joinUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code, @JsonKey(name: 'join_url')  String? joinUrl)?  $default,) {final _that = this;
switch (_that) {
case _FlatCode() when $default != null:
return $default(_that.code,_that.joinUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FlatCode implements FlatCode {
  const _FlatCode({required this.code, @JsonKey(name: 'join_url') required this.joinUrl});
  factory _FlatCode.fromJson(Map<String, dynamic> json) => _$FlatCodeFromJson(json);

@override final  String code;
@override@JsonKey(name: 'join_url') final  String? joinUrl;

/// Create a copy of FlatCode
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlatCodeCopyWith<_FlatCode> get copyWith => __$FlatCodeCopyWithImpl<_FlatCode>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlatCodeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlatCode&&(identical(other.code, code) || other.code == code)&&(identical(other.joinUrl, joinUrl) || other.joinUrl == joinUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,joinUrl);

@override
String toString() {
  return 'FlatCode(code: $code, joinUrl: $joinUrl)';
}


}

/// @nodoc
abstract mixin class _$FlatCodeCopyWith<$Res> implements $FlatCodeCopyWith<$Res> {
  factory _$FlatCodeCopyWith(_FlatCode value, $Res Function(_FlatCode) _then) = __$FlatCodeCopyWithImpl;
@override @useResult
$Res call({
 String code,@JsonKey(name: 'join_url') String? joinUrl
});




}
/// @nodoc
class __$FlatCodeCopyWithImpl<$Res>
    implements _$FlatCodeCopyWith<$Res> {
  __$FlatCodeCopyWithImpl(this._self, this._then);

  final _FlatCode _self;
  final $Res Function(_FlatCode) _then;

/// Create a copy of FlatCode
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? joinUrl = freezed,}) {
  return _then(_FlatCode(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,joinUrl: freezed == joinUrl ? _self.joinUrl : joinUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
