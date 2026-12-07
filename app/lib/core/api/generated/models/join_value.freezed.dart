// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_value.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinValue {

 JoinString get join;
/// Create a copy of JoinValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinValueCopyWith<JoinValue> get copyWith => _$JoinValueCopyWithImpl<JoinValue>(this as JoinValue, _$identity);

  /// Serializes this JoinValue to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinValue&&(identical(other.join, join) || other.join == join));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,join);

@override
String toString() {
  return 'JoinValue(join: $join)';
}


}

/// @nodoc
abstract mixin class $JoinValueCopyWith<$Res>  {
  factory $JoinValueCopyWith(JoinValue value, $Res Function(JoinValue) _then) = _$JoinValueCopyWithImpl;
@useResult
$Res call({
 JoinString join
});




}
/// @nodoc
class _$JoinValueCopyWithImpl<$Res>
    implements $JoinValueCopyWith<$Res> {
  _$JoinValueCopyWithImpl(this._self, this._then);

  final JoinValue _self;
  final $Res Function(JoinValue) _then;

/// Create a copy of JoinValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? join = null,}) {
  return _then(_self.copyWith(
join: null == join ? _self.join : join // ignore: cast_nullable_to_non_nullable
as JoinString,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinValue].
extension JoinValuePatterns on JoinValue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinValue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinValue value)  $default,){
final _that = this;
switch (_that) {
case _JoinValue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinValue value)?  $default,){
final _that = this;
switch (_that) {
case _JoinValue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( JoinString join)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinValue() when $default != null:
return $default(_that.join);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( JoinString join)  $default,) {final _that = this;
switch (_that) {
case _JoinValue():
return $default(_that.join);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( JoinString join)?  $default,) {final _that = this;
switch (_that) {
case _JoinValue() when $default != null:
return $default(_that.join);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinValue implements JoinValue {
  const _JoinValue({required this.join});
  factory _JoinValue.fromJson(Map<String, dynamic> json) => _$JoinValueFromJson(json);

@override final  JoinString join;

/// Create a copy of JoinValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinValueCopyWith<_JoinValue> get copyWith => __$JoinValueCopyWithImpl<_JoinValue>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JoinValueToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinValue&&(identical(other.join, join) || other.join == join));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,join);

@override
String toString() {
  return 'JoinValue(join: $join)';
}


}

/// @nodoc
abstract mixin class _$JoinValueCopyWith<$Res> implements $JoinValueCopyWith<$Res> {
  factory _$JoinValueCopyWith(_JoinValue value, $Res Function(_JoinValue) _then) = __$JoinValueCopyWithImpl;
@override @useResult
$Res call({
 JoinString join
});




}
/// @nodoc
class __$JoinValueCopyWithImpl<$Res>
    implements _$JoinValueCopyWith<$Res> {
  __$JoinValueCopyWithImpl(this._self, this._then);

  final _JoinValue _self;
  final $Res Function(_JoinValue) _then;

/// Create a copy of JoinValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? join = null,}) {
  return _then(_JoinValue(
join: null == join ? _self.join : join // ignore: cast_nullable_to_non_nullable
as JoinString,
  ));
}


}

// dart format on
