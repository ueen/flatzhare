// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'update_expense_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$UpdateExpenseRequest {

 String get title;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'paid_by') String get paidBy;@JsonKey(name: 'split_between') List<String> get splitBetween;@JsonKey(name: 'spent_on') Date get spentOn;/// Shares set by hand, instead of an equal split: distinct members, each 0 to `amount_cents`, adding up to `amount_cents`. A zero share leaves that person out. When given, `split_between` is ignored.
 List<ExpenseShare>? get shares;
/// Create a copy of UpdateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpdateExpenseRequestCopyWith<UpdateExpenseRequest> get copyWith => _$UpdateExpenseRequestCopyWithImpl<UpdateExpenseRequest>(this as UpdateExpenseRequest, _$identity);

  /// Serializes this UpdateExpenseRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UpdateExpenseRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&const DeepCollectionEquality().equals(other.splitBetween, splitBetween)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn)&&const DeepCollectionEquality().equals(other.shares, shares));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,const DeepCollectionEquality().hash(splitBetween),spentOn,const DeepCollectionEquality().hash(shares));

@override
String toString() {
  return 'UpdateExpenseRequest(title: $title, amountCents: $amountCents, paidBy: $paidBy, splitBetween: $splitBetween, spentOn: $spentOn, shares: $shares)';
}


}

/// @nodoc
abstract mixin class $UpdateExpenseRequestCopyWith<$Res>  {
  factory $UpdateExpenseRequestCopyWith(UpdateExpenseRequest value, $Res Function(UpdateExpenseRequest) _then) = _$UpdateExpenseRequestCopyWithImpl;
@useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'split_between') List<String> splitBetween,@JsonKey(name: 'spent_on') Date spentOn, List<ExpenseShare>? shares
});




}
/// @nodoc
class _$UpdateExpenseRequestCopyWithImpl<$Res>
    implements $UpdateExpenseRequestCopyWith<$Res> {
  _$UpdateExpenseRequestCopyWithImpl(this._self, this._then);

  final UpdateExpenseRequest _self;
  final $Res Function(UpdateExpenseRequest) _then;

/// Create a copy of UpdateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? splitBetween = null,Object? spentOn = null,Object? shares = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,splitBetween: null == splitBetween ? _self.splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as Date,shares: freezed == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>?,
  ));
}

}


/// Adds pattern-matching-related methods to [UpdateExpenseRequest].
extension UpdateExpenseRequestPatterns on UpdateExpenseRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UpdateExpenseRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UpdateExpenseRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UpdateExpenseRequest value)  $default,){
final _that = this;
switch (_that) {
case _UpdateExpenseRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UpdateExpenseRequest value)?  $default,){
final _that = this;
switch (_that) {
case _UpdateExpenseRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String> splitBetween, @JsonKey(name: 'spent_on')  Date spentOn,  List<ExpenseShare>? shares)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UpdateExpenseRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.spentOn,_that.shares);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String> splitBetween, @JsonKey(name: 'spent_on')  Date spentOn,  List<ExpenseShare>? shares)  $default,) {final _that = this;
switch (_that) {
case _UpdateExpenseRequest():
return $default(_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.spentOn,_that.shares);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy, @JsonKey(name: 'split_between')  List<String> splitBetween, @JsonKey(name: 'spent_on')  Date spentOn,  List<ExpenseShare>? shares)?  $default,) {final _that = this;
switch (_that) {
case _UpdateExpenseRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.splitBetween,_that.spentOn,_that.shares);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _UpdateExpenseRequest implements UpdateExpenseRequest {
  const _UpdateExpenseRequest({required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'paid_by') required this.paidBy, @JsonKey(name: 'split_between') required final  List<String> splitBetween, @JsonKey(name: 'spent_on') required this.spentOn, final  List<ExpenseShare>? shares}): _splitBetween = splitBetween,_shares = shares;
  factory _UpdateExpenseRequest.fromJson(Map<String, dynamic> json) => _$UpdateExpenseRequestFromJson(json);

@override final  String title;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'paid_by') final  String paidBy;
 final  List<String> _splitBetween;
@override@JsonKey(name: 'split_between') List<String> get splitBetween {
  if (_splitBetween is EqualUnmodifiableListView) return _splitBetween;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_splitBetween);
}

@override@JsonKey(name: 'spent_on') final  Date spentOn;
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


/// Create a copy of UpdateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UpdateExpenseRequestCopyWith<_UpdateExpenseRequest> get copyWith => __$UpdateExpenseRequestCopyWithImpl<_UpdateExpenseRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$UpdateExpenseRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UpdateExpenseRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&const DeepCollectionEquality().equals(other._splitBetween, _splitBetween)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn)&&const DeepCollectionEquality().equals(other._shares, _shares));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,const DeepCollectionEquality().hash(_splitBetween),spentOn,const DeepCollectionEquality().hash(_shares));

@override
String toString() {
  return 'UpdateExpenseRequest(title: $title, amountCents: $amountCents, paidBy: $paidBy, splitBetween: $splitBetween, spentOn: $spentOn, shares: $shares)';
}


}

/// @nodoc
abstract mixin class _$UpdateExpenseRequestCopyWith<$Res> implements $UpdateExpenseRequestCopyWith<$Res> {
  factory _$UpdateExpenseRequestCopyWith(_UpdateExpenseRequest value, $Res Function(_UpdateExpenseRequest) _then) = __$UpdateExpenseRequestCopyWithImpl;
@override @useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy,@JsonKey(name: 'split_between') List<String> splitBetween,@JsonKey(name: 'spent_on') Date spentOn, List<ExpenseShare>? shares
});




}
/// @nodoc
class __$UpdateExpenseRequestCopyWithImpl<$Res>
    implements _$UpdateExpenseRequestCopyWith<$Res> {
  __$UpdateExpenseRequestCopyWithImpl(this._self, this._then);

  final _UpdateExpenseRequest _self;
  final $Res Function(_UpdateExpenseRequest) _then;

/// Create a copy of UpdateExpenseRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? splitBetween = null,Object? spentOn = null,Object? shares = freezed,}) {
  return _then(_UpdateExpenseRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,splitBetween: null == splitBetween ? _self._splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as Date,shares: freezed == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as List<ExpenseShare>?,
  ));
}


}

// dart format on
