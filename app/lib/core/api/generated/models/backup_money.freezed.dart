// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_money.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupMoney {

 List<BackupExpense>? get expenses; List<BackupSettlement>? get settlements;@JsonKey(name: 'fixed_costs') List<BackupFixedCost>? get fixedCosts;@JsonKey(name: 'fixed_split') BackupFixedSplit? get fixedSplit;
/// Create a copy of BackupMoney
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupMoneyCopyWith<BackupMoney> get copyWith => _$BackupMoneyCopyWithImpl<BackupMoney>(this as BackupMoney, _$identity);

  /// Serializes this BackupMoney to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupMoney&&const DeepCollectionEquality().equals(other.expenses, expenses)&&const DeepCollectionEquality().equals(other.settlements, settlements)&&const DeepCollectionEquality().equals(other.fixedCosts, fixedCosts)&&(identical(other.fixedSplit, fixedSplit) || other.fixedSplit == fixedSplit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(expenses),const DeepCollectionEquality().hash(settlements),const DeepCollectionEquality().hash(fixedCosts),fixedSplit);

@override
String toString() {
  return 'BackupMoney(expenses: $expenses, settlements: $settlements, fixedCosts: $fixedCosts, fixedSplit: $fixedSplit)';
}


}

/// @nodoc
abstract mixin class $BackupMoneyCopyWith<$Res>  {
  factory $BackupMoneyCopyWith(BackupMoney value, $Res Function(BackupMoney) _then) = _$BackupMoneyCopyWithImpl;
@useResult
$Res call({
 List<BackupExpense>? expenses, List<BackupSettlement>? settlements,@JsonKey(name: 'fixed_costs') List<BackupFixedCost>? fixedCosts,@JsonKey(name: 'fixed_split') BackupFixedSplit? fixedSplit
});


$BackupFixedSplitCopyWith<$Res>? get fixedSplit;

}
/// @nodoc
class _$BackupMoneyCopyWithImpl<$Res>
    implements $BackupMoneyCopyWith<$Res> {
  _$BackupMoneyCopyWithImpl(this._self, this._then);

  final BackupMoney _self;
  final $Res Function(BackupMoney) _then;

/// Create a copy of BackupMoney
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expenses = freezed,Object? settlements = freezed,Object? fixedCosts = freezed,Object? fixedSplit = freezed,}) {
  return _then(_self.copyWith(
expenses: freezed == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as List<BackupExpense>?,settlements: freezed == settlements ? _self.settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<BackupSettlement>?,fixedCosts: freezed == fixedCosts ? _self.fixedCosts : fixedCosts // ignore: cast_nullable_to_non_nullable
as List<BackupFixedCost>?,fixedSplit: freezed == fixedSplit ? _self.fixedSplit : fixedSplit // ignore: cast_nullable_to_non_nullable
as BackupFixedSplit?,
  ));
}
/// Create a copy of BackupMoney
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupFixedSplitCopyWith<$Res>? get fixedSplit {
    if (_self.fixedSplit == null) {
    return null;
  }

  return $BackupFixedSplitCopyWith<$Res>(_self.fixedSplit!, (value) {
    return _then(_self.copyWith(fixedSplit: value));
  });
}
}


/// Adds pattern-matching-related methods to [BackupMoney].
extension BackupMoneyPatterns on BackupMoney {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupMoney value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupMoney() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupMoney value)  $default,){
final _that = this;
switch (_that) {
case _BackupMoney():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupMoney value)?  $default,){
final _that = this;
switch (_that) {
case _BackupMoney() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BackupExpense>? expenses,  List<BackupSettlement>? settlements, @JsonKey(name: 'fixed_costs')  List<BackupFixedCost>? fixedCosts, @JsonKey(name: 'fixed_split')  BackupFixedSplit? fixedSplit)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupMoney() when $default != null:
return $default(_that.expenses,_that.settlements,_that.fixedCosts,_that.fixedSplit);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BackupExpense>? expenses,  List<BackupSettlement>? settlements, @JsonKey(name: 'fixed_costs')  List<BackupFixedCost>? fixedCosts, @JsonKey(name: 'fixed_split')  BackupFixedSplit? fixedSplit)  $default,) {final _that = this;
switch (_that) {
case _BackupMoney():
return $default(_that.expenses,_that.settlements,_that.fixedCosts,_that.fixedSplit);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BackupExpense>? expenses,  List<BackupSettlement>? settlements, @JsonKey(name: 'fixed_costs')  List<BackupFixedCost>? fixedCosts, @JsonKey(name: 'fixed_split')  BackupFixedSplit? fixedSplit)?  $default,) {final _that = this;
switch (_that) {
case _BackupMoney() when $default != null:
return $default(_that.expenses,_that.settlements,_that.fixedCosts,_that.fixedSplit);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupMoney implements BackupMoney {
  const _BackupMoney({final  List<BackupExpense>? expenses, final  List<BackupSettlement>? settlements, @JsonKey(name: 'fixed_costs') final  List<BackupFixedCost>? fixedCosts, @JsonKey(name: 'fixed_split') this.fixedSplit}): _expenses = expenses,_settlements = settlements,_fixedCosts = fixedCosts;
  factory _BackupMoney.fromJson(Map<String, dynamic> json) => _$BackupMoneyFromJson(json);

 final  List<BackupExpense>? _expenses;
@override List<BackupExpense>? get expenses {
  final value = _expenses;
  if (value == null) return null;
  if (_expenses is EqualUnmodifiableListView) return _expenses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<BackupSettlement>? _settlements;
@override List<BackupSettlement>? get settlements {
  final value = _settlements;
  if (value == null) return null;
  if (_settlements is EqualUnmodifiableListView) return _settlements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<BackupFixedCost>? _fixedCosts;
@override@JsonKey(name: 'fixed_costs') List<BackupFixedCost>? get fixedCosts {
  final value = _fixedCosts;
  if (value == null) return null;
  if (_fixedCosts is EqualUnmodifiableListView) return _fixedCosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override@JsonKey(name: 'fixed_split') final  BackupFixedSplit? fixedSplit;

/// Create a copy of BackupMoney
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupMoneyCopyWith<_BackupMoney> get copyWith => __$BackupMoneyCopyWithImpl<_BackupMoney>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupMoneyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupMoney&&const DeepCollectionEquality().equals(other._expenses, _expenses)&&const DeepCollectionEquality().equals(other._settlements, _settlements)&&const DeepCollectionEquality().equals(other._fixedCosts, _fixedCosts)&&(identical(other.fixedSplit, fixedSplit) || other.fixedSplit == fixedSplit));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_expenses),const DeepCollectionEquality().hash(_settlements),const DeepCollectionEquality().hash(_fixedCosts),fixedSplit);

@override
String toString() {
  return 'BackupMoney(expenses: $expenses, settlements: $settlements, fixedCosts: $fixedCosts, fixedSplit: $fixedSplit)';
}


}

/// @nodoc
abstract mixin class _$BackupMoneyCopyWith<$Res> implements $BackupMoneyCopyWith<$Res> {
  factory _$BackupMoneyCopyWith(_BackupMoney value, $Res Function(_BackupMoney) _then) = __$BackupMoneyCopyWithImpl;
@override @useResult
$Res call({
 List<BackupExpense>? expenses, List<BackupSettlement>? settlements,@JsonKey(name: 'fixed_costs') List<BackupFixedCost>? fixedCosts,@JsonKey(name: 'fixed_split') BackupFixedSplit? fixedSplit
});


@override $BackupFixedSplitCopyWith<$Res>? get fixedSplit;

}
/// @nodoc
class __$BackupMoneyCopyWithImpl<$Res>
    implements _$BackupMoneyCopyWith<$Res> {
  __$BackupMoneyCopyWithImpl(this._self, this._then);

  final _BackupMoney _self;
  final $Res Function(_BackupMoney) _then;

/// Create a copy of BackupMoney
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expenses = freezed,Object? settlements = freezed,Object? fixedCosts = freezed,Object? fixedSplit = freezed,}) {
  return _then(_BackupMoney(
expenses: freezed == expenses ? _self._expenses : expenses // ignore: cast_nullable_to_non_nullable
as List<BackupExpense>?,settlements: freezed == settlements ? _self._settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<BackupSettlement>?,fixedCosts: freezed == fixedCosts ? _self._fixedCosts : fixedCosts // ignore: cast_nullable_to_non_nullable
as List<BackupFixedCost>?,fixedSplit: freezed == fixedSplit ? _self.fixedSplit : fixedSplit // ignore: cast_nullable_to_non_nullable
as BackupFixedSplit?,
  ));
}

/// Create a copy of BackupMoney
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupFixedSplitCopyWith<$Res>? get fixedSplit {
    if (_self.fixedSplit == null) {
    return null;
  }

  return $BackupFixedSplitCopyWith<$Res>(_self.fixedSplit!, (value) {
    return _then(_self.copyWith(fixedSplit: value));
  });
}
}

// dart format on
