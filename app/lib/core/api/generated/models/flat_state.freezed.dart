// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flat_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FlatState {

/// The caller's member id.
@JsonKey(name: 'me_id') String get meId; Flat get flat; List<Member> get members;
/// Create a copy of FlatState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlatStateCopyWith<FlatState> get copyWith => _$FlatStateCopyWithImpl<FlatState>(this as FlatState, _$identity);

  /// Serializes this FlatState to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlatState&&(identical(other.meId, meId) || other.meId == meId)&&(identical(other.flat, flat) || other.flat == flat)&&const DeepCollectionEquality().equals(other.members, members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meId,flat,const DeepCollectionEquality().hash(members));

@override
String toString() {
  return 'FlatState(meId: $meId, flat: $flat, members: $members)';
}


}

/// @nodoc
abstract mixin class $FlatStateCopyWith<$Res>  {
  factory $FlatStateCopyWith(FlatState value, $Res Function(FlatState) _then) = _$FlatStateCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'me_id') String meId, Flat flat, List<Member> members
});


$FlatCopyWith<$Res> get flat;

}
/// @nodoc
class _$FlatStateCopyWithImpl<$Res>
    implements $FlatStateCopyWith<$Res> {
  _$FlatStateCopyWithImpl(this._self, this._then);

  final FlatState _self;
  final $Res Function(FlatState) _then;

/// Create a copy of FlatState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? meId = null,Object? flat = null,Object? members = null,}) {
  return _then(_self.copyWith(
meId: null == meId ? _self.meId : meId // ignore: cast_nullable_to_non_nullable
as String,flat: null == flat ? _self.flat : flat // ignore: cast_nullable_to_non_nullable
as Flat,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,
  ));
}
/// Create a copy of FlatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FlatCopyWith<$Res> get flat {
  
  return $FlatCopyWith<$Res>(_self.flat, (value) {
    return _then(_self.copyWith(flat: value));
  });
}
}


/// Adds pattern-matching-related methods to [FlatState].
extension FlatStatePatterns on FlatState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlatState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlatState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlatState value)  $default,){
final _that = this;
switch (_that) {
case _FlatState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlatState value)?  $default,){
final _that = this;
switch (_that) {
case _FlatState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'me_id')  String meId,  Flat flat,  List<Member> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlatState() when $default != null:
return $default(_that.meId,_that.flat,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'me_id')  String meId,  Flat flat,  List<Member> members)  $default,) {final _that = this;
switch (_that) {
case _FlatState():
return $default(_that.meId,_that.flat,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'me_id')  String meId,  Flat flat,  List<Member> members)?  $default,) {final _that = this;
switch (_that) {
case _FlatState() when $default != null:
return $default(_that.meId,_that.flat,_that.members);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FlatState implements FlatState {
  const _FlatState({@JsonKey(name: 'me_id') required this.meId, required this.flat, required final  List<Member> members}): _members = members;
  factory _FlatState.fromJson(Map<String, dynamic> json) => _$FlatStateFromJson(json);

/// The caller's member id.
@override@JsonKey(name: 'me_id') final  String meId;
@override final  Flat flat;
 final  List<Member> _members;
@override List<Member> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of FlatState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlatStateCopyWith<_FlatState> get copyWith => __$FlatStateCopyWithImpl<_FlatState>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlatStateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlatState&&(identical(other.meId, meId) || other.meId == meId)&&(identical(other.flat, flat) || other.flat == flat)&&const DeepCollectionEquality().equals(other._members, _members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,meId,flat,const DeepCollectionEquality().hash(_members));

@override
String toString() {
  return 'FlatState(meId: $meId, flat: $flat, members: $members)';
}


}

/// @nodoc
abstract mixin class _$FlatStateCopyWith<$Res> implements $FlatStateCopyWith<$Res> {
  factory _$FlatStateCopyWith(_FlatState value, $Res Function(_FlatState) _then) = __$FlatStateCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'me_id') String meId, Flat flat, List<Member> members
});


@override $FlatCopyWith<$Res> get flat;

}
/// @nodoc
class __$FlatStateCopyWithImpl<$Res>
    implements _$FlatStateCopyWith<$Res> {
  __$FlatStateCopyWithImpl(this._self, this._then);

  final _FlatState _self;
  final $Res Function(_FlatState) _then;

/// Create a copy of FlatState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? meId = null,Object? flat = null,Object? members = null,}) {
  return _then(_FlatState(
meId: null == meId ? _self.meId : meId // ignore: cast_nullable_to_non_nullable
as String,flat: null == flat ? _self.flat : flat // ignore: cast_nullable_to_non_nullable
as Flat,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<Member>,
  ));
}

/// Create a copy of FlatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FlatCopyWith<$Res> get flat {
  
  return $FlatCopyWith<$Res>(_self.flat, (value) {
    return _then(_self.copyWith(flat: value));
  });
}
}

// dart format on
