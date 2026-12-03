// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'money_overview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MoneyOverview {

 List<Person> get people;/// Everyone in the flat, plus those who left with an open balance.
 List<Balance> get balances; List<Transfer> get transfers;/// Newest first (spent_on, then created_at).
 List<Expense> get expenses;/// Oldest first. Not part of balances.
@JsonKey(name: 'fixed_costs') List<FixedCost> get fixedCosts;@JsonKey(name: 'fixed_split') FixedSplit get fixedSplit;/// Per current member, in member order.
@JsonKey(name: 'fixed_totals') List<FixedTotal> get fixedTotals;/// Newest first.
 List<Settlement> get settlements;/// The latest 100 money changes, newest first.
 List<MoneyEvent> get activity;
/// Create a copy of MoneyOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoneyOverviewCopyWith<MoneyOverview> get copyWith => _$MoneyOverviewCopyWithImpl<MoneyOverview>(this as MoneyOverview, _$identity);

  /// Serializes this MoneyOverview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoneyOverview&&const DeepCollectionEquality().equals(other.people, people)&&const DeepCollectionEquality().equals(other.balances, balances)&&const DeepCollectionEquality().equals(other.transfers, transfers)&&const DeepCollectionEquality().equals(other.expenses, expenses)&&const DeepCollectionEquality().equals(other.fixedCosts, fixedCosts)&&(identical(other.fixedSplit, fixedSplit) || other.fixedSplit == fixedSplit)&&const DeepCollectionEquality().equals(other.fixedTotals, fixedTotals)&&const DeepCollectionEquality().equals(other.settlements, settlements)&&const DeepCollectionEquality().equals(other.activity, activity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(people),const DeepCollectionEquality().hash(balances),const DeepCollectionEquality().hash(transfers),const DeepCollectionEquality().hash(expenses),const DeepCollectionEquality().hash(fixedCosts),fixedSplit,const DeepCollectionEquality().hash(fixedTotals),const DeepCollectionEquality().hash(settlements),const DeepCollectionEquality().hash(activity));

@override
String toString() {
  return 'MoneyOverview(people: $people, balances: $balances, transfers: $transfers, expenses: $expenses, fixedCosts: $fixedCosts, fixedSplit: $fixedSplit, fixedTotals: $fixedTotals, settlements: $settlements, activity: $activity)';
}


}

/// @nodoc
abstract mixin class $MoneyOverviewCopyWith<$Res>  {
  factory $MoneyOverviewCopyWith(MoneyOverview value, $Res Function(MoneyOverview) _then) = _$MoneyOverviewCopyWithImpl;
@useResult
$Res call({
 List<Person> people, List<Balance> balances, List<Transfer> transfers, List<Expense> expenses,@JsonKey(name: 'fixed_costs') List<FixedCost> fixedCosts,@JsonKey(name: 'fixed_split') FixedSplit fixedSplit,@JsonKey(name: 'fixed_totals') List<FixedTotal> fixedTotals, List<Settlement> settlements, List<MoneyEvent> activity
});


$FixedSplitCopyWith<$Res> get fixedSplit;

}
/// @nodoc
class _$MoneyOverviewCopyWithImpl<$Res>
    implements $MoneyOverviewCopyWith<$Res> {
  _$MoneyOverviewCopyWithImpl(this._self, this._then);

  final MoneyOverview _self;
  final $Res Function(MoneyOverview) _then;

/// Create a copy of MoneyOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? people = null,Object? balances = null,Object? transfers = null,Object? expenses = null,Object? fixedCosts = null,Object? fixedSplit = null,Object? fixedTotals = null,Object? settlements = null,Object? activity = null,}) {
  return _then(_self.copyWith(
people: null == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as List<Person>,balances: null == balances ? _self.balances : balances // ignore: cast_nullable_to_non_nullable
as List<Balance>,transfers: null == transfers ? _self.transfers : transfers // ignore: cast_nullable_to_non_nullable
as List<Transfer>,expenses: null == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as List<Expense>,fixedCosts: null == fixedCosts ? _self.fixedCosts : fixedCosts // ignore: cast_nullable_to_non_nullable
as List<FixedCost>,fixedSplit: null == fixedSplit ? _self.fixedSplit : fixedSplit // ignore: cast_nullable_to_non_nullable
as FixedSplit,fixedTotals: null == fixedTotals ? _self.fixedTotals : fixedTotals // ignore: cast_nullable_to_non_nullable
as List<FixedTotal>,settlements: null == settlements ? _self.settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<Settlement>,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as List<MoneyEvent>,
  ));
}
/// Create a copy of MoneyOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FixedSplitCopyWith<$Res> get fixedSplit {
  
  return $FixedSplitCopyWith<$Res>(_self.fixedSplit, (value) {
    return _then(_self.copyWith(fixedSplit: value));
  });
}
}


/// Adds pattern-matching-related methods to [MoneyOverview].
extension MoneyOverviewPatterns on MoneyOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoneyOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoneyOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoneyOverview value)  $default,){
final _that = this;
switch (_that) {
case _MoneyOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoneyOverview value)?  $default,){
final _that = this;
switch (_that) {
case _MoneyOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Person> people,  List<Balance> balances,  List<Transfer> transfers,  List<Expense> expenses, @JsonKey(name: 'fixed_costs')  List<FixedCost> fixedCosts, @JsonKey(name: 'fixed_split')  FixedSplit fixedSplit, @JsonKey(name: 'fixed_totals')  List<FixedTotal> fixedTotals,  List<Settlement> settlements,  List<MoneyEvent> activity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoneyOverview() when $default != null:
return $default(_that.people,_that.balances,_that.transfers,_that.expenses,_that.fixedCosts,_that.fixedSplit,_that.fixedTotals,_that.settlements,_that.activity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Person> people,  List<Balance> balances,  List<Transfer> transfers,  List<Expense> expenses, @JsonKey(name: 'fixed_costs')  List<FixedCost> fixedCosts, @JsonKey(name: 'fixed_split')  FixedSplit fixedSplit, @JsonKey(name: 'fixed_totals')  List<FixedTotal> fixedTotals,  List<Settlement> settlements,  List<MoneyEvent> activity)  $default,) {final _that = this;
switch (_that) {
case _MoneyOverview():
return $default(_that.people,_that.balances,_that.transfers,_that.expenses,_that.fixedCosts,_that.fixedSplit,_that.fixedTotals,_that.settlements,_that.activity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Person> people,  List<Balance> balances,  List<Transfer> transfers,  List<Expense> expenses, @JsonKey(name: 'fixed_costs')  List<FixedCost> fixedCosts, @JsonKey(name: 'fixed_split')  FixedSplit fixedSplit, @JsonKey(name: 'fixed_totals')  List<FixedTotal> fixedTotals,  List<Settlement> settlements,  List<MoneyEvent> activity)?  $default,) {final _that = this;
switch (_that) {
case _MoneyOverview() when $default != null:
return $default(_that.people,_that.balances,_that.transfers,_that.expenses,_that.fixedCosts,_that.fixedSplit,_that.fixedTotals,_that.settlements,_that.activity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoneyOverview implements MoneyOverview {
  const _MoneyOverview({required final  List<Person> people, required final  List<Balance> balances, required final  List<Transfer> transfers, required final  List<Expense> expenses, @JsonKey(name: 'fixed_costs') required final  List<FixedCost> fixedCosts, @JsonKey(name: 'fixed_split') required this.fixedSplit, @JsonKey(name: 'fixed_totals') required final  List<FixedTotal> fixedTotals, required final  List<Settlement> settlements, required final  List<MoneyEvent> activity}): _people = people,_balances = balances,_transfers = transfers,_expenses = expenses,_fixedCosts = fixedCosts,_fixedTotals = fixedTotals,_settlements = settlements,_activity = activity;
  factory _MoneyOverview.fromJson(Map<String, dynamic> json) => _$MoneyOverviewFromJson(json);

 final  List<Person> _people;
@override List<Person> get people {
  if (_people is EqualUnmodifiableListView) return _people;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_people);
}

/// Everyone in the flat, plus those who left with an open balance.
 final  List<Balance> _balances;
/// Everyone in the flat, plus those who left with an open balance.
@override List<Balance> get balances {
  if (_balances is EqualUnmodifiableListView) return _balances;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_balances);
}

 final  List<Transfer> _transfers;
@override List<Transfer> get transfers {
  if (_transfers is EqualUnmodifiableListView) return _transfers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_transfers);
}

/// Newest first (spent_on, then created_at).
 final  List<Expense> _expenses;
/// Newest first (spent_on, then created_at).
@override List<Expense> get expenses {
  if (_expenses is EqualUnmodifiableListView) return _expenses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_expenses);
}

/// Oldest first. Not part of balances.
 final  List<FixedCost> _fixedCosts;
/// Oldest first. Not part of balances.
@override@JsonKey(name: 'fixed_costs') List<FixedCost> get fixedCosts {
  if (_fixedCosts is EqualUnmodifiableListView) return _fixedCosts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fixedCosts);
}

@override@JsonKey(name: 'fixed_split') final  FixedSplit fixedSplit;
/// Per current member, in member order.
 final  List<FixedTotal> _fixedTotals;
/// Per current member, in member order.
@override@JsonKey(name: 'fixed_totals') List<FixedTotal> get fixedTotals {
  if (_fixedTotals is EqualUnmodifiableListView) return _fixedTotals;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fixedTotals);
}

/// Newest first.
 final  List<Settlement> _settlements;
/// Newest first.
@override List<Settlement> get settlements {
  if (_settlements is EqualUnmodifiableListView) return _settlements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_settlements);
}

/// The latest 100 money changes, newest first.
 final  List<MoneyEvent> _activity;
/// The latest 100 money changes, newest first.
@override List<MoneyEvent> get activity {
  if (_activity is EqualUnmodifiableListView) return _activity;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_activity);
}


/// Create a copy of MoneyOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoneyOverviewCopyWith<_MoneyOverview> get copyWith => __$MoneyOverviewCopyWithImpl<_MoneyOverview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoneyOverviewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoneyOverview&&const DeepCollectionEquality().equals(other._people, _people)&&const DeepCollectionEquality().equals(other._balances, _balances)&&const DeepCollectionEquality().equals(other._transfers, _transfers)&&const DeepCollectionEquality().equals(other._expenses, _expenses)&&const DeepCollectionEquality().equals(other._fixedCosts, _fixedCosts)&&(identical(other.fixedSplit, fixedSplit) || other.fixedSplit == fixedSplit)&&const DeepCollectionEquality().equals(other._fixedTotals, _fixedTotals)&&const DeepCollectionEquality().equals(other._settlements, _settlements)&&const DeepCollectionEquality().equals(other._activity, _activity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_people),const DeepCollectionEquality().hash(_balances),const DeepCollectionEquality().hash(_transfers),const DeepCollectionEquality().hash(_expenses),const DeepCollectionEquality().hash(_fixedCosts),fixedSplit,const DeepCollectionEquality().hash(_fixedTotals),const DeepCollectionEquality().hash(_settlements),const DeepCollectionEquality().hash(_activity));

@override
String toString() {
  return 'MoneyOverview(people: $people, balances: $balances, transfers: $transfers, expenses: $expenses, fixedCosts: $fixedCosts, fixedSplit: $fixedSplit, fixedTotals: $fixedTotals, settlements: $settlements, activity: $activity)';
}


}

/// @nodoc
abstract mixin class _$MoneyOverviewCopyWith<$Res> implements $MoneyOverviewCopyWith<$Res> {
  factory _$MoneyOverviewCopyWith(_MoneyOverview value, $Res Function(_MoneyOverview) _then) = __$MoneyOverviewCopyWithImpl;
@override @useResult
$Res call({
 List<Person> people, List<Balance> balances, List<Transfer> transfers, List<Expense> expenses,@JsonKey(name: 'fixed_costs') List<FixedCost> fixedCosts,@JsonKey(name: 'fixed_split') FixedSplit fixedSplit,@JsonKey(name: 'fixed_totals') List<FixedTotal> fixedTotals, List<Settlement> settlements, List<MoneyEvent> activity
});


@override $FixedSplitCopyWith<$Res> get fixedSplit;

}
/// @nodoc
class __$MoneyOverviewCopyWithImpl<$Res>
    implements _$MoneyOverviewCopyWith<$Res> {
  __$MoneyOverviewCopyWithImpl(this._self, this._then);

  final _MoneyOverview _self;
  final $Res Function(_MoneyOverview) _then;

/// Create a copy of MoneyOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? people = null,Object? balances = null,Object? transfers = null,Object? expenses = null,Object? fixedCosts = null,Object? fixedSplit = null,Object? fixedTotals = null,Object? settlements = null,Object? activity = null,}) {
  return _then(_MoneyOverview(
people: null == people ? _self._people : people // ignore: cast_nullable_to_non_nullable
as List<Person>,balances: null == balances ? _self._balances : balances // ignore: cast_nullable_to_non_nullable
as List<Balance>,transfers: null == transfers ? _self._transfers : transfers // ignore: cast_nullable_to_non_nullable
as List<Transfer>,expenses: null == expenses ? _self._expenses : expenses // ignore: cast_nullable_to_non_nullable
as List<Expense>,fixedCosts: null == fixedCosts ? _self._fixedCosts : fixedCosts // ignore: cast_nullable_to_non_nullable
as List<FixedCost>,fixedSplit: null == fixedSplit ? _self.fixedSplit : fixedSplit // ignore: cast_nullable_to_non_nullable
as FixedSplit,fixedTotals: null == fixedTotals ? _self._fixedTotals : fixedTotals // ignore: cast_nullable_to_non_nullable
as List<FixedTotal>,settlements: null == settlements ? _self._settlements : settlements // ignore: cast_nullable_to_non_nullable
as List<Settlement>,activity: null == activity ? _self._activity : activity // ignore: cast_nullable_to_non_nullable
as List<MoneyEvent>,
  ));
}

/// Create a copy of MoneyOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FixedSplitCopyWith<$Res> get fixedSplit {
  
  return $FixedSplitCopyWith<$Res>(_self.fixedSplit, (value) {
    return _then(_self.copyWith(fixedSplit: value));
  });
}
}

// dart format on
