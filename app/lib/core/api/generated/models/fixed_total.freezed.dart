// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_total.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedTotal {

@JsonKey(name: 'member_id') String get memberId;/// Their shares of all active fixed costs plus the buffer.
@JsonKey(name: 'total_cents') int get totalCents;@JsonKey(name: 'buffer_cents') int get bufferCents;/// Whom to pay how much each month so that those who pay the providers get the others' shares back, in as few payments as possible across the flat (a member never pays someone who also pays them). Costs without a payer need no payments. Without themselves.
@JsonKey(name: 'pay_to') List<PayTo> get payTo;
/// Create a copy of FixedTotal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedTotalCopyWith<FixedTotal> get copyWith => _$FixedTotalCopyWithImpl<FixedTotal>(this as FixedTotal, _$identity);

  /// Serializes this FixedTotal to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedTotal&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.totalCents, totalCents) || other.totalCents == totalCents)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&const DeepCollectionEquality().equals(other.payTo, payTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,totalCents,bufferCents,const DeepCollectionEquality().hash(payTo));

@override
String toString() {
  return 'FixedTotal(memberId: $memberId, totalCents: $totalCents, bufferCents: $bufferCents, payTo: $payTo)';
}


}

/// @nodoc
abstract mixin class $FixedTotalCopyWith<$Res>  {
  factory $FixedTotalCopyWith(FixedTotal value, $Res Function(FixedTotal) _then) = _$FixedTotalCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'total_cents') int totalCents,@JsonKey(name: 'buffer_cents') int bufferCents,@JsonKey(name: 'pay_to') List<PayTo> payTo
});




}
/// @nodoc
class _$FixedTotalCopyWithImpl<$Res>
    implements $FixedTotalCopyWith<$Res> {
  _$FixedTotalCopyWithImpl(this._self, this._then);

  final FixedTotal _self;
  final $Res Function(FixedTotal) _then;

/// Create a copy of FixedTotal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? totalCents = null,Object? bufferCents = null,Object? payTo = null,}) {
  return _then(_self.copyWith(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,totalCents: null == totalCents ? _self.totalCents : totalCents // ignore: cast_nullable_to_non_nullable
as int,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,payTo: null == payTo ? _self.payTo : payTo // ignore: cast_nullable_to_non_nullable
as List<PayTo>,
  ));
}

}


/// Adds pattern-matching-related methods to [FixedTotal].
extension FixedTotalPatterns on FixedTotal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedTotal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedTotal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedTotal value)  $default,){
final _that = this;
switch (_that) {
case _FixedTotal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedTotal value)?  $default,){
final _that = this;
switch (_that) {
case _FixedTotal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'total_cents')  int totalCents, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'pay_to')  List<PayTo> payTo)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedTotal() when $default != null:
return $default(_that.memberId,_that.totalCents,_that.bufferCents,_that.payTo);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'total_cents')  int totalCents, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'pay_to')  List<PayTo> payTo)  $default,) {final _that = this;
switch (_that) {
case _FixedTotal():
return $default(_that.memberId,_that.totalCents,_that.bufferCents,_that.payTo);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'total_cents')  int totalCents, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'pay_to')  List<PayTo> payTo)?  $default,) {final _that = this;
switch (_that) {
case _FixedTotal() when $default != null:
return $default(_that.memberId,_that.totalCents,_that.bufferCents,_that.payTo);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedTotal implements FixedTotal {
  const _FixedTotal({@JsonKey(name: 'member_id') required this.memberId, @JsonKey(name: 'total_cents') required this.totalCents, @JsonKey(name: 'buffer_cents') required this.bufferCents, @JsonKey(name: 'pay_to') required final  List<PayTo> payTo}): _payTo = payTo;
  factory _FixedTotal.fromJson(Map<String, dynamic> json) => _$FixedTotalFromJson(json);

@override@JsonKey(name: 'member_id') final  String memberId;
/// Their shares of all active fixed costs plus the buffer.
@override@JsonKey(name: 'total_cents') final  int totalCents;
@override@JsonKey(name: 'buffer_cents') final  int bufferCents;
/// Whom to pay how much each month so that those who pay the providers get the others' shares back, in as few payments as possible across the flat (a member never pays someone who also pays them). Costs without a payer need no payments. Without themselves.
 final  List<PayTo> _payTo;
/// Whom to pay how much each month so that those who pay the providers get the others' shares back, in as few payments as possible across the flat (a member never pays someone who also pays them). Costs without a payer need no payments. Without themselves.
@override@JsonKey(name: 'pay_to') List<PayTo> get payTo {
  if (_payTo is EqualUnmodifiableListView) return _payTo;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_payTo);
}


/// Create a copy of FixedTotal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedTotalCopyWith<_FixedTotal> get copyWith => __$FixedTotalCopyWithImpl<_FixedTotal>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedTotalToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedTotal&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.totalCents, totalCents) || other.totalCents == totalCents)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&const DeepCollectionEquality().equals(other._payTo, _payTo));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,totalCents,bufferCents,const DeepCollectionEquality().hash(_payTo));

@override
String toString() {
  return 'FixedTotal(memberId: $memberId, totalCents: $totalCents, bufferCents: $bufferCents, payTo: $payTo)';
}


}

/// @nodoc
abstract mixin class _$FixedTotalCopyWith<$Res> implements $FixedTotalCopyWith<$Res> {
  factory _$FixedTotalCopyWith(_FixedTotal value, $Res Function(_FixedTotal) _then) = __$FixedTotalCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'total_cents') int totalCents,@JsonKey(name: 'buffer_cents') int bufferCents,@JsonKey(name: 'pay_to') List<PayTo> payTo
});




}
/// @nodoc
class __$FixedTotalCopyWithImpl<$Res>
    implements _$FixedTotalCopyWith<$Res> {
  __$FixedTotalCopyWithImpl(this._self, this._then);

  final _FixedTotal _self;
  final $Res Function(_FixedTotal) _then;

/// Create a copy of FixedTotal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? totalCents = null,Object? bufferCents = null,Object? payTo = null,}) {
  return _then(_FixedTotal(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,totalCents: null == totalCents ? _self.totalCents : totalCents // ignore: cast_nullable_to_non_nullable
as int,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,payTo: null == payTo ? _self._payTo : payTo // ignore: cast_nullable_to_non_nullable
as List<PayTo>,
  ));
}


}

// dart format on
