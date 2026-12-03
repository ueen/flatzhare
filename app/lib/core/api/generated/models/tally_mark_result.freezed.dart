// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tally_mark_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TallyMarkResult {

@JsonKey(name: 'mark_id') String get markId; Tally get tally;
/// Create a copy of TallyMarkResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TallyMarkResultCopyWith<TallyMarkResult> get copyWith => _$TallyMarkResultCopyWithImpl<TallyMarkResult>(this as TallyMarkResult, _$identity);

  /// Serializes this TallyMarkResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TallyMarkResult&&(identical(other.markId, markId) || other.markId == markId)&&(identical(other.tally, tally) || other.tally == tally));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,markId,tally);

@override
String toString() {
  return 'TallyMarkResult(markId: $markId, tally: $tally)';
}


}

/// @nodoc
abstract mixin class $TallyMarkResultCopyWith<$Res>  {
  factory $TallyMarkResultCopyWith(TallyMarkResult value, $Res Function(TallyMarkResult) _then) = _$TallyMarkResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'mark_id') String markId, Tally tally
});


$TallyCopyWith<$Res> get tally;

}
/// @nodoc
class _$TallyMarkResultCopyWithImpl<$Res>
    implements $TallyMarkResultCopyWith<$Res> {
  _$TallyMarkResultCopyWithImpl(this._self, this._then);

  final TallyMarkResult _self;
  final $Res Function(TallyMarkResult) _then;

/// Create a copy of TallyMarkResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? markId = null,Object? tally = null,}) {
  return _then(_self.copyWith(
markId: null == markId ? _self.markId : markId // ignore: cast_nullable_to_non_nullable
as String,tally: null == tally ? _self.tally : tally // ignore: cast_nullable_to_non_nullable
as Tally,
  ));
}
/// Create a copy of TallyMarkResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TallyCopyWith<$Res> get tally {
  
  return $TallyCopyWith<$Res>(_self.tally, (value) {
    return _then(_self.copyWith(tally: value));
  });
}
}


/// Adds pattern-matching-related methods to [TallyMarkResult].
extension TallyMarkResultPatterns on TallyMarkResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TallyMarkResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TallyMarkResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TallyMarkResult value)  $default,){
final _that = this;
switch (_that) {
case _TallyMarkResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TallyMarkResult value)?  $default,){
final _that = this;
switch (_that) {
case _TallyMarkResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'mark_id')  String markId,  Tally tally)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TallyMarkResult() when $default != null:
return $default(_that.markId,_that.tally);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'mark_id')  String markId,  Tally tally)  $default,) {final _that = this;
switch (_that) {
case _TallyMarkResult():
return $default(_that.markId,_that.tally);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'mark_id')  String markId,  Tally tally)?  $default,) {final _that = this;
switch (_that) {
case _TallyMarkResult() when $default != null:
return $default(_that.markId,_that.tally);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TallyMarkResult implements TallyMarkResult {
  const _TallyMarkResult({@JsonKey(name: 'mark_id') required this.markId, required this.tally});
  factory _TallyMarkResult.fromJson(Map<String, dynamic> json) => _$TallyMarkResultFromJson(json);

@override@JsonKey(name: 'mark_id') final  String markId;
@override final  Tally tally;

/// Create a copy of TallyMarkResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TallyMarkResultCopyWith<_TallyMarkResult> get copyWith => __$TallyMarkResultCopyWithImpl<_TallyMarkResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TallyMarkResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TallyMarkResult&&(identical(other.markId, markId) || other.markId == markId)&&(identical(other.tally, tally) || other.tally == tally));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,markId,tally);

@override
String toString() {
  return 'TallyMarkResult(markId: $markId, tally: $tally)';
}


}

/// @nodoc
abstract mixin class _$TallyMarkResultCopyWith<$Res> implements $TallyMarkResultCopyWith<$Res> {
  factory _$TallyMarkResultCopyWith(_TallyMarkResult value, $Res Function(_TallyMarkResult) _then) = __$TallyMarkResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'mark_id') String markId, Tally tally
});


@override $TallyCopyWith<$Res> get tally;

}
/// @nodoc
class __$TallyMarkResultCopyWithImpl<$Res>
    implements _$TallyMarkResultCopyWith<$Res> {
  __$TallyMarkResultCopyWithImpl(this._self, this._then);

  final _TallyMarkResult _self;
  final $Res Function(_TallyMarkResult) _then;

/// Create a copy of TallyMarkResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? markId = null,Object? tally = null,}) {
  return _then(_TallyMarkResult(
markId: null == markId ? _self.markId : markId // ignore: cast_nullable_to_non_nullable
as String,tally: null == tally ? _self.tally : tally // ignore: cast_nullable_to_non_nullable
as Tally,
  ));
}

/// Create a copy of TallyMarkResult
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TallyCopyWith<$Res> get tally {
  
  return $TallyCopyWith<$Res>(_self.tally, (value) {
    return _then(_self.copyWith(tally: value));
  });
}
}

// dart format on
