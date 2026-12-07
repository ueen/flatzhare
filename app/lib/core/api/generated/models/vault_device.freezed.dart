// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_device.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultDevice {

@JsonKey(name: 'device_id') String get deviceId;@JsonKey(name: 'member_id') String get memberId; VaultKey get pubkey;
/// Create a copy of VaultDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultDeviceCopyWith<VaultDevice> get copyWith => _$VaultDeviceCopyWithImpl<VaultDevice>(this as VaultDevice, _$identity);

  /// Serializes this VaultDevice to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultDevice&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceId,memberId,pubkey);

@override
String toString() {
  return 'VaultDevice(deviceId: $deviceId, memberId: $memberId, pubkey: $pubkey)';
}


}

/// @nodoc
abstract mixin class $VaultDeviceCopyWith<$Res>  {
  factory $VaultDeviceCopyWith(VaultDevice value, $Res Function(VaultDevice) _then) = _$VaultDeviceCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'device_id') String deviceId,@JsonKey(name: 'member_id') String memberId, VaultKey pubkey
});




}
/// @nodoc
class _$VaultDeviceCopyWithImpl<$Res>
    implements $VaultDeviceCopyWith<$Res> {
  _$VaultDeviceCopyWithImpl(this._self, this._then);

  final VaultDevice _self;
  final $Res Function(VaultDevice) _then;

/// Create a copy of VaultDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? memberId = null,Object? pubkey = null,}) {
  return _then(_self.copyWith(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as VaultKey,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultDevice].
extension VaultDevicePatterns on VaultDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultDevice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultDevice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultDevice value)  $default,){
final _that = this;
switch (_that) {
case _VaultDevice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultDevice value)?  $default,){
final _that = this;
switch (_that) {
case _VaultDevice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'member_id')  String memberId,  VaultKey pubkey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultDevice() when $default != null:
return $default(_that.deviceId,_that.memberId,_that.pubkey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'member_id')  String memberId,  VaultKey pubkey)  $default,) {final _that = this;
switch (_that) {
case _VaultDevice():
return $default(_that.deviceId,_that.memberId,_that.pubkey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'device_id')  String deviceId, @JsonKey(name: 'member_id')  String memberId,  VaultKey pubkey)?  $default,) {final _that = this;
switch (_that) {
case _VaultDevice() when $default != null:
return $default(_that.deviceId,_that.memberId,_that.pubkey);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultDevice implements VaultDevice {
  const _VaultDevice({@JsonKey(name: 'device_id') required this.deviceId, @JsonKey(name: 'member_id') required this.memberId, required this.pubkey});
  factory _VaultDevice.fromJson(Map<String, dynamic> json) => _$VaultDeviceFromJson(json);

@override@JsonKey(name: 'device_id') final  String deviceId;
@override@JsonKey(name: 'member_id') final  String memberId;
@override final  VaultKey pubkey;

/// Create a copy of VaultDevice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultDeviceCopyWith<_VaultDevice> get copyWith => __$VaultDeviceCopyWithImpl<_VaultDevice>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultDeviceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultDevice&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceId,memberId,pubkey);

@override
String toString() {
  return 'VaultDevice(deviceId: $deviceId, memberId: $memberId, pubkey: $pubkey)';
}


}

/// @nodoc
abstract mixin class _$VaultDeviceCopyWith<$Res> implements $VaultDeviceCopyWith<$Res> {
  factory _$VaultDeviceCopyWith(_VaultDevice value, $Res Function(_VaultDevice) _then) = __$VaultDeviceCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'device_id') String deviceId,@JsonKey(name: 'member_id') String memberId, VaultKey pubkey
});




}
/// @nodoc
class __$VaultDeviceCopyWithImpl<$Res>
    implements _$VaultDeviceCopyWith<$Res> {
  __$VaultDeviceCopyWithImpl(this._self, this._then);

  final _VaultDevice _self;
  final $Res Function(_VaultDevice) _then;

/// Create a copy of VaultDevice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? memberId = null,Object? pubkey = null,}) {
  return _then(_VaultDevice(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as VaultKey,
  ));
}


}

// dart format on
