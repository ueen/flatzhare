// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'move_todo_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MoveTodoRequest {

/// Where the to-do sorts now (within ten years of today).
@JsonKey(name: 'sort_at') DateTime get sortAt;
/// Create a copy of MoveTodoRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoveTodoRequestCopyWith<MoveTodoRequest> get copyWith => _$MoveTodoRequestCopyWithImpl<MoveTodoRequest>(this as MoveTodoRequest, _$identity);

  /// Serializes this MoveTodoRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoveTodoRequest&&(identical(other.sortAt, sortAt) || other.sortAt == sortAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sortAt);

@override
String toString() {
  return 'MoveTodoRequest(sortAt: $sortAt)';
}


}

/// @nodoc
abstract mixin class $MoveTodoRequestCopyWith<$Res>  {
  factory $MoveTodoRequestCopyWith(MoveTodoRequest value, $Res Function(MoveTodoRequest) _then) = _$MoveTodoRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'sort_at') DateTime sortAt
});




}
/// @nodoc
class _$MoveTodoRequestCopyWithImpl<$Res>
    implements $MoveTodoRequestCopyWith<$Res> {
  _$MoveTodoRequestCopyWithImpl(this._self, this._then);

  final MoveTodoRequest _self;
  final $Res Function(MoveTodoRequest) _then;

/// Create a copy of MoveTodoRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sortAt = null,}) {
  return _then(_self.copyWith(
sortAt: null == sortAt ? _self.sortAt : sortAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [MoveTodoRequest].
extension MoveTodoRequestPatterns on MoveTodoRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoveTodoRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoveTodoRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoveTodoRequest value)  $default,){
final _that = this;
switch (_that) {
case _MoveTodoRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoveTodoRequest value)?  $default,){
final _that = this;
switch (_that) {
case _MoveTodoRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'sort_at')  DateTime sortAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoveTodoRequest() when $default != null:
return $default(_that.sortAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'sort_at')  DateTime sortAt)  $default,) {final _that = this;
switch (_that) {
case _MoveTodoRequest():
return $default(_that.sortAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'sort_at')  DateTime sortAt)?  $default,) {final _that = this;
switch (_that) {
case _MoveTodoRequest() when $default != null:
return $default(_that.sortAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoveTodoRequest implements MoveTodoRequest {
  const _MoveTodoRequest({@JsonKey(name: 'sort_at') required this.sortAt});
  factory _MoveTodoRequest.fromJson(Map<String, dynamic> json) => _$MoveTodoRequestFromJson(json);

/// Where the to-do sorts now (within ten years of today).
@override@JsonKey(name: 'sort_at') final  DateTime sortAt;

/// Create a copy of MoveTodoRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoveTodoRequestCopyWith<_MoveTodoRequest> get copyWith => __$MoveTodoRequestCopyWithImpl<_MoveTodoRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoveTodoRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoveTodoRequest&&(identical(other.sortAt, sortAt) || other.sortAt == sortAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,sortAt);

@override
String toString() {
  return 'MoveTodoRequest(sortAt: $sortAt)';
}


}

/// @nodoc
abstract mixin class _$MoveTodoRequestCopyWith<$Res> implements $MoveTodoRequestCopyWith<$Res> {
  factory _$MoveTodoRequestCopyWith(_MoveTodoRequest value, $Res Function(_MoveTodoRequest) _then) = __$MoveTodoRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'sort_at') DateTime sortAt
});




}
/// @nodoc
class __$MoveTodoRequestCopyWithImpl<$Res>
    implements _$MoveTodoRequestCopyWith<$Res> {
  __$MoveTodoRequestCopyWithImpl(this._self, this._then);

  final _MoveTodoRequest _self;
  final $Res Function(_MoveTodoRequest) _then;

/// Create a copy of MoveTodoRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sortAt = null,}) {
  return _then(_MoveTodoRequest(
sortAt: null == sortAt ? _self.sortAt : sortAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
