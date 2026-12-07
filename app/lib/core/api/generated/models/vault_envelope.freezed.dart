// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_envelope.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultEnvelope {

 String get id;@JsonKey(name: 'from_member_id') String get fromMemberId; VaultKey get ephemeral; VaultBox get box;@JsonKey(name: 'created_at') DateTime get createdAt;
/// Create a copy of VaultEnvelope
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultEnvelopeCopyWith<VaultEnvelope> get copyWith => _$VaultEnvelopeCopyWithImpl<VaultEnvelope>(this as VaultEnvelope, _$identity);

  /// Serializes this VaultEnvelope to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultEnvelope&&(identical(other.id, id) || other.id == id)&&(identical(other.fromMemberId, fromMemberId) || other.fromMemberId == fromMemberId)&&(identical(other.ephemeral, ephemeral) || other.ephemeral == ephemeral)&&(identical(other.box, box) || other.box == box)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fromMemberId,ephemeral,box,createdAt);

@override
String toString() {
  return 'VaultEnvelope(id: $id, fromMemberId: $fromMemberId, ephemeral: $ephemeral, box: $box, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $VaultEnvelopeCopyWith<$Res>  {
  factory $VaultEnvelopeCopyWith(VaultEnvelope value, $Res Function(VaultEnvelope) _then) = _$VaultEnvelopeCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'from_member_id') String fromMemberId, VaultKey ephemeral, VaultBox box,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class _$VaultEnvelopeCopyWithImpl<$Res>
    implements $VaultEnvelopeCopyWith<$Res> {
  _$VaultEnvelopeCopyWithImpl(this._self, this._then);

  final VaultEnvelope _self;
  final $Res Function(VaultEnvelope) _then;

/// Create a copy of VaultEnvelope
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? fromMemberId = null,Object? ephemeral = null,Object? box = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromMemberId: null == fromMemberId ? _self.fromMemberId : fromMemberId // ignore: cast_nullable_to_non_nullable
as String,ephemeral: null == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as VaultKey,box: null == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as VaultBox,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultEnvelope].
extension VaultEnvelopePatterns on VaultEnvelope {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultEnvelope value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultEnvelope() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultEnvelope value)  $default,){
final _that = this;
switch (_that) {
case _VaultEnvelope():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultEnvelope value)?  $default,){
final _that = this;
switch (_that) {
case _VaultEnvelope() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'from_member_id')  String fromMemberId,  VaultKey ephemeral,  VaultBox box, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultEnvelope() when $default != null:
return $default(_that.id,_that.fromMemberId,_that.ephemeral,_that.box,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'from_member_id')  String fromMemberId,  VaultKey ephemeral,  VaultBox box, @JsonKey(name: 'created_at')  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _VaultEnvelope():
return $default(_that.id,_that.fromMemberId,_that.ephemeral,_that.box,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'from_member_id')  String fromMemberId,  VaultKey ephemeral,  VaultBox box, @JsonKey(name: 'created_at')  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _VaultEnvelope() when $default != null:
return $default(_that.id,_that.fromMemberId,_that.ephemeral,_that.box,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultEnvelope implements VaultEnvelope {
  const _VaultEnvelope({required this.id, @JsonKey(name: 'from_member_id') required this.fromMemberId, required this.ephemeral, required this.box, @JsonKey(name: 'created_at') required this.createdAt});
  factory _VaultEnvelope.fromJson(Map<String, dynamic> json) => _$VaultEnvelopeFromJson(json);

@override final  String id;
@override@JsonKey(name: 'from_member_id') final  String fromMemberId;
@override final  VaultKey ephemeral;
@override final  VaultBox box;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;

/// Create a copy of VaultEnvelope
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultEnvelopeCopyWith<_VaultEnvelope> get copyWith => __$VaultEnvelopeCopyWithImpl<_VaultEnvelope>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultEnvelopeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultEnvelope&&(identical(other.id, id) || other.id == id)&&(identical(other.fromMemberId, fromMemberId) || other.fromMemberId == fromMemberId)&&(identical(other.ephemeral, ephemeral) || other.ephemeral == ephemeral)&&(identical(other.box, box) || other.box == box)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,fromMemberId,ephemeral,box,createdAt);

@override
String toString() {
  return 'VaultEnvelope(id: $id, fromMemberId: $fromMemberId, ephemeral: $ephemeral, box: $box, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$VaultEnvelopeCopyWith<$Res> implements $VaultEnvelopeCopyWith<$Res> {
  factory _$VaultEnvelopeCopyWith(_VaultEnvelope value, $Res Function(_VaultEnvelope) _then) = __$VaultEnvelopeCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'from_member_id') String fromMemberId, VaultKey ephemeral, VaultBox box,@JsonKey(name: 'created_at') DateTime createdAt
});




}
/// @nodoc
class __$VaultEnvelopeCopyWithImpl<$Res>
    implements _$VaultEnvelopeCopyWith<$Res> {
  __$VaultEnvelopeCopyWithImpl(this._self, this._then);

  final _VaultEnvelope _self;
  final $Res Function(_VaultEnvelope) _then;

/// Create a copy of VaultEnvelope
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? fromMemberId = null,Object? ephemeral = null,Object? box = null,Object? createdAt = null,}) {
  return _then(_VaultEnvelope(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromMemberId: null == fromMemberId ? _self.fromMemberId : fromMemberId // ignore: cast_nullable_to_non_nullable
as String,ephemeral: null == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as VaultKey,box: null == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as VaultBox,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
