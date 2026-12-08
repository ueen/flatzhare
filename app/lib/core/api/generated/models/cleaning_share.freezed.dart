// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_share.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningShare {

@JsonKey(name: 'member_id') String get memberId;/// Tasks done.
 int get done;/// Effort done (a task is 3, a small task 1).
 int get effort;/// The effort that would be their equal share of the days they were home.
@JsonKey(name: 'fair_effort') num get fairEffort;
/// Create a copy of CleaningShare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningShareCopyWith<CleaningShare> get copyWith => _$CleaningShareCopyWithImpl<CleaningShare>(this as CleaningShare, _$identity);

  /// Serializes this CleaningShare to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningShare&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.done, done) || other.done == done)&&(identical(other.effort, effort) || other.effort == effort)&&(identical(other.fairEffort, fairEffort) || other.fairEffort == fairEffort));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,done,effort,fairEffort);

@override
String toString() {
  return 'CleaningShare(memberId: $memberId, done: $done, effort: $effort, fairEffort: $fairEffort)';
}


}

/// @nodoc
abstract mixin class $CleaningShareCopyWith<$Res>  {
  factory $CleaningShareCopyWith(CleaningShare value, $Res Function(CleaningShare) _then) = _$CleaningShareCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'member_id') String memberId, int done, int effort,@JsonKey(name: 'fair_effort') num fairEffort
});




}
/// @nodoc
class _$CleaningShareCopyWithImpl<$Res>
    implements $CleaningShareCopyWith<$Res> {
  _$CleaningShareCopyWithImpl(this._self, this._then);

  final CleaningShare _self;
  final $Res Function(CleaningShare) _then;

/// Create a copy of CleaningShare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? done = null,Object? effort = null,Object? fairEffort = null,}) {
  return _then(_self.copyWith(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,effort: null == effort ? _self.effort : effort // ignore: cast_nullable_to_non_nullable
as int,fairEffort: null == fairEffort ? _self.fairEffort : fairEffort // ignore: cast_nullable_to_non_nullable
as num,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningShare].
extension CleaningSharePatterns on CleaningShare {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningShare value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningShare() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningShare value)  $default,){
final _that = this;
switch (_that) {
case _CleaningShare():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningShare value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningShare() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId,  int done,  int effort, @JsonKey(name: 'fair_effort')  num fairEffort)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningShare() when $default != null:
return $default(_that.memberId,_that.done,_that.effort,_that.fairEffort);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId,  int done,  int effort, @JsonKey(name: 'fair_effort')  num fairEffort)  $default,) {final _that = this;
switch (_that) {
case _CleaningShare():
return $default(_that.memberId,_that.done,_that.effort,_that.fairEffort);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'member_id')  String memberId,  int done,  int effort, @JsonKey(name: 'fair_effort')  num fairEffort)?  $default,) {final _that = this;
switch (_that) {
case _CleaningShare() when $default != null:
return $default(_that.memberId,_that.done,_that.effort,_that.fairEffort);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningShare implements CleaningShare {
  const _CleaningShare({@JsonKey(name: 'member_id') required this.memberId, required this.done, required this.effort, @JsonKey(name: 'fair_effort') required this.fairEffort});
  factory _CleaningShare.fromJson(Map<String, dynamic> json) => _$CleaningShareFromJson(json);

@override@JsonKey(name: 'member_id') final  String memberId;
/// Tasks done.
@override final  int done;
/// Effort done (a task is 3, a small task 1).
@override final  int effort;
/// The effort that would be their equal share of the days they were home.
@override@JsonKey(name: 'fair_effort') final  num fairEffort;

/// Create a copy of CleaningShare
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningShareCopyWith<_CleaningShare> get copyWith => __$CleaningShareCopyWithImpl<_CleaningShare>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningShareToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningShare&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.done, done) || other.done == done)&&(identical(other.effort, effort) || other.effort == effort)&&(identical(other.fairEffort, fairEffort) || other.fairEffort == fairEffort));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,done,effort,fairEffort);

@override
String toString() {
  return 'CleaningShare(memberId: $memberId, done: $done, effort: $effort, fairEffort: $fairEffort)';
}


}

/// @nodoc
abstract mixin class _$CleaningShareCopyWith<$Res> implements $CleaningShareCopyWith<$Res> {
  factory _$CleaningShareCopyWith(_CleaningShare value, $Res Function(_CleaningShare) _then) = __$CleaningShareCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'member_id') String memberId, int done, int effort,@JsonKey(name: 'fair_effort') num fairEffort
});




}
/// @nodoc
class __$CleaningShareCopyWithImpl<$Res>
    implements _$CleaningShareCopyWith<$Res> {
  __$CleaningShareCopyWithImpl(this._self, this._then);

  final _CleaningShare _self;
  final $Res Function(_CleaningShare) _then;

/// Create a copy of CleaningShare
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? done = null,Object? effort = null,Object? fairEffort = null,}) {
  return _then(_CleaningShare(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,effort: null == effort ? _self.effort : effort // ignore: cast_nullable_to_non_nullable
as int,fairEffort: null == fairEffort ? _self.fairEffort : fairEffort // ignore: cast_nullable_to_non_nullable
as num,
  ));
}


}

// dart format on
