// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_expense.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupExpense {

 String get title;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'paid_by') String get paidBy;@JsonKey(name: 'spent_on') Date get spentOn;/// Must add up to amount_cents.
 List<ExpenseShare> get shares;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of BackupExpense
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupExpenseCopyWith<BackupExpense> get copyWith => _$BackupExpenseCopyWithImpl<BackupExpense>(this as BackupExpense, _$identity);

  /// Serializes this BackupExpense to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupExpense&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn)&&const DeepCollectionEquality().equals(other.shares, shares)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,spentOn,const DeepCollectionEquality().hash(shares),createdAt);

@override
String toString() {
  return 'BackupExpense(title: $title, amountCents: $amountCents, paidBy: $paidBy, spentOn: $spentOn, shares: $shares, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $BackupExpenseCopyWith<$Res>  {
  factory $BackupExpenseCopyWith(BackupExpense value, $Res Function(BackupExpense) _then) = _$BackupExpenseCopyWithImpl;
@useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'spent_on') Date spentOn, List<ExpenseShare> shares,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$BackupExpenseCopyWithImpl<$Res>
    implements $BackupExpenseCopyWith<$Res> {
  _$BackupExpenseCopyWithImpl(this._self, this._then);

  final BackupExpense _self;
  final $Res Function(BackupExpense) _then;

/// Create a copy of BackupExpense
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? spentOn = null,Object? shares = null,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as Date,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupExpense].
extension BackupExpensePatterns on BackupExpense {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupExpense value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupExpense() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupExpense value)  $default,){
final _that = this;
switch (_that) {
case _BackupExpense():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupExpense value)?  $default,){
final _that = this;
switch (_that) {
case _BackupExpense() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'spent_on')  Date spentOn,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupExpense() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.spentOn,_that.shares,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'spent_on')  Date spentOn,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _BackupExpense():
return $default(_that.title,_that.amountCents,_that.paidBy,_that.spentOn,_that.shares,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'spent_on')  Date spentOn,  List<ExpenseShare> shares, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _BackupExpense() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.spentOn,_that.shares,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupExpense implements BackupExpense {
  const _BackupExpense({required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'paid_by') required this.paidBy, @JsonKey(name: 'spent_on') required this.spentOn, required final  List<ExpenseShare> shares, @JsonKey(name: 'created_at') this.createdAt}): _shares = shares;
  factory _BackupExpense.fromJson(Map<String, dynamic> json) => _$BackupExpenseFromJson(json);

@override final  String title;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'paid_by') final  String paidBy;
@override@JsonKey(name: 'spent_on') final  Date spentOn;
/// Must add up to amount_cents.
 final  List<ExpenseShare> _shares;
/// Must add up to amount_cents.
@override List<ExpenseShare> get shares {
  if (_shares is EqualUnmodifiableListView) return _shares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shares);
}

@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of BackupExpense
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupExpenseCopyWith<_BackupExpense> get copyWith => __$BackupExpenseCopyWithImpl<_BackupExpense>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupExpenseToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupExpense&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn)&&const DeepCollectionEquality().equals(other._shares, _shares)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,spentOn,const DeepCollectionEquality().hash(_shares),createdAt);

@override
String toString() {
  return 'BackupExpense(title: $title, amountCents: $amountCents, paidBy: $paidBy, spentOn: $spentOn, shares: $shares, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$BackupExpenseCopyWith<$Res> implements $BackupExpenseCopyWith<$Res> {
  factory _$BackupExpenseCopyWith(_BackupExpense value, $Res Function(_BackupExpense) _then) = __$BackupExpenseCopyWithImpl;
@override @useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'spent_on') Date spentOn, List<ExpenseShare> shares,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$BackupExpenseCopyWithImpl<$Res>
    implements _$BackupExpenseCopyWith<$Res> {
  __$BackupExpenseCopyWithImpl(this._self, this._then);

  final _BackupExpense _self;
  final $Res Function(_BackupExpense) _then;

/// Create a copy of BackupExpense
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? spentOn = null,Object? shares = null,Object? createdAt = freezed,}) {
  return _then(_BackupExpense(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as Date,shares: null == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
