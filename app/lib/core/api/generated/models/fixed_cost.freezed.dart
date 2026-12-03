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

 String get id; String get title;@JsonKey(name: 'amount_cents') Cents get amountCents;/// The member who pays the landlord / provider.
@JsonKey(name: 'paid_by') String get paidBy;/// Member ids, or null for everyone in the flat (away or not) when the period starts. With a split mode other than equal, the members the split lists.
@JsonKey(name: 'split_between') List<String>? get splitBetween; FixedCostInterval get interval;/// The first period (`YYYY-MM`).
@JsonKey(name: 'start_month') String get startMonth;/// Paused fixed costs book nothing.
 bool get active;/// The next period that will be booked (`YYYY-MM`).
@JsonKey(name: 'next_period') String get nextPeriod;/// What the amount is made of (display only; the cost is split as a whole).
 List<FixedCostPart> get parts; CostSplit get split;/// Added to every share each period; the booked expense is amount_cents plus all buffers.
@JsonKey(name: 'buffer_cents') int get bufferCents;/// What each current member would pay for one period (buffer included), as it would be booked now.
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedCost&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&const DeepCollectionEquality().equals(other.splitBetween, splitBetween)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.startMonth, startMonth) || other.startMonth == startMonth)&&(identical(other.active, active) || other.active == active)&&(identical(other.nextPeriod, nextPeriod) || other.nextPeriod == nextPeriod)&&const DeepCollectionEquality().equals(other.parts, parts)&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&const DeepCollectionEquality().equals(other.shares, shares)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,amountCents,paidBy,const DeepCollectionEquality().hash(splitBetween),interval,startMonth,active,nextPeriod,const DeepCollectionEquality().hash(parts),split,bufferCents,const DeepCollectionEquality().hash(shares),createdAt,updatedAt,version);

@override
String toString() {
  return 'FixedCost(id: $id, title: $title, amountCents: $amountCents, paidBy: $paidBy, splitBetween: $splitBetween, interval: $interval, startMonth: $startMonth, active: $active, nextPeriod: $nextPeriod, parts: $parts, split: $split, bufferCents: $bufferCents, shares: $shares, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class $FixedCostCopyWith<$Res>  {
  factory $FixedCostCopyWith(FixedCost value, $Res Function(FixedCost) _then) = _$FixedCostCopyWithImpl;
@useResult
$Res call({
 String id, String title,@JsonKey(name: 'amount_cents') Cents amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'split_between') List<String>? splitBetween, FixedCostInterval interval,@JsonKey(name: 'start_month') String startMonth, bool active,@JsonKey(name: 'next_period') String nextPeriod, List<FixedCostPart> parts, CostSplit split,@JsonKey(name: 'buffer_cents') int bufferCents, List<ExpenseShare> shares,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});


$CostSplitCopyWith<$Res> get split;

}
/// @nodoc
class _$FixedCostCopyWithImpl<$Res>
    implements $FixedCostCopyWith<$Res> {
  _$FixedCostCopyWithImpl(this._self, this._then);

  final FixedCost _self;
  final $Res Function(FixedCost) _then;

/// Create a copy of FixedCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? splitBetween = freezed,Object? interval = null,Object? startMonth = null,Object? active = null,Object? nextPeriod = null,Object? parts = null,Object? split = null,Object? bufferCents = null,Object? shares = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as Cents,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,splitBetween: freezed == splitBetween ? _self.splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>?,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval,startMonth: null == startMonth ? _self.startMonth : startMonth // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,nextPeriod: null == nextPeriod ? _self.nextPeriod : nextPeriod // ignore: cast_nullable_to_non_nullable
as String,parts: null == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<FixedCostPart>,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of FixedCost
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res> get split {
  
  return $CostSplitCopyWith<$Res>(_self.split, (value) {
    return _then(_self.copyWith(split: value));
  });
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'amount_cents')  Cents amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String>? splitBetween,  FixedCostInterval interval, @JsonKey(name: 'start_month')  String startMonth,  bool active, @JsonKey(name: 'next_period')  String nextPeriod,  List<FixedCostPart> parts,  CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedCost() when $default != null:
return $default(_that.id,_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.interval,_that.startMonth,_that.active,_that.nextPeriod,_that.parts,_that.split,_that.bufferCents,_that.shares,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title, @JsonKey(name: 'amount_cents')  Cents amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String>? splitBetween,  FixedCostInterval interval, @JsonKey(name: 'start_month')  String startMonth,  bool active, @JsonKey(name: 'next_period')  String nextPeriod,  List<FixedCostPart> parts,  CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)  $default,) {final _that = this;
switch (_that) {
case _FixedCost():
return $default(_that.id,_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.interval,_that.startMonth,_that.active,_that.nextPeriod,_that.parts,_that.split,_that.bufferCents,_that.shares,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title, @JsonKey(name: 'amount_cents')  Cents amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String>? splitBetween,  FixedCostInterval interval, @JsonKey(name: 'start_month')  String startMonth,  bool active, @JsonKey(name: 'next_period')  String nextPeriod,  List<FixedCostPart> parts,  CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,) {final _that = this;
switch (_that) {
case _FixedCost() when $default != null:
return $default(_that.id,_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.interval,_that.startMonth,_that.active,_that.nextPeriod,_that.parts,_that.split,_that.bufferCents,_that.shares,_that.createdAt,_that.updatedAt,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedCost implements FixedCost {
  const _FixedCost({required this.id, required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'paid_by') required this.paidBy, @JsonKey(name: 'split_between') required final  List<String>? splitBetween, required this.interval, @JsonKey(name: 'start_month') required this.startMonth, required this.active, @JsonKey(name: 'next_period') required this.nextPeriod, required final  List<FixedCostPart> parts, required this.split, @JsonKey(name: 'buffer_cents') required this.bufferCents, required final  List<ExpenseShare> shares, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version}): _splitBetween = splitBetween,_parts = parts,_shares = shares;
  factory _FixedCost.fromJson(Map<String, dynamic> json) => _$FixedCostFromJson(json);

@override final  String id;
@override final  String title;
@override@JsonKey(name: 'amount_cents') final  Cents amountCents;
/// The member who pays the landlord / provider.
@override@JsonKey(name: 'paid_by') final  String paidBy;
/// Member ids, or null for everyone in the flat (away or not) when the period starts. With a split mode other than equal, the members the split lists.
 final  List<String>? _splitBetween;
/// Member ids, or null for everyone in the flat (away or not) when the period starts. With a split mode other than equal, the members the split lists.
@override@JsonKey(name: 'split_between') List<String>? get splitBetween {
  final value = _splitBetween;
  if (value == null) return null;
  if (_splitBetween is EqualUnmodifiableListView) return _splitBetween;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  FixedCostInterval interval;
/// The first period (`YYYY-MM`).
@override@JsonKey(name: 'start_month') final  String startMonth;
/// Paused fixed costs book nothing.
@override final  bool active;
/// The next period that will be booked (`YYYY-MM`).
@override@JsonKey(name: 'next_period') final  String nextPeriod;
/// What the amount is made of (display only; the cost is split as a whole).
 final  List<FixedCostPart> _parts;
/// What the amount is made of (display only; the cost is split as a whole).
@override List<FixedCostPart> get parts {
  if (_parts is EqualUnmodifiableListView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_parts);
}

@override final  CostSplit split;
/// Added to every share each period; the booked expense is amount_cents plus all buffers.
@override@JsonKey(name: 'buffer_cents') final  int bufferCents;
/// What each current member would pay for one period (buffer included), as it would be booked now.
 final  List<ExpenseShare> _shares;
/// What each current member would pay for one period (buffer included), as it would be booked now.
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedCost&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&const DeepCollectionEquality().equals(other._splitBetween, _splitBetween)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.startMonth, startMonth) || other.startMonth == startMonth)&&(identical(other.active, active) || other.active == active)&&(identical(other.nextPeriod, nextPeriod) || other.nextPeriod == nextPeriod)&&const DeepCollectionEquality().equals(other._parts, _parts)&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&const DeepCollectionEquality().equals(other._shares, _shares)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,amountCents,paidBy,const DeepCollectionEquality().hash(_splitBetween),interval,startMonth,active,nextPeriod,const DeepCollectionEquality().hash(_parts),split,bufferCents,const DeepCollectionEquality().hash(_shares),createdAt,updatedAt,version);

@override
String toString() {
  return 'FixedCost(id: $id, title: $title, amountCents: $amountCents, paidBy: $paidBy, splitBetween: $splitBetween, interval: $interval, startMonth: $startMonth, active: $active, nextPeriod: $nextPeriod, parts: $parts, split: $split, bufferCents: $bufferCents, shares: $shares, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class _$FixedCostCopyWith<$Res> implements $FixedCostCopyWith<$Res> {
  factory _$FixedCostCopyWith(_FixedCost value, $Res Function(_FixedCost) _then) = __$FixedCostCopyWithImpl;
@override @useResult
$Res call({
 String id, String title,@JsonKey(name: 'amount_cents') Cents amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'split_between') List<String>? splitBetween, FixedCostInterval interval,@JsonKey(name: 'start_month') String startMonth, bool active,@JsonKey(name: 'next_period') String nextPeriod, List<FixedCostPart> parts, CostSplit split,@JsonKey(name: 'buffer_cents') int bufferCents, List<ExpenseShare> shares,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});


@override $CostSplitCopyWith<$Res> get split;

}
/// @nodoc
class __$FixedCostCopyWithImpl<$Res>
    implements _$FixedCostCopyWith<$Res> {
  __$FixedCostCopyWithImpl(this._self, this._then);

  final _FixedCost _self;
  final $Res Function(_FixedCost) _then;

/// Create a copy of FixedCost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? splitBetween = freezed,Object? interval = null,Object? startMonth = null,Object? active = null,Object? nextPeriod = null,Object? parts = null,Object? split = null,Object? bufferCents = null,Object? shares = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_FixedCost(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as Cents,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,splitBetween: freezed == splitBetween ? _self._splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>?,interval: null == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval,startMonth: null == startMonth ? _self.startMonth : startMonth // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,nextPeriod: null == nextPeriod ? _self.nextPeriod : nextPeriod // ignore: cast_nullable_to_non_nullable
as String,parts: null == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as List<FixedCostPart>,split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,shares: null == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of FixedCost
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
