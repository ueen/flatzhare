// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cost_split.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CostSplit {

 CostSplitMode get mode;/// Area mode only, optional. The whole flat in m² (one decimal); when set, the common space is worked out from it instead of equal_share_pct. Not smaller than all rooms together.
@JsonKey(name: 'total_area_m2') num? get totalAreaM2;/// Who shares, with the number their mode needs. Empty for equal.
 List<CostSplitMember> get members;/// Area mode only. The part split equally between everyone listed (the common space).
@JsonKey(name: 'equal_share_pct') int get equalSharePct;
/// Create a copy of CostSplit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CostSplitCopyWith<CostSplit> get copyWith => _$CostSplitCopyWithImpl<CostSplit>(this as CostSplit, _$identity);

  /// Serializes this CostSplit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CostSplit&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.totalAreaM2, totalAreaM2) || other.totalAreaM2 == totalAreaM2)&&const DeepCollectionEquality().equals(other.members, members)&&(identical(other.equalSharePct, equalSharePct) || other.equalSharePct == equalSharePct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,totalAreaM2,const DeepCollectionEquality().hash(members),equalSharePct);

@override
String toString() {
  return 'CostSplit(mode: $mode, totalAreaM2: $totalAreaM2, members: $members, equalSharePct: $equalSharePct)';
}


}

/// @nodoc
abstract mixin class $CostSplitCopyWith<$Res>  {
  factory $CostSplitCopyWith(CostSplit value, $Res Function(CostSplit) _then) = _$CostSplitCopyWithImpl;
@useResult
$Res call({
 CostSplitMode mode,@JsonKey(name: 'total_area_m2') num? totalAreaM2, List<CostSplitMember> members,@JsonKey(name: 'equal_share_pct') int equalSharePct
});




}
/// @nodoc
class _$CostSplitCopyWithImpl<$Res>
    implements $CostSplitCopyWith<$Res> {
  _$CostSplitCopyWithImpl(this._self, this._then);

  final CostSplit _self;
  final $Res Function(CostSplit) _then;

/// Create a copy of CostSplit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? mode = null,Object? totalAreaM2 = freezed,Object? members = null,Object? equalSharePct = null,}) {
  return _then(_self.copyWith(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CostSplitMode,totalAreaM2: freezed == totalAreaM2 ? _self.totalAreaM2 : totalAreaM2 // ignore: cast_nullable_to_non_nullable
as num?,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<CostSplitMember>,equalSharePct: null == equalSharePct ? _self.equalSharePct : equalSharePct // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CostSplit].
extension CostSplitPatterns on CostSplit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CostSplit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CostSplit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CostSplit value)  $default,){
final _that = this;
switch (_that) {
case _CostSplit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CostSplit value)?  $default,){
final _that = this;
switch (_that) {
case _CostSplit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CostSplitMode mode, @JsonKey(name: 'total_area_m2')  num? totalAreaM2,  List<CostSplitMember> members, @JsonKey(name: 'equal_share_pct')  int equalSharePct)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CostSplit() when $default != null:
return $default(_that.mode,_that.totalAreaM2,_that.members,_that.equalSharePct);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CostSplitMode mode, @JsonKey(name: 'total_area_m2')  num? totalAreaM2,  List<CostSplitMember> members, @JsonKey(name: 'equal_share_pct')  int equalSharePct)  $default,) {final _that = this;
switch (_that) {
case _CostSplit():
return $default(_that.mode,_that.totalAreaM2,_that.members,_that.equalSharePct);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CostSplitMode mode, @JsonKey(name: 'total_area_m2')  num? totalAreaM2,  List<CostSplitMember> members, @JsonKey(name: 'equal_share_pct')  int equalSharePct)?  $default,) {final _that = this;
switch (_that) {
case _CostSplit() when $default != null:
return $default(_that.mode,_that.totalAreaM2,_that.members,_that.equalSharePct);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CostSplit implements CostSplit {
  const _CostSplit({required this.mode, @JsonKey(name: 'total_area_m2') required this.totalAreaM2, required final  List<CostSplitMember> members, @JsonKey(name: 'equal_share_pct') this.equalSharePct = 50}): _members = members;
  factory _CostSplit.fromJson(Map<String, dynamic> json) => _$CostSplitFromJson(json);

@override final  CostSplitMode mode;
/// Area mode only, optional. The whole flat in m² (one decimal); when set, the common space is worked out from it instead of equal_share_pct. Not smaller than all rooms together.
@override@JsonKey(name: 'total_area_m2') final  num? totalAreaM2;
/// Who shares, with the number their mode needs. Empty for equal.
 final  List<CostSplitMember> _members;
/// Who shares, with the number their mode needs. Empty for equal.
@override List<CostSplitMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

/// Area mode only. The part split equally between everyone listed (the common space).
@override@JsonKey(name: 'equal_share_pct') final  int equalSharePct;

/// Create a copy of CostSplit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CostSplitCopyWith<_CostSplit> get copyWith => __$CostSplitCopyWithImpl<_CostSplit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CostSplitToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CostSplit&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.totalAreaM2, totalAreaM2) || other.totalAreaM2 == totalAreaM2)&&const DeepCollectionEquality().equals(other._members, _members)&&(identical(other.equalSharePct, equalSharePct) || other.equalSharePct == equalSharePct));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,mode,totalAreaM2,const DeepCollectionEquality().hash(_members),equalSharePct);

@override
String toString() {
  return 'CostSplit(mode: $mode, totalAreaM2: $totalAreaM2, members: $members, equalSharePct: $equalSharePct)';
}


}

/// @nodoc
abstract mixin class _$CostSplitCopyWith<$Res> implements $CostSplitCopyWith<$Res> {
  factory _$CostSplitCopyWith(_CostSplit value, $Res Function(_CostSplit) _then) = __$CostSplitCopyWithImpl;
@override @useResult
$Res call({
 CostSplitMode mode,@JsonKey(name: 'total_area_m2') num? totalAreaM2, List<CostSplitMember> members,@JsonKey(name: 'equal_share_pct') int equalSharePct
});




}
/// @nodoc
class __$CostSplitCopyWithImpl<$Res>
    implements _$CostSplitCopyWith<$Res> {
  __$CostSplitCopyWithImpl(this._self, this._then);

  final _CostSplit _self;
  final $Res Function(_CostSplit) _then;

/// Create a copy of CostSplit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? mode = null,Object? totalAreaM2 = freezed,Object? members = null,Object? equalSharePct = null,}) {
  return _then(_CostSplit(
mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CostSplitMode,totalAreaM2: freezed == totalAreaM2 ? _self.totalAreaM2 : totalAreaM2 // ignore: cast_nullable_to_non_nullable
as num?,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<CostSplitMember>,equalSharePct: null == equalSharePct ? _self.equalSharePct : equalSharePct // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
