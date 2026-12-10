// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_restore_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupRestoreResult {

/// Members who were not in the flat yet (by name) and were added.
@JsonKey(name: 'members_added') int get membersAdded; int get todos;@JsonKey(name: 'cleaning_plans') int get cleaningPlans; int get tallies; int get expenses; int get settlements;@JsonKey(name: 'fixed_costs') int get fixedCosts;
/// Create a copy of BackupRestoreResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupRestoreResultCopyWith<BackupRestoreResult> get copyWith => _$BackupRestoreResultCopyWithImpl<BackupRestoreResult>(this as BackupRestoreResult, _$identity);

  /// Serializes this BackupRestoreResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupRestoreResult&&(identical(other.membersAdded, membersAdded) || other.membersAdded == membersAdded)&&(identical(other.todos, todos) || other.todos == todos)&&(identical(other.cleaningPlans, cleaningPlans) || other.cleaningPlans == cleaningPlans)&&(identical(other.tallies, tallies) || other.tallies == tallies)&&(identical(other.expenses, expenses) || other.expenses == expenses)&&(identical(other.settlements, settlements) || other.settlements == settlements)&&(identical(other.fixedCosts, fixedCosts) || other.fixedCosts == fixedCosts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,membersAdded,todos,cleaningPlans,tallies,expenses,settlements,fixedCosts);

@override
String toString() {
  return 'BackupRestoreResult(membersAdded: $membersAdded, todos: $todos, cleaningPlans: $cleaningPlans, tallies: $tallies, expenses: $expenses, settlements: $settlements, fixedCosts: $fixedCosts)';
}


}

/// @nodoc
abstract mixin class $BackupRestoreResultCopyWith<$Res>  {
  factory $BackupRestoreResultCopyWith(BackupRestoreResult value, $Res Function(BackupRestoreResult) _then) = _$BackupRestoreResultCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'members_added') int membersAdded, int todos,@JsonKey(name: 'cleaning_plans') int cleaningPlans, int tallies, int expenses, int settlements,@JsonKey(name: 'fixed_costs') int fixedCosts
});




}
/// @nodoc
class _$BackupRestoreResultCopyWithImpl<$Res>
    implements $BackupRestoreResultCopyWith<$Res> {
  _$BackupRestoreResultCopyWithImpl(this._self, this._then);

  final BackupRestoreResult _self;
  final $Res Function(BackupRestoreResult) _then;

/// Create a copy of BackupRestoreResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? membersAdded = null,Object? todos = null,Object? cleaningPlans = null,Object? tallies = null,Object? expenses = null,Object? settlements = null,Object? fixedCosts = null,}) {
  return _then(_self.copyWith(
membersAdded: null == membersAdded ? _self.membersAdded : membersAdded // ignore: cast_nullable_to_non_nullable
as int,todos: null == todos ? _self.todos : todos // ignore: cast_nullable_to_non_nullable
as int,cleaningPlans: null == cleaningPlans ? _self.cleaningPlans : cleaningPlans // ignore: cast_nullable_to_non_nullable
as int,tallies: null == tallies ? _self.tallies : tallies // ignore: cast_nullable_to_non_nullable
as int,expenses: null == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as int,settlements: null == settlements ? _self.settlements : settlements // ignore: cast_nullable_to_non_nullable
as int,fixedCosts: null == fixedCosts ? _self.fixedCosts : fixedCosts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupRestoreResult].
extension BackupRestoreResultPatterns on BackupRestoreResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupRestoreResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupRestoreResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupRestoreResult value)  $default,){
final _that = this;
switch (_that) {
case _BackupRestoreResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupRestoreResult value)?  $default,){
final _that = this;
switch (_that) {
case _BackupRestoreResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'members_added')  int membersAdded,  int todos, @JsonKey(name: 'cleaning_plans')  int cleaningPlans,  int tallies,  int expenses,  int settlements, @JsonKey(name: 'fixed_costs')  int fixedCosts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupRestoreResult() when $default != null:
return $default(_that.membersAdded,_that.todos,_that.cleaningPlans,_that.tallies,_that.expenses,_that.settlements,_that.fixedCosts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'members_added')  int membersAdded,  int todos, @JsonKey(name: 'cleaning_plans')  int cleaningPlans,  int tallies,  int expenses,  int settlements, @JsonKey(name: 'fixed_costs')  int fixedCosts)  $default,) {final _that = this;
switch (_that) {
case _BackupRestoreResult():
return $default(_that.membersAdded,_that.todos,_that.cleaningPlans,_that.tallies,_that.expenses,_that.settlements,_that.fixedCosts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'members_added')  int membersAdded,  int todos, @JsonKey(name: 'cleaning_plans')  int cleaningPlans,  int tallies,  int expenses,  int settlements, @JsonKey(name: 'fixed_costs')  int fixedCosts)?  $default,) {final _that = this;
switch (_that) {
case _BackupRestoreResult() when $default != null:
return $default(_that.membersAdded,_that.todos,_that.cleaningPlans,_that.tallies,_that.expenses,_that.settlements,_that.fixedCosts);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupRestoreResult implements BackupRestoreResult {
  const _BackupRestoreResult({@JsonKey(name: 'members_added') required this.membersAdded, required this.todos, @JsonKey(name: 'cleaning_plans') required this.cleaningPlans, required this.tallies, required this.expenses, required this.settlements, @JsonKey(name: 'fixed_costs') required this.fixedCosts});
  factory _BackupRestoreResult.fromJson(Map<String, dynamic> json) => _$BackupRestoreResultFromJson(json);

/// Members who were not in the flat yet (by name) and were added.
@override@JsonKey(name: 'members_added') final  int membersAdded;
@override final  int todos;
@override@JsonKey(name: 'cleaning_plans') final  int cleaningPlans;
@override final  int tallies;
@override final  int expenses;
@override final  int settlements;
@override@JsonKey(name: 'fixed_costs') final  int fixedCosts;

/// Create a copy of BackupRestoreResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupRestoreResultCopyWith<_BackupRestoreResult> get copyWith => __$BackupRestoreResultCopyWithImpl<_BackupRestoreResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupRestoreResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupRestoreResult&&(identical(other.membersAdded, membersAdded) || other.membersAdded == membersAdded)&&(identical(other.todos, todos) || other.todos == todos)&&(identical(other.cleaningPlans, cleaningPlans) || other.cleaningPlans == cleaningPlans)&&(identical(other.tallies, tallies) || other.tallies == tallies)&&(identical(other.expenses, expenses) || other.expenses == expenses)&&(identical(other.settlements, settlements) || other.settlements == settlements)&&(identical(other.fixedCosts, fixedCosts) || other.fixedCosts == fixedCosts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,membersAdded,todos,cleaningPlans,tallies,expenses,settlements,fixedCosts);

@override
String toString() {
  return 'BackupRestoreResult(membersAdded: $membersAdded, todos: $todos, cleaningPlans: $cleaningPlans, tallies: $tallies, expenses: $expenses, settlements: $settlements, fixedCosts: $fixedCosts)';
}


}

/// @nodoc
abstract mixin class _$BackupRestoreResultCopyWith<$Res> implements $BackupRestoreResultCopyWith<$Res> {
  factory _$BackupRestoreResultCopyWith(_BackupRestoreResult value, $Res Function(_BackupRestoreResult) _then) = __$BackupRestoreResultCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'members_added') int membersAdded, int todos,@JsonKey(name: 'cleaning_plans') int cleaningPlans, int tallies, int expenses, int settlements,@JsonKey(name: 'fixed_costs') int fixedCosts
});




}
/// @nodoc
class __$BackupRestoreResultCopyWithImpl<$Res>
    implements _$BackupRestoreResultCopyWith<$Res> {
  __$BackupRestoreResultCopyWithImpl(this._self, this._then);

  final _BackupRestoreResult _self;
  final $Res Function(_BackupRestoreResult) _then;

/// Create a copy of BackupRestoreResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? membersAdded = null,Object? todos = null,Object? cleaningPlans = null,Object? tallies = null,Object? expenses = null,Object? settlements = null,Object? fixedCosts = null,}) {
  return _then(_BackupRestoreResult(
membersAdded: null == membersAdded ? _self.membersAdded : membersAdded // ignore: cast_nullable_to_non_nullable
as int,todos: null == todos ? _self.todos : todos // ignore: cast_nullable_to_non_nullable
as int,cleaningPlans: null == cleaningPlans ? _self.cleaningPlans : cleaningPlans // ignore: cast_nullable_to_non_nullable
as int,tallies: null == tallies ? _self.tallies : tallies // ignore: cast_nullable_to_non_nullable
as int,expenses: null == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as int,settlements: null == settlements ? _self.settlements : settlements // ignore: cast_nullable_to_non_nullable
as int,fixedCosts: null == fixedCosts ? _self.fixedCosts : fixedCosts // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
