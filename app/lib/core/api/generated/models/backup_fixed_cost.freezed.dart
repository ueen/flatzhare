// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_fixed_cost.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupFixedCost {

 String get title;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'split_equally') bool get splitEqually; bool get active; FixedCostInterval? get interval;/// Null for nobody in particular (a flat account).
@JsonKey(name: 'paid_by') String? get paidBy;@JsonKey(name: 'start_month') String? get startMonth;
/// Create a copy of BackupFixedCost
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupFixedCostCopyWith<BackupFixedCost> get copyWith => _$BackupFixedCostCopyWithImpl<BackupFixedCost>(this as BackupFixedCost, _$identity);

  /// Serializes this BackupFixedCost to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupFixedCost&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.splitEqually, splitEqually) || other.splitEqually == splitEqually)&&(identical(other.active, active) || other.active == active)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.startMonth, startMonth) || other.startMonth == startMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,splitEqually,active,interval,paidBy,startMonth);

@override
String toString() {
  return 'BackupFixedCost(title: $title, amountCents: $amountCents, splitEqually: $splitEqually, active: $active, interval: $interval, paidBy: $paidBy, startMonth: $startMonth)';
}


}

/// @nodoc
abstract mixin class $BackupFixedCostCopyWith<$Res>  {
  factory $BackupFixedCostCopyWith(BackupFixedCost value, $Res Function(BackupFixedCost) _then) = _$BackupFixedCostCopyWithImpl;
@useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'split_equally') bool splitEqually, bool active, FixedCostInterval? interval,@JsonKey(name: 'paid_by') String? paidBy,@JsonKey(name: 'start_month') String? startMonth
});




}
/// @nodoc
class _$BackupFixedCostCopyWithImpl<$Res>
    implements $BackupFixedCostCopyWith<$Res> {
  _$BackupFixedCostCopyWithImpl(this._self, this._then);

  final BackupFixedCost _self;
  final $Res Function(BackupFixedCost) _then;

/// Create a copy of BackupFixedCost
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amountCents = null,Object? splitEqually = null,Object? active = null,Object? interval = freezed,Object? paidBy = freezed,Object? startMonth = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,splitEqually: null == splitEqually ? _self.splitEqually : splitEqually // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval?,paidBy: freezed == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String?,startMonth: freezed == startMonth ? _self.startMonth : startMonth // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupFixedCost].
extension BackupFixedCostPatterns on BackupFixedCost {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupFixedCost value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupFixedCost() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupFixedCost value)  $default,){
final _that = this;
switch (_that) {
case _BackupFixedCost():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupFixedCost value)?  $default,){
final _that = this;
switch (_that) {
case _BackupFixedCost() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active,  FixedCostInterval? interval, @JsonKey(name: 'paid_by')  String? paidBy, @JsonKey(name: 'start_month')  String? startMonth)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupFixedCost() when $default != null:
return $default(_that.title,_that.amountCents,_that.splitEqually,_that.active,_that.interval,_that.paidBy,_that.startMonth);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active,  FixedCostInterval? interval, @JsonKey(name: 'paid_by')  String? paidBy, @JsonKey(name: 'start_month')  String? startMonth)  $default,) {final _that = this;
switch (_that) {
case _BackupFixedCost():
return $default(_that.title,_that.amountCents,_that.splitEqually,_that.active,_that.interval,_that.paidBy,_that.startMonth);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active,  FixedCostInterval? interval, @JsonKey(name: 'paid_by')  String? paidBy, @JsonKey(name: 'start_month')  String? startMonth)?  $default,) {final _that = this;
switch (_that) {
case _BackupFixedCost() when $default != null:
return $default(_that.title,_that.amountCents,_that.splitEqually,_that.active,_that.interval,_that.paidBy,_that.startMonth);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupFixedCost implements BackupFixedCost {
  const _BackupFixedCost({required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'split_equally') this.splitEqually = false, this.active = true, this.interval, @JsonKey(name: 'paid_by') this.paidBy, @JsonKey(name: 'start_month') this.startMonth});
  factory _BackupFixedCost.fromJson(Map<String, dynamic> json) => _$BackupFixedCostFromJson(json);

@override final  String title;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'split_equally') final  bool splitEqually;
@override@JsonKey() final  bool active;
@override final  FixedCostInterval? interval;
/// Null for nobody in particular (a flat account).
@override@JsonKey(name: 'paid_by') final  String? paidBy;
@override@JsonKey(name: 'start_month') final  String? startMonth;

/// Create a copy of BackupFixedCost
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupFixedCostCopyWith<_BackupFixedCost> get copyWith => __$BackupFixedCostCopyWithImpl<_BackupFixedCost>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupFixedCostToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupFixedCost&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.splitEqually, splitEqually) || other.splitEqually == splitEqually)&&(identical(other.active, active) || other.active == active)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.startMonth, startMonth) || other.startMonth == startMonth));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,splitEqually,active,interval,paidBy,startMonth);

@override
String toString() {
  return 'BackupFixedCost(title: $title, amountCents: $amountCents, splitEqually: $splitEqually, active: $active, interval: $interval, paidBy: $paidBy, startMonth: $startMonth)';
}


}

/// @nodoc
abstract mixin class _$BackupFixedCostCopyWith<$Res> implements $BackupFixedCostCopyWith<$Res> {
  factory _$BackupFixedCostCopyWith(_BackupFixedCost value, $Res Function(_BackupFixedCost) _then) = __$BackupFixedCostCopyWithImpl;
@override @useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'split_equally') bool splitEqually, bool active, FixedCostInterval? interval,@JsonKey(name: 'paid_by') String? paidBy,@JsonKey(name: 'start_month') String? startMonth
});




}
/// @nodoc
class __$BackupFixedCostCopyWithImpl<$Res>
    implements _$BackupFixedCostCopyWith<$Res> {
  __$BackupFixedCostCopyWithImpl(this._self, this._then);

  final _BackupFixedCost _self;
  final $Res Function(_BackupFixedCost) _then;

/// Create a copy of BackupFixedCost
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amountCents = null,Object? splitEqually = null,Object? active = null,Object? interval = freezed,Object? paidBy = freezed,Object? startMonth = freezed,}) {
  return _then(_BackupFixedCost(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,splitEqually: null == splitEqually ? _self.splitEqually : splitEqually // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval?,paidBy: freezed == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String?,startMonth: freezed == startMonth ? _self.startMonth : startMonth // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
