// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'code_reservation.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CodeReservation {

/// 4 words, e.g. tulip-otter-maple-crane. Shown read-only; it becomes the flat's invite code.
 String get code;@JsonKey(name: 'expires_at') DateTime get expiresAt;
/// Create a copy of CodeReservation
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeReservationCopyWith<CodeReservation> get copyWith => _$CodeReservationCopyWithImpl<CodeReservation>(this as CodeReservation, _$identity);

  /// Serializes this CodeReservation to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeReservation&&(identical(other.code, code) || other.code == code)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,expiresAt);

@override
String toString() {
  return 'CodeReservation(code: $code, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class $CodeReservationCopyWith<$Res>  {
  factory $CodeReservationCopyWith(CodeReservation value, $Res Function(CodeReservation) _then) = _$CodeReservationCopyWithImpl;
@useResult
$Res call({
 String code,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class _$CodeReservationCopyWithImpl<$Res>
    implements $CodeReservationCopyWith<$Res> {
  _$CodeReservationCopyWithImpl(this._self, this._then);

  final CodeReservation _self;
  final $Res Function(CodeReservation) _then;

/// Create a copy of CodeReservation
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? expiresAt = null,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeReservation].
extension CodeReservationPatterns on CodeReservation {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodeReservation value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodeReservation() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodeReservation value)  $default,){
final _that = this;
switch (_that) {
case _CodeReservation():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodeReservation value)?  $default,){
final _that = this;
switch (_that) {
case _CodeReservation() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodeReservation() when $default != null:
return $default(_that.code,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'expires_at')  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _CodeReservation():
return $default(_that.code,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _CodeReservation() when $default != null:
return $default(_that.code,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CodeReservation implements CodeReservation {
  const _CodeReservation({required this.code, @JsonKey(name: 'expires_at') required this.expiresAt});
  factory _CodeReservation.fromJson(Map<String, dynamic> json) => _$CodeReservationFromJson(json);

/// 4 words, e.g. tulip-otter-maple-crane. Shown read-only; it becomes the flat's invite code.
@override final  String code;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;

/// Create a copy of CodeReservation
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeReservationCopyWith<_CodeReservation> get copyWith => __$CodeReservationCopyWithImpl<_CodeReservation>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CodeReservationToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeReservation&&(identical(other.code, code) || other.code == code)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,expiresAt);

@override
String toString() {
  return 'CodeReservation(code: $code, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$CodeReservationCopyWith<$Res> implements $CodeReservationCopyWith<$Res> {
  factory _$CodeReservationCopyWith(_CodeReservation value, $Res Function(_CodeReservation) _then) = __$CodeReservationCopyWithImpl;
@override @useResult
$Res call({
 String code,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class __$CodeReservationCopyWithImpl<$Res>
    implements _$CodeReservationCopyWith<$Res> {
  __$CodeReservationCopyWithImpl(this._self, this._then);

  final _CodeReservation _self;
  final $Res Function(_CodeReservation) _then;

/// Create a copy of CodeReservation
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? expiresAt = null,}) {
  return _then(_CodeReservation(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
