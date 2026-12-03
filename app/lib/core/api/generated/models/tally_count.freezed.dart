// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tally_count.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TallyCount {

@JsonKey(name: 'member_id') String get memberId; int get count;
/// Create a copy of TallyCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TallyCountCopyWith<TallyCount> get copyWith => _$TallyCountCopyWithImpl<TallyCount>(this as TallyCount, _$identity);

  /// Serializes this TallyCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TallyCount&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,count);

@override
String toString() {
  return 'TallyCount(memberId: $memberId, count: $count)';
}


}

/// @nodoc
abstract mixin class $TallyCountCopyWith<$Res>  {
  factory $TallyCountCopyWith(TallyCount value, $Res Function(TallyCount) _then) = _$TallyCountCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'member_id') String memberId, int count
});




}
/// @nodoc
class _$TallyCountCopyWithImpl<$Res>
    implements $TallyCountCopyWith<$Res> {
  _$TallyCountCopyWithImpl(this._self, this._then);

  final TallyCount _self;
  final $Res Function(TallyCount) _then;

/// Create a copy of TallyCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? count = null,}) {
  return _then(_self.copyWith(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TallyCount].
extension TallyCountPatterns on TallyCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TallyCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TallyCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TallyCount value)  $default,){
final _that = this;
switch (_that) {
case _TallyCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TallyCount value)?  $default,){
final _that = this;
switch (_that) {
case _TallyCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TallyCount() when $default != null:
return $default(_that.memberId,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId,  int count)  $default,) {final _that = this;
switch (_that) {
case _TallyCount():
return $default(_that.memberId,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'member_id')  String memberId,  int count)?  $default,) {final _that = this;
switch (_that) {
case _TallyCount() when $default != null:
return $default(_that.memberId,_that.count);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TallyCount implements TallyCount {
  const _TallyCount({@JsonKey(name: 'member_id') required this.memberId, required this.count});
  factory _TallyCount.fromJson(Map<String, dynamic> json) => _$TallyCountFromJson(json);

@override@JsonKey(name: 'member_id') final  String memberId;
@override final  int count;

/// Create a copy of TallyCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TallyCountCopyWith<_TallyCount> get copyWith => __$TallyCountCopyWithImpl<_TallyCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TallyCountToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TallyCount&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.count, count) || other.count == count));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,count);

@override
String toString() {
  return 'TallyCount(memberId: $memberId, count: $count)';
}


}

/// @nodoc
abstract mixin class _$TallyCountCopyWith<$Res> implements $TallyCountCopyWith<$Res> {
  factory _$TallyCountCopyWith(_TallyCount value, $Res Function(_TallyCount) _then) = __$TallyCountCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'member_id') String memberId, int count
});




}
/// @nodoc
class __$TallyCountCopyWithImpl<$Res>
    implements _$TallyCountCopyWith<$Res> {
  __$TallyCountCopyWithImpl(this._self, this._then);

  final _TallyCount _self;
  final $Res Function(_TallyCount) _then;

/// Create a copy of TallyCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? count = null,}) {
  return _then(_TallyCount(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
