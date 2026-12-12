// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_expense_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateExpenseRequest {

 String get title;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'paid_by') String get paidBy;/// Member ids. Default: everyone present.
@JsonKey(name: 'split_between') List<String>? get splitBetween;/// Shares set by hand, instead of an equal split: distinct members, each 0 to `amount_cents`, adding up to `amount_cents`. A zero share leaves that person out. When given, `split_between` is ignored.
 List<ExpenseShare>? get shares;/// Default today.
@JsonKey(name: 'spent_on') Date? get spentOn;
/// Create a copy of CreateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateExpenseRequestCopyWith<CreateExpenseRequest> get copyWith => _$CreateExpenseRequestCopyWithImpl<CreateExpenseRequest>(this as CreateExpenseRequest, _$identity);

  /// Serializes this CreateExpenseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateExpenseRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&const DeepCollectionEquality().equals(other.splitBetween, splitBetween)&&const DeepCollectionEquality().equals(other.shares, shares)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,const DeepCollectionEquality().hash(splitBetween),const DeepCollectionEquality().hash(shares),spentOn);

@override
String toString() {
  return 'CreateExpenseRequest(title: $title, amountCents: $amountCents, paidBy: $paidBy, splitBetween: $splitBetween, shares: $shares, spentOn: $spentOn)';
}


}

/// @nodoc
abstract mixin class $CreateExpenseRequestCopyWith<$Res>  {
  factory $CreateExpenseRequestCopyWith(CreateExpenseRequest value, $Res Function(CreateExpenseRequest) _then) = _$CreateExpenseRequestCopyWithImpl;
@useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'split_between') List<String>? splitBetween, List<ExpenseShare>? shares,@JsonKey(name: 'spent_on') Date? spentOn
});




}
/// @nodoc
class _$CreateExpenseRequestCopyWithImpl<$Res>
    implements $CreateExpenseRequestCopyWith<$Res> {
  _$CreateExpenseRequestCopyWithImpl(this._self, this._then);

  final CreateExpenseRequest _self;
  final $Res Function(CreateExpenseRequest) _then;

/// Create a copy of CreateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? splitBetween = freezed,Object? shares = freezed,Object? spentOn = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,splitBetween: freezed == splitBetween ? _self.splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>?,shares: freezed == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>?,spentOn: freezed == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as Date?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateExpenseRequest].
extension CreateExpenseRequestPatterns on CreateExpenseRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateExpenseRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateExpenseRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateExpenseRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateExpenseRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateExpenseRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateExpenseRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String>? splitBetween,  List<ExpenseShare>? shares, @JsonKey(name: 'spent_on')  Date? spentOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateExpenseRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.shares,_that.spentOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String>? splitBetween,  List<ExpenseShare>? shares, @JsonKey(name: 'spent_on')  Date? spentOn)  $default,) {final _that = this;
switch (_that) {
case _CreateExpenseRequest():
return $default(_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.shares,_that.spentOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String>? splitBetween,  List<ExpenseShare>? shares, @JsonKey(name: 'spent_on')  Date? spentOn)?  $default,) {final _that = this;
switch (_that) {
case _CreateExpenseRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.shares,_that.spentOn);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateExpenseRequest implements CreateExpenseRequest {
  const _CreateExpenseRequest({required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'paid_by') required this.paidBy, @JsonKey(name: 'split_between') final  List<String>? splitBetween, final  List<ExpenseShare>? shares, @JsonKey(name: 'spent_on') this.spentOn}): _splitBetween = splitBetween,_shares = shares;
  factory _CreateExpenseRequest.fromJson(Map<String, dynamic> json) => _$CreateExpenseRequestFromJson(json);

@override final  String title;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'paid_by') final  String paidBy;
/// Member ids. Default: everyone present.
 final  List<String>? _splitBetween;
/// Member ids. Default: everyone present.
@override@JsonKey(name: 'split_between') List<String>? get splitBetween {
  final value = _splitBetween;
  if (value == null) return null;
  if (_splitBetween is EqualUnmodifiableListView) return _splitBetween;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Shares set by hand, instead of an equal split: distinct members, each 0 to `amount_cents`, adding up to `amount_cents`. A zero share leaves that person out. When given, `split_between` is ignored.
 final  List<ExpenseShare>? _shares;
/// Shares set by hand, instead of an equal split: distinct members, each 0 to `amount_cents`, adding up to `amount_cents`. A zero share leaves that person out. When given, `split_between` is ignored.
@override List<ExpenseShare>? get shares {
  final value = _shares;
  if (value == null) return null;
  if (_shares is EqualUnmodifiableListView) return _shares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Default today.
@override@JsonKey(name: 'spent_on') final  Date? spentOn;

/// Create a copy of CreateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateExpenseRequestCopyWith<_CreateExpenseRequest> get copyWith => __$CreateExpenseRequestCopyWithImpl<_CreateExpenseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateExpenseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateExpenseRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&const DeepCollectionEquality().equals(other._splitBetween, _splitBetween)&&const DeepCollectionEquality().equals(other._shares, _shares)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,const DeepCollectionEquality().hash(_splitBetween),const DeepCollectionEquality().hash(_shares),spentOn);

@override
String toString() {
  return 'CreateExpenseRequest(title: $title, amountCents: $amountCents, paidBy: $paidBy, splitBetween: $splitBetween, shares: $shares, spentOn: $spentOn)';
}


}

/// @nodoc
abstract mixin class _$CreateExpenseRequestCopyWith<$Res> implements $CreateExpenseRequestCopyWith<$Res> {
  factory _$CreateExpenseRequestCopyWith(_CreateExpenseRequest value, $Res Function(_CreateExpenseRequest) _then) = __$CreateExpenseRequestCopyWithImpl;
@override @useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'split_between') List<String>? splitBetween, List<ExpenseShare>? shares,@JsonKey(name: 'spent_on') Date? spentOn
});




}
/// @nodoc
class __$CreateExpenseRequestCopyWithImpl<$Res>
    implements _$CreateExpenseRequestCopyWith<$Res> {
  __$CreateExpenseRequestCopyWithImpl(this._self, this._then);

  final _CreateExpenseRequest _self;
  final $Res Function(_CreateExpenseRequest) _then;

/// Create a copy of CreateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? splitBetween = freezed,Object? shares = freezed,Object? spentOn = freezed,}) {
  return _then(_CreateExpenseRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,splitBetween: freezed == splitBetween ? _self._splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>?,shares: freezed == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>?,spentOn: freezed == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as Date?,
  ));
}


}

// dart format on
