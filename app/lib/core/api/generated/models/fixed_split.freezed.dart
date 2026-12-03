// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_split.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedSplit {

 CostSplit get split;/// Per person and month, on top of their fixed costs (only for those who pay something).
@JsonKey(name: 'buffer_cents') int get bufferCents;@JsonKey(name: 'updated_at') DateTime? get updatedAt;/// 0 while the flat has never set a split (then it is equal).
 int get version;
/// Create a copy of FixedSplit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedSplitCopyWith<FixedSplit> get copyWith => _$FixedSplitCopyWithImpl<FixedSplit>(this as FixedSplit, _$identity);

  /// Serializes this FixedSplit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedSplit&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,split,bufferCents,updatedAt,version);

@override
String toString() {
  return 'FixedSplit(split: $split, bufferCents: $bufferCents, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class $FixedSplitCopyWith<$Res>  {
  factory $FixedSplitCopyWith(FixedSplit value, $Res Function(FixedSplit) _then) = _$FixedSplitCopyWithImpl;
@useResult
$Res call({
 CostSplit split,@JsonKey(name: 'buffer_cents') int bufferCents,@JsonKey(name: 'updated_at') DateTime? updatedAt, int version
});


$CostSplitCopyWith<$Res> get split;

}
/// @nodoc
class _$FixedSplitCopyWithImpl<$Res>
    implements $FixedSplitCopyWith<$Res> {
  _$FixedSplitCopyWithImpl(this._self, this._then);

  final FixedSplit _self;
  final $Res Function(FixedSplit) _then;

/// Create a copy of FixedSplit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? split = null,Object? bufferCents = null,Object? updatedAt = freezed,Object? version = null,}) {
  return _then(_self.copyWith(
split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of FixedSplit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res> get split {
  
  return $CostSplitCopyWith<$Res>(_self.split, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}


/// Adds pattern-matching-related methods to [FixedSplit].
extension FixedSplitPatterns on FixedSplit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedSplit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedSplit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedSplit value)  $default,){
final _that = this;
switch (_that) {
case _FixedSplit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedSplit value)?  $default,){
final _that = this;
switch (_that) {
case _FixedSplit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedSplit() when $default != null:
return $default(_that.split,_that.bufferCents,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  int version)  $default,) {final _that = this;
switch (_that) {
case _FixedSplit():
return $default(_that.split,_that.bufferCents,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'updated_at')  DateTime? updatedAt,  int version)?  $default,) {final _that = this;
switch (_that) {
case _FixedSplit() when $default != null:
return $default(_that.split,_that.bufferCents,_that.updatedAt,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedSplit implements FixedSplit {
  const _FixedSplit({required this.split, @JsonKey(name: 'buffer_cents') required this.bufferCents, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version});
  factory _FixedSplit.fromJson(Map<String, dynamic> json) => _$FixedSplitFromJson(json);

@override final  CostSplit split;
/// Per person and month, on top of their fixed costs (only for those who pay something).
@override@JsonKey(name: 'buffer_cents') final  int bufferCents;
@override@JsonKey(name: 'updated_at') final  DateTime? updatedAt;
/// 0 while the flat has never set a split (then it is equal).
@override final  int version;

/// Create a copy of FixedSplit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedSplitCopyWith<_FixedSplit> get copyWith => __$FixedSplitCopyWithImpl<_FixedSplit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedSplitToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedSplit&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,split,bufferCents,updatedAt,version);

@override
String toString() {
  return 'FixedSplit(split: $split, bufferCents: $bufferCents, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class _$FixedSplitCopyWith<$Res> implements $FixedSplitCopyWith<$Res> {
  factory _$FixedSplitCopyWith(_FixedSplit value, $Res Function(_FixedSplit) _then) = __$FixedSplitCopyWithImpl;
@override @useResult
$Res call({
 CostSplit split,@JsonKey(name: 'buffer_cents') int bufferCents,@JsonKey(name: 'updated_at') DateTime? updatedAt, int version
});


@override $CostSplitCopyWith<$Res> get split;

}
/// @nodoc
class __$FixedSplitCopyWithImpl<$Res>
    implements _$FixedSplitCopyWith<$Res> {
  __$FixedSplitCopyWithImpl(this._self, this._then);

  final _FixedSplit _self;
  final $Res Function(_FixedSplit) _then;

/// Create a copy of FixedSplit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? split = null,Object? bufferCents = null,Object? updatedAt = freezed,Object? version = null,}) {
  return _then(_FixedSplit(
split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of FixedSplit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res> get split {
  
  return $CostSplitCopyWith<$Res>(_self.split, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}

// dart format on
