// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_fixed_split.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupFixedSplit {

 CostSplit? get split;@JsonKey(name: 'buffer_cents') int? get bufferCents;
/// Create a copy of BackupFixedSplit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupFixedSplitCopyWith<BackupFixedSplit> get copyWith => _$BackupFixedSplitCopyWithImpl<BackupFixedSplit>(this as BackupFixedSplit, _$identity);

  /// Serializes this BackupFixedSplit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupFixedSplit&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,split,bufferCents);

@override
String toString() {
  return 'BackupFixedSplit(split: $split, bufferCents: $bufferCents)';
}


}

/// @nodoc
abstract mixin class $BackupFixedSplitCopyWith<$Res>  {
  factory $BackupFixedSplitCopyWith(BackupFixedSplit value, $Res Function(BackupFixedSplit) _then) = _$BackupFixedSplitCopyWithImpl;
@useResult
$Res call({
 CostSplit? split,@JsonKey(name: 'buffer_cents') int? bufferCents
});


$CostSplitCopyWith<$Res>? get split;

}
/// @nodoc
class _$BackupFixedSplitCopyWithImpl<$Res>
    implements $BackupFixedSplitCopyWith<$Res> {
  _$BackupFixedSplitCopyWithImpl(this._self, this._then);

  final BackupFixedSplit _self;
  final $Res Function(BackupFixedSplit) _then;

/// Create a copy of BackupFixedSplit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? split = freezed,Object? bufferCents = freezed,}) {
  return _then(_self.copyWith(
split: freezed == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit?,bufferCents: freezed == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of BackupFixedSplit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res>? get split {
    if (_self.split == null) {
    return null;
  }

  return $CostSplitCopyWith<$Res>(_self.split!, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}


/// Adds pattern-matching-related methods to [BackupFixedSplit].
extension BackupFixedSplitPatterns on BackupFixedSplit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupFixedSplit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupFixedSplit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupFixedSplit value)  $default,){
final _that = this;
switch (_that) {
case _BackupFixedSplit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupFixedSplit value)?  $default,){
final _that = this;
switch (_that) {
case _BackupFixedSplit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CostSplit? split, @JsonKey(name: 'buffer_cents')  int? bufferCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupFixedSplit() when $default != null:
return $default(_that.split,_that.bufferCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CostSplit? split, @JsonKey(name: 'buffer_cents')  int? bufferCents)  $default,) {final _that = this;
switch (_that) {
case _BackupFixedSplit():
return $default(_that.split,_that.bufferCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CostSplit? split, @JsonKey(name: 'buffer_cents')  int? bufferCents)?  $default,) {final _that = this;
switch (_that) {
case _BackupFixedSplit() when $default != null:
return $default(_that.split,_that.bufferCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupFixedSplit implements BackupFixedSplit {
  const _BackupFixedSplit({this.split, @JsonKey(name: 'buffer_cents') this.bufferCents});
  factory _BackupFixedSplit.fromJson(Map<String, dynamic> json) => _$BackupFixedSplitFromJson(json);

@override final  CostSplit? split;
@override@JsonKey(name: 'buffer_cents') final  int? bufferCents;

/// Create a copy of BackupFixedSplit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupFixedSplitCopyWith<_BackupFixedSplit> get copyWith => __$BackupFixedSplitCopyWithImpl<_BackupFixedSplit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupFixedSplitToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupFixedSplit&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,split,bufferCents);

@override
String toString() {
  return 'BackupFixedSplit(split: $split, bufferCents: $bufferCents)';
}


}

/// @nodoc
abstract mixin class _$BackupFixedSplitCopyWith<$Res> implements $BackupFixedSplitCopyWith<$Res> {
  factory _$BackupFixedSplitCopyWith(_BackupFixedSplit value, $Res Function(_BackupFixedSplit) _then) = __$BackupFixedSplitCopyWithImpl;
@override @useResult
$Res call({
 CostSplit? split,@JsonKey(name: 'buffer_cents') int? bufferCents
});


@override $CostSplitCopyWith<$Res>? get split;

}
/// @nodoc
class __$BackupFixedSplitCopyWithImpl<$Res>
    implements _$BackupFixedSplitCopyWith<$Res> {
  __$BackupFixedSplitCopyWithImpl(this._self, this._then);

  final _BackupFixedSplit _self;
  final $Res Function(_BackupFixedSplit) _then;

/// Create a copy of BackupFixedSplit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? split = freezed,Object? bufferCents = freezed,}) {
  return _then(_BackupFixedSplit(
split: freezed == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit?,bufferCents: freezed == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of BackupFixedSplit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res>? get split {
    if (_self.split == null) {
    return null;
  }

  return $CostSplitCopyWith<$Res>(_self.split!, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}

// dart format on
