// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_cost.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedCost {

 String get id; String get title;@JsonKey(name: 'amount_cents') Cents get amountCents; FixedCostInterval get interval;/// amount_cents per month (quarterly ÷ 3, yearly ÷ 12, rounded to cents).
@JsonKey(name: 'monthly_cents') int get monthlyCents;/// The member who pays the landlord / provider. Null: nobody in particular, e.g. it's paid from a shared flat account, so nobody pays anybody for it. (Apps before 0.9.0 get an empty string instead.)
@JsonKey(name: 'paid_by') String? get paidBy;/// Shared equally by everyone in the flat instead of by the flat's split (e.g. utilities).
@JsonKey(name: 'split_equally') bool get splitEqually;/// Paused fixed costs count for nobody.
 bool get active;/// What each current member pays of it per month. Empty when paused.
 List<ExpenseShare> get shares;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt; int get version;
/// Create a copy of FixedCost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedCostCopyWith<FixedCost> get copyWith => _$FixedCostCopyWithImpl<FixedCost>(this as FixedCost, _$identity);

  /// Serializes this FixedCost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedCost&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.monthlyCents, monthlyCents) || other.monthlyCents == monthlyCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.splitEqually, splitEqually) || other.splitEqually == splitEqually)&&(identical(other.active, active) || other.active == active)&&const DeepCollectionEquality().equals(other.shares, shares)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,amountCents,interval,monthlyCents,paidBy,splitEqually,active,const DeepCollectionEquality().hash(shares),createdAt,updatedAt,version);

@override
String toString() {
  return 'FixedCost(id: $id, title: $title, amountCents: $amountCents, interval: $interval, monthlyCents: $monthlyCents, paidBy: $paidBy, splitEqually: $splitEqually, active: $active, shares: $shares, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class $FixedCostCopyWith<$Res>  {
  factory $FixedCostCopyWith(FixedCost value, $Res Function(FixedCost) _then) = _$FixedCostCopyWithImpl;
@useResult
$Res call({
 String id, String title,@JsonKey(name: 'amount_cents') Cents amountCents, FixedCostInterval interval,@JsonKey(name: 'monthly_cents') int monthlyCents,@JsonKey(name: 'paid_by') String? paidBy,@JsonKey(name: 'split_equally') bool splitEqually, bool active, List<ExpenseShare> shares,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class _$FixedCostCopyWithImpl<$Res>
    implements $FixedCostCopyWith<$Res> {
  _$FixedCostCopyWithImpl(this._self, this._then);

  final FixedCost _self;
  final $Res Function(FixedCost) _then;

/// Create a copy of FixedCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? amountCents = null,Object? interval = null,Object? monthlyCents = null,Object? paidBy = freezed,Object? splitEqually = null,Object? active = null,Object? shares = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as Cents,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval,monthlyCents: null == monthlyCents ? _self.monthlyCents : monthlyCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: freezed == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String?,splitEqually: null == splitEqually ? _self.splitEqually : splitEqually // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FixedCost].
extension FixedCostPatterns on FixedCost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedCost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedCost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedCost value)  $default,){
final _that = this;
switch (_that) {
case _FixedCost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedCost value)?  $default,){
final _that = this;
switch (_that) {
case _FixedCost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'amount_cents')  Cents amountCents,  FixedCostInterval interval, @JsonKey(name: 'monthly_cents')  int monthlyCents, @JsonKey(name: 'paid_by')  String? paidBy, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedCost() when $default != null:
return $default(_that.id,_that.title,_that.amountCents,_that.interval,_that.monthlyCents,_that.paidBy,_that.splitEqually,_that.active,_that.shares,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'amount_cents')  Cents amountCents,  FixedCostInterval interval, @JsonKey(name: 'monthly_cents')  int monthlyCents, @JsonKey(name: 'paid_by')  String? paidBy, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)  $default,) {final _that = this;
switch (_that) {
case _FixedCost():
return $default(_that.id,_that.title,_that.amountCents,_that.interval,_that.monthlyCents,_that.paidBy,_that.splitEqually,_that.active,_that.shares,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title, @JsonKey(name: 'amount_cents')  Cents amountCents,  FixedCostInterval interval, @JsonKey(name: 'monthly_cents')  int monthlyCents, @JsonKey(name: 'paid_by')  String? paidBy, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,) {final _that = this;
switch (_that) {
case _FixedCost() when $default != null:
return $default(_that.id,_that.title,_that.amountCents,_that.interval,_that.monthlyCents,_that.paidBy,_that.splitEqually,_that.active,_that.shares,_that.createdAt,_that.updatedAt,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedCost implements FixedCost {
  const _FixedCost({required this.id, required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, required this.interval, @JsonKey(name: 'monthly_cents') required this.monthlyCents, @JsonKey(name: 'paid_by') required this.paidBy, @JsonKey(name: 'split_equally') required this.splitEqually, required this.active, required final  List<ExpenseShare> shares, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version}): _shares = shares;
  factory _FixedCost.fromJson(Map<String, dynamic> json) => _$FixedCostFromJson(json);

@override final  String id;
@override final  String title;
@override@JsonKey(name: 'amount_cents') final  Cents amountCents;
@override final  FixedCostInterval interval;
/// amount_cents per month (quarterly ÷ 3, yearly ÷ 12, rounded to cents).
@override@JsonKey(name: 'monthly_cents') final  int monthlyCents;
/// The member who pays the landlord / provider. Null: nobody in particular, e.g. it's paid from a shared flat account, so nobody pays anybody for it. (Apps before 0.9.0 get an empty string instead.)
@override@JsonKey(name: 'paid_by') final  String? paidBy;
/// Shared equally by everyone in the flat instead of by the flat's split (e.g. utilities).
@override@JsonKey(name: 'split_equally') final  bool splitEqually;
/// Paused fixed costs count for nobody.
@override final  bool active;
/// What each current member pays of it per month. Empty when paused.
 final  List<ExpenseShare> _shares;
/// What each current member pays of it per month. Empty when paused.
@override List<ExpenseShare> get shares {
  if (_shares is EqualUnmodifiableListView) return _shares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shares);
}

@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override final  int version;

/// Create a copy of FixedCost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedCostCopyWith<_FixedCost> get copyWith => __$FixedCostCopyWithImpl<_FixedCost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedCostToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedCost&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.monthlyCents, monthlyCents) || other.monthlyCents == monthlyCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.splitEqually, splitEqually) || other.splitEqually == splitEqually)&&(identical(other.active, active) || other.active == active)&&const DeepCollectionEquality().equals(other._shares, _shares)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,amountCents,interval,monthlyCents,paidBy,splitEqually,active,const DeepCollectionEquality().hash(_shares),createdAt,updatedAt,version);

@override
String toString() {
  return 'FixedCost(id: $id, title: $title, amountCents: $amountCents, interval: $interval, monthlyCents: $monthlyCents, paidBy: $paidBy, splitEqually: $splitEqually, active: $active, shares: $shares, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class _$FixedCostCopyWith<$Res> implements $FixedCostCopyWith<$Res> {
  factory _$FixedCostCopyWith(_FixedCost value, $Res Function(_FixedCost) _then) = __$FixedCostCopyWithImpl;
@override @useResult
$Res call({
 String id, String title,@JsonKey(name: 'amount_cents') Cents amountCents, FixedCostInterval interval,@JsonKey(name: 'monthly_cents') int monthlyCents,@JsonKey(name: 'paid_by') String? paidBy,@JsonKey(name: 'split_equally') bool splitEqually, bool active, List<ExpenseShare> shares,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class __$FixedCostCopyWithImpl<$Res>
    implements _$FixedCostCopyWith<$Res> {
  __$FixedCostCopyWithImpl(this._self, this._then);

  final _FixedCost _self;
  final $Res Function(_FixedCost) _then;

/// Create a copy of FixedCost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? amountCents = null,Object? interval = null,Object? monthlyCents = null,Object? paidBy = freezed,Object? splitEqually = null,Object? active = null,Object? shares = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_FixedCost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as Cents,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval,monthlyCents: null == monthlyCents ? _self.monthlyCents : monthlyCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: freezed == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String?,splitEqually: null == splitEqually ? _self.splitEqually : splitEqually // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,shares: null == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
