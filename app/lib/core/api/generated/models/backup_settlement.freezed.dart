// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_settlement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupSettlement {

@JsonKey(name: 'from_id') String get fromId;@JsonKey(name: 'to_id') String get toId;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'created_at') DateTime? get createdAt;
/// Create a copy of BackupSettlement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupSettlementCopyWith<BackupSettlement> get copyWith => _$BackupSettlementCopyWithImpl<BackupSettlement>(this as BackupSettlement, _$identity);

  /// Serializes this BackupSettlement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupSettlement&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fromId,toId,amountCents,createdAt);

@override
String toString() {
  return 'BackupSettlement(fromId: $fromId, toId: $toId, amountCents: $amountCents, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $BackupSettlementCopyWith<$Res>  {
  factory $BackupSettlementCopyWith(BackupSettlement value, $Res Function(BackupSettlement) _then) = _$BackupSettlementCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'from_id') String fromId,@JsonKey(name: 'to_id') String toId,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class _$BackupSettlementCopyWithImpl<$Res>
    implements $BackupSettlementCopyWith<$Res> {
  _$BackupSettlementCopyWithImpl(this._self, this._then);

  final BackupSettlement _self;
  final $Res Function(BackupSettlement) _then;

/// Create a copy of BackupSettlement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fromId = null,Object? toId = null,Object? amountCents = null,Object? createdAt = freezed,}) {
  return _then(_self.copyWith(
fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupSettlement].
extension BackupSettlementPatterns on BackupSettlement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupSettlement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupSettlement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupSettlement value)  $default,){
final _that = this;
switch (_that) {
case _BackupSettlement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupSettlement value)?  $default,){
final _that = this;
switch (_that) {
case _BackupSettlement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'from_id')  String fromId, @JsonKey(name: 'to_id')  String toId, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupSettlement() when $default != null:
return $default(_that.fromId,_that.toId,_that.amountCents,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'from_id')  String fromId, @JsonKey(name: 'to_id')  String toId, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'created_at')  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _BackupSettlement():
return $default(_that.fromId,_that.toId,_that.amountCents,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'from_id')  String fromId, @JsonKey(name: 'to_id')  String toId, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'created_at')  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _BackupSettlement() when $default != null:
return $default(_that.fromId,_that.toId,_that.amountCents,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupSettlement implements BackupSettlement {
  const _BackupSettlement({@JsonKey(name: 'from_id') required this.fromId, @JsonKey(name: 'to_id') required this.toId, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'created_at') this.createdAt});
  factory _BackupSettlement.fromJson(Map<String, dynamic> json) => _$BackupSettlementFromJson(json);

@override@JsonKey(name: 'from_id') final  String fromId;
@override@JsonKey(name: 'to_id') final  String toId;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'created_at') final  DateTime? createdAt;

/// Create a copy of BackupSettlement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupSettlementCopyWith<_BackupSettlement> get copyWith => __$BackupSettlementCopyWithImpl<_BackupSettlement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupSettlementToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupSettlement&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,fromId,toId,amountCents,createdAt);

@override
String toString() {
  return 'BackupSettlement(fromId: $fromId, toId: $toId, amountCents: $amountCents, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$BackupSettlementCopyWith<$Res> implements $BackupSettlementCopyWith<$Res> {
  factory _$BackupSettlementCopyWith(_BackupSettlement value, $Res Function(_BackupSettlement) _then) = __$BackupSettlementCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'from_id') String fromId,@JsonKey(name: 'to_id') String toId,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'created_at') DateTime? createdAt
});




}
/// @nodoc
class __$BackupSettlementCopyWithImpl<$Res>
    implements _$BackupSettlementCopyWith<$Res> {
  __$BackupSettlementCopyWithImpl(this._self, this._then);

  final _BackupSettlement _self;
  final $Res Function(_BackupSettlement) _then;

/// Create a copy of BackupSettlement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fromId = null,Object? toId = null,Object? amountCents = null,Object? createdAt = freezed,}) {
  return _then(_BackupSettlement(
fromId: null == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String,toId: null == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
