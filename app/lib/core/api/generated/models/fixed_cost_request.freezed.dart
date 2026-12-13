// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_cost_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedCostRequest {

 String get title;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'split_equally') bool get splitEqually; bool get active;/// Who pays the landlord / provider; null or missing for nobody in particular (a flat account).
@JsonKey(name: 'paid_by') String? get paidBy; FixedCostInterval? get interval;
/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedCostRequestCopyWith<FixedCostRequest> get copyWith => _$FixedCostRequestCopyWithImpl<FixedCostRequest>(this as FixedCostRequest, _$identity);

  /// Serializes this FixedCostRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedCostRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.splitEqually, splitEqually) || other.splitEqually == splitEqually)&&(identical(other.active, active) || other.active == active)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.interval, interval) || other.interval == interval));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,splitEqually,active,paidBy,interval);

@override
String toString() {
  return 'FixedCostRequest(title: $title, amountCents: $amountCents, splitEqually: $splitEqually, active: $active, paidBy: $paidBy, interval: $interval)';
}


}

/// @nodoc
abstract mixin class $FixedCostRequestCopyWith<$Res>  {
  factory $FixedCostRequestCopyWith(FixedCostRequest value, $Res Function(FixedCostRequest) _then) = _$FixedCostRequestCopyWithImpl;
@useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'split_equally') bool splitEqually, bool active,@JsonKey(name: 'paid_by') String? paidBy, FixedCostInterval? interval
});




}
/// @nodoc
class _$FixedCostRequestCopyWithImpl<$Res>
    implements $FixedCostRequestCopyWith<$Res> {
  _$FixedCostRequestCopyWithImpl(this._self, this._then);

  final FixedCostRequest _self;
  final $Res Function(FixedCostRequest) _then;

/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amountCents = null,Object? splitEqually = null,Object? active = null,Object? paidBy = freezed,Object? interval = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,splitEqually: null == splitEqually ? _self.splitEqually : splitEqually // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,paidBy: freezed == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String?,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval?,
  ));
}

}


/// Adds pattern-matching-related methods to [FixedCostRequest].
extension FixedCostRequestPatterns on FixedCostRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedCostRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedCostRequest value)  $default,){
final _that = this;
switch (_that) {
case _FixedCostRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedCostRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active, @JsonKey(name: 'paid_by')  String? paidBy,  FixedCostInterval? interval)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.splitEqually,_that.active,_that.paidBy,_that.interval);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active, @JsonKey(name: 'paid_by')  String? paidBy,  FixedCostInterval? interval)  $default,) {final _that = this;
switch (_that) {
case _FixedCostRequest():
return $default(_that.title,_that.amountCents,_that.splitEqually,_that.active,_that.paidBy,_that.interval);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'split_equally')  bool splitEqually,  bool active, @JsonKey(name: 'paid_by')  String? paidBy,  FixedCostInterval? interval)?  $default,) {final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.splitEqually,_that.active,_that.paidBy,_that.interval);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedCostRequest implements FixedCostRequest {
  const _FixedCostRequest({required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'split_equally') this.splitEqually = false, this.active = true, @JsonKey(name: 'paid_by') this.paidBy, this.interval});
  factory _FixedCostRequest.fromJson(Map<String, dynamic> json) => _$FixedCostRequestFromJson(json);

@override final  String title;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'split_equally') final  bool splitEqually;
@override@JsonKey() final  bool active;
/// Who pays the landlord / provider; null or missing for nobody in particular (a flat account).
@override@JsonKey(name: 'paid_by') final  String? paidBy;
@override final  FixedCostInterval? interval;

/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedCostRequestCopyWith<_FixedCostRequest> get copyWith => __$FixedCostRequestCopyWithImpl<_FixedCostRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedCostRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedCostRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.splitEqually, splitEqually) || other.splitEqually == splitEqually)&&(identical(other.active, active) || other.active == active)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.interval, interval) || other.interval == interval));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,splitEqually,active,paidBy,interval);

@override
String toString() {
  return 'FixedCostRequest(title: $title, amountCents: $amountCents, splitEqually: $splitEqually, active: $active, paidBy: $paidBy, interval: $interval)';
}


}

/// @nodoc
abstract mixin class _$FixedCostRequestCopyWith<$Res> implements $FixedCostRequestCopyWith<$Res> {
  factory _$FixedCostRequestCopyWith(_FixedCostRequest value, $Res Function(_FixedCostRequest) _then) = __$FixedCostRequestCopyWithImpl;
@override @useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'split_equally') bool splitEqually, bool active,@JsonKey(name: 'paid_by') String? paidBy, FixedCostInterval? interval
});




}
/// @nodoc
class __$FixedCostRequestCopyWithImpl<$Res>
    implements _$FixedCostRequestCopyWith<$Res> {
  __$FixedCostRequestCopyWithImpl(this._self, this._then);

  final _FixedCostRequest _self;
  final $Res Function(_FixedCostRequest) _then;

/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amountCents = null,Object? splitEqually = null,Object? active = null,Object? paidBy = freezed,Object? interval = freezed,}) {
  return _then(_FixedCostRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,splitEqually: null == splitEqually ? _self.splitEqually : splitEqually // ignore: cast_nullable_to_non_nullable
as bool,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,paidBy: freezed == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String?,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval?,
  ));
}


}

// dart format on
