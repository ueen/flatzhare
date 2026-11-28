// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settlement_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SettlementRequest {

@JsonKey(name: 'from_id') String get fromId;@JsonKey(name: 'to_id') String get toId;@JsonKey(name: 'amount_cents') int get amountCents;
/// Create a copy of SettlementRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementRequestCopyWith<SettlementRequest> get copyWith => _$SettlementRequestCopyWithImpl<SettlementRequest>(this as SettlementRequest, _$identity);

  /// Serializes this SettlementRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettlementRequest&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fromId,toId,amountCents);

@override
String toString() {
  return 'SettlementRequest(fromId: $fromId, toId: $toId, amountCents: $amountCents)';
}


}

/// @nodoc
abstract mixin class $SettlementRequestCopyWith<$Res>  {
  factory $SettlementRequestCopyWith(SettlementRequest value, $Res Function(SettlementRequest) _then) = _$SettlementRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'from_id') String fromId,@JsonKey(name: 'to_id') String toId,@JsonKey(name: 'amount_cents') int amountCents
});




}
/// @nodoc
class _$SettlementRequestCopyWithImpl<$Res>
    implements $SettlementRequestCopyWith<$Res> {
  _$SettlementRequestCopyWithImpl(this._self, this._then);

  final SettlementRequest _self;
  final $Res Function(SettlementRequest) _then;

/// Create a copy of SettlementRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromId = null,Object? toId = null,Object? amountCents = null,}) {
  return _then(_self.copyWith(
fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SettlementRequest].
extension SettlementRequestPatterns on SettlementRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SettlementRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SettlementRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SettlementRequest value)  $default,){
final _that = this;
switch (_that) {
case _SettlementRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SettlementRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SettlementRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'from_id')  String fromId, @JsonKey(name: 'to_id')  String toId, @JsonKey(name: 'amount_cents')  int amountCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SettlementRequest() when $default != null:
return $default(_that.fromId,_that.toId,_that.amountCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'from_id')  String fromId, @JsonKey(name: 'to_id')  String toId, @JsonKey(name: 'amount_cents')  int amountCents)  $default,) {final _that = this;
switch (_that) {
case _SettlementRequest():
return $default(_that.fromId,_that.toId,_that.amountCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'from_id')  String fromId, @JsonKey(name: 'to_id')  String toId, @JsonKey(name: 'amount_cents')  int amountCents)?  $default,) {final _that = this;
switch (_that) {
case _SettlementRequest() when $default != null:
return $default(_that.fromId,_that.toId,_that.amountCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SettlementRequest implements SettlementRequest {
  const _SettlementRequest({@JsonKey(name: 'from_id') required this.fromId, @JsonKey(name: 'to_id') required this.toId, @JsonKey(name: 'amount_cents') required this.amountCents});
  factory _SettlementRequest.fromJson(Map<String, dynamic> json) => _$SettlementRequestFromJson(json);

@override@JsonKey(name: 'from_id') final  String fromId;
@override@JsonKey(name: 'to_id') final  String toId;
@override@JsonKey(name: 'amount_cents') final  int amountCents;

/// Create a copy of SettlementRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettlementRequestCopyWith<_SettlementRequest> get copyWith => __$SettlementRequestCopyWithImpl<_SettlementRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SettlementRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SettlementRequest&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fromId,toId,amountCents);

@override
String toString() {
  return 'SettlementRequest(fromId: $fromId, toId: $toId, amountCents: $amountCents)';
}


}

/// @nodoc
abstract mixin class _$SettlementRequestCopyWith<$Res> implements $SettlementRequestCopyWith<$Res> {
  factory _$SettlementRequestCopyWith(_SettlementRequest value, $Res Function(_SettlementRequest) _then) = __$SettlementRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'from_id') String fromId,@JsonKey(name: 'to_id') String toId,@JsonKey(name: 'amount_cents') int amountCents
});




}
/// @nodoc
class __$SettlementRequestCopyWithImpl<$Res>
    implements _$SettlementRequestCopyWith<$Res> {
  __$SettlementRequestCopyWithImpl(this._self, this._then);

  final _SettlementRequest _self;
  final $Res Function(_SettlementRequest) _then;

/// Create a copy of SettlementRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromId = null,Object? toId = null,Object? amountCents = null,}) {
  return _then(_SettlementRequest(
fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
