// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cost_split_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CostSplitMember {

@JsonKey(name: 'member_id') String get memberId;/// Area mode. One decimal. Missing = 0.
@JsonKey(name: 'room_m2') num? get roomM2;/// Percent mode: the share, two decimals. Area mode: optional, this member's share of the whole amount set by hand (room_m2 is then ignored).
 num? get percent;/// Area mode only, optional. This member's share set by hand as an amount; not with percent.
@JsonKey(name: 'amount_cents') int? get amountCents;/// Income mode. Visible to everyone in the flat.
@JsonKey(name: 'net_income_cents') int? get netIncomeCents;
/// Create a copy of CostSplitMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CostSplitMemberCopyWith<CostSplitMember> get copyWith => _$CostSplitMemberCopyWithImpl<CostSplitMember>(this as CostSplitMember, _$identity);

  /// Serializes this CostSplitMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CostSplitMember&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.roomM2, roomM2) || other.roomM2 == roomM2)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.netIncomeCents, netIncomeCents) || other.netIncomeCents == netIncomeCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,roomM2,percent,amountCents,netIncomeCents);

@override
String toString() {
  return 'CostSplitMember(memberId: $memberId, roomM2: $roomM2, percent: $percent, amountCents: $amountCents, netIncomeCents: $netIncomeCents)';
}


}

/// @nodoc
abstract mixin class $CostSplitMemberCopyWith<$Res>  {
  factory $CostSplitMemberCopyWith(CostSplitMember value, $Res Function(CostSplitMember) _then) = _$CostSplitMemberCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'room_m2') num? roomM2, num? percent,@JsonKey(name: 'amount_cents') int? amountCents,@JsonKey(name: 'net_income_cents') int? netIncomeCents
});




}
/// @nodoc
class _$CostSplitMemberCopyWithImpl<$Res>
    implements $CostSplitMemberCopyWith<$Res> {
  _$CostSplitMemberCopyWithImpl(this._self, this._then);

  final CostSplitMember _self;
  final $Res Function(CostSplitMember) _then;

/// Create a copy of CostSplitMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? roomM2 = freezed,Object? percent = freezed,Object? amountCents = freezed,Object? netIncomeCents = freezed,}) {
  return _then(_self.copyWith(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,roomM2: freezed == roomM2 ? _self.roomM2 : roomM2 // ignore: cast_nullable_to_non_nullable
as num?,percent: freezed == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as num?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,netIncomeCents: freezed == netIncomeCents ? _self.netIncomeCents : netIncomeCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [CostSplitMember].
extension CostSplitMemberPatterns on CostSplitMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CostSplitMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CostSplitMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CostSplitMember value)  $default,){
final _that = this;
switch (_that) {
case _CostSplitMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CostSplitMember value)?  $default,){
final _that = this;
switch (_that) {
case _CostSplitMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'room_m2')  num? roomM2,  num? percent, @JsonKey(name: 'amount_cents')  int? amountCents, @JsonKey(name: 'net_income_cents')  int? netIncomeCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CostSplitMember() when $default != null:
return $default(_that.memberId,_that.roomM2,_that.percent,_that.amountCents,_that.netIncomeCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'room_m2')  num? roomM2,  num? percent, @JsonKey(name: 'amount_cents')  int? amountCents, @JsonKey(name: 'net_income_cents')  int? netIncomeCents)  $default,) {final _that = this;
switch (_that) {
case _CostSplitMember():
return $default(_that.memberId,_that.roomM2,_that.percent,_that.amountCents,_that.netIncomeCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'room_m2')  num? roomM2,  num? percent, @JsonKey(name: 'amount_cents')  int? amountCents, @JsonKey(name: 'net_income_cents')  int? netIncomeCents)?  $default,) {final _that = this;
switch (_that) {
case _CostSplitMember() when $default != null:
return $default(_that.memberId,_that.roomM2,_that.percent,_that.amountCents,_that.netIncomeCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CostSplitMember implements CostSplitMember {
  const _CostSplitMember({@JsonKey(name: 'member_id') required this.memberId, @JsonKey(name: 'room_m2') this.roomM2, this.percent, @JsonKey(name: 'amount_cents') this.amountCents, @JsonKey(name: 'net_income_cents') this.netIncomeCents});
  factory _CostSplitMember.fromJson(Map<String, dynamic> json) => _$CostSplitMemberFromJson(json);

@override@JsonKey(name: 'member_id') final  String memberId;
/// Area mode. One decimal. Missing = 0.
@override@JsonKey(name: 'room_m2') final  num? roomM2;
/// Percent mode: the share, two decimals. Area mode: optional, this member's share of the whole amount set by hand (room_m2 is then ignored).
@override final  num? percent;
/// Area mode only, optional. This member's share set by hand as an amount; not with percent.
@override@JsonKey(name: 'amount_cents') final  int? amountCents;
/// Income mode. Visible to everyone in the flat.
@override@JsonKey(name: 'net_income_cents') final  int? netIncomeCents;

/// Create a copy of CostSplitMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CostSplitMemberCopyWith<_CostSplitMember> get copyWith => __$CostSplitMemberCopyWithImpl<_CostSplitMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CostSplitMemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CostSplitMember&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.roomM2, roomM2) || other.roomM2 == roomM2)&&(identical(other.percent, percent) || other.percent == percent)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.netIncomeCents, netIncomeCents) || other.netIncomeCents == netIncomeCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,roomM2,percent,amountCents,netIncomeCents);

@override
String toString() {
  return 'CostSplitMember(memberId: $memberId, roomM2: $roomM2, percent: $percent, amountCents: $amountCents, netIncomeCents: $netIncomeCents)';
}


}

/// @nodoc
abstract mixin class _$CostSplitMemberCopyWith<$Res> implements $CostSplitMemberCopyWith<$Res> {
  factory _$CostSplitMemberCopyWith(_CostSplitMember value, $Res Function(_CostSplitMember) _then) = __$CostSplitMemberCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'room_m2') num? roomM2, num? percent,@JsonKey(name: 'amount_cents') int? amountCents,@JsonKey(name: 'net_income_cents') int? netIncomeCents
});




}
/// @nodoc
class __$CostSplitMemberCopyWithImpl<$Res>
    implements _$CostSplitMemberCopyWith<$Res> {
  __$CostSplitMemberCopyWithImpl(this._self, this._then);

  final _CostSplitMember _self;
  final $Res Function(_CostSplitMember) _then;

/// Create a copy of CostSplitMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? roomM2 = freezed,Object? percent = freezed,Object? amountCents = freezed,Object? netIncomeCents = freezed,}) {
  return _then(_CostSplitMember(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,roomM2: freezed == roomM2 ? _self.roomM2 : roomM2 // ignore: cast_nullable_to_non_nullable
as num?,percent: freezed == percent ? _self.percent : percent // ignore: cast_nullable_to_non_nullable
as num?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,netIncomeCents: freezed == netIncomeCents ? _self.netIncomeCents : netIncomeCents // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
