// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'assign_task_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AssignTaskRequest {

@JsonKey(name: 'member_id') String get memberId;
/// Create a copy of AssignTaskRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AssignTaskRequestCopyWith<AssignTaskRequest> get copyWith => _$AssignTaskRequestCopyWithImpl<AssignTaskRequest>(this as AssignTaskRequest, _$identity);

  /// Serializes this AssignTaskRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AssignTaskRequest&&(identical(other.memberId, memberId) || other.memberId == memberId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId);

@override
String toString() {
  return 'AssignTaskRequest(memberId: $memberId)';
}


}

/// @nodoc
abstract mixin class $AssignTaskRequestCopyWith<$Res>  {
  factory $AssignTaskRequestCopyWith(AssignTaskRequest value, $Res Function(AssignTaskRequest) _then) = _$AssignTaskRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'member_id') String memberId
});




}
/// @nodoc
class _$AssignTaskRequestCopyWithImpl<$Res>
    implements $AssignTaskRequestCopyWith<$Res> {
  _$AssignTaskRequestCopyWithImpl(this._self, this._then);

  final AssignTaskRequest _self;
  final $Res Function(AssignTaskRequest) _then;

/// Create a copy of AssignTaskRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,}) {
  return _then(_self.copyWith(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AssignTaskRequest].
extension AssignTaskRequestPatterns on AssignTaskRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AssignTaskRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AssignTaskRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AssignTaskRequest value)  $default,){
final _that = this;
switch (_that) {
case _AssignTaskRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AssignTaskRequest value)?  $default,){
final _that = this;
switch (_that) {
case _AssignTaskRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AssignTaskRequest() when $default != null:
return $default(_that.memberId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId)  $default,) {final _that = this;
switch (_that) {
case _AssignTaskRequest():
return $default(_that.memberId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'member_id')  String memberId)?  $default,) {final _that = this;
switch (_that) {
case _AssignTaskRequest() when $default != null:
return $default(_that.memberId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AssignTaskRequest implements AssignTaskRequest {
  const _AssignTaskRequest({@JsonKey(name: 'member_id') required this.memberId});
  factory _AssignTaskRequest.fromJson(Map<String, dynamic> json) => _$AssignTaskRequestFromJson(json);

@override@JsonKey(name: 'member_id') final  String memberId;

/// Create a copy of AssignTaskRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AssignTaskRequestCopyWith<_AssignTaskRequest> get copyWith => __$AssignTaskRequestCopyWithImpl<_AssignTaskRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AssignTaskRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AssignTaskRequest&&(identical(other.memberId, memberId) || other.memberId == memberId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId);

@override
String toString() {
  return 'AssignTaskRequest(memberId: $memberId)';
}


}

/// @nodoc
abstract mixin class _$AssignTaskRequestCopyWith<$Res> implements $AssignTaskRequestCopyWith<$Res> {
  factory _$AssignTaskRequestCopyWith(_AssignTaskRequest value, $Res Function(_AssignTaskRequest) _then) = __$AssignTaskRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'member_id') String memberId
});




}
/// @nodoc
class __$AssignTaskRequestCopyWithImpl<$Res>
    implements _$AssignTaskRequestCopyWith<$Res> {
  __$AssignTaskRequestCopyWithImpl(this._self, this._then);

  final _AssignTaskRequest _self;
  final $Res Function(_AssignTaskRequest) _then;

/// Create a copy of AssignTaskRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,}) {
  return _then(_AssignTaskRequest(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
