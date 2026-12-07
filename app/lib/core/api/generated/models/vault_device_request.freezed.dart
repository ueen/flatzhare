// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_device_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultDeviceRequest {

 VaultKey get pubkey;
/// Create a copy of VaultDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultDeviceRequestCopyWith<VaultDeviceRequest> get copyWith => _$VaultDeviceRequestCopyWithImpl<VaultDeviceRequest>(this as VaultDeviceRequest, _$identity);

  /// Serializes this VaultDeviceRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultDeviceRequest&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pubkey);

@override
String toString() {
  return 'VaultDeviceRequest(pubkey: $pubkey)';
}


}

/// @nodoc
abstract mixin class $VaultDeviceRequestCopyWith<$Res>  {
  factory $VaultDeviceRequestCopyWith(VaultDeviceRequest value, $Res Function(VaultDeviceRequest) _then) = _$VaultDeviceRequestCopyWithImpl;
@useResult
$Res call({
 VaultKey pubkey
});




}
/// @nodoc
class _$VaultDeviceRequestCopyWithImpl<$Res>
    implements $VaultDeviceRequestCopyWith<$Res> {
  _$VaultDeviceRequestCopyWithImpl(this._self, this._then);

  final VaultDeviceRequest _self;
  final $Res Function(VaultDeviceRequest) _then;

/// Create a copy of VaultDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pubkey = null,}) {
  return _then(_self.copyWith(
pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as VaultKey,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultDeviceRequest].
extension VaultDeviceRequestPatterns on VaultDeviceRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultDeviceRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultDeviceRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultDeviceRequest value)  $default,){
final _that = this;
switch (_that) {
case _VaultDeviceRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultDeviceRequest value)?  $default,){
final _that = this;
switch (_that) {
case _VaultDeviceRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( VaultKey pubkey)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultDeviceRequest() when $default != null:
return $default(_that.pubkey);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( VaultKey pubkey)  $default,) {final _that = this;
switch (_that) {
case _VaultDeviceRequest():
return $default(_that.pubkey);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( VaultKey pubkey)?  $default,) {final _that = this;
switch (_that) {
case _VaultDeviceRequest() when $default != null:
return $default(_that.pubkey);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultDeviceRequest implements VaultDeviceRequest {
  const _VaultDeviceRequest({required this.pubkey});
  factory _VaultDeviceRequest.fromJson(Map<String, dynamic> json) => _$VaultDeviceRequestFromJson(json);

@override final  VaultKey pubkey;

/// Create a copy of VaultDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultDeviceRequestCopyWith<_VaultDeviceRequest> get copyWith => __$VaultDeviceRequestCopyWithImpl<_VaultDeviceRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultDeviceRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultDeviceRequest&&(identical(other.pubkey, pubkey) || other.pubkey == pubkey));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pubkey);

@override
String toString() {
  return 'VaultDeviceRequest(pubkey: $pubkey)';
}


}

/// @nodoc
abstract mixin class _$VaultDeviceRequestCopyWith<$Res> implements $VaultDeviceRequestCopyWith<$Res> {
  factory _$VaultDeviceRequestCopyWith(_VaultDeviceRequest value, $Res Function(_VaultDeviceRequest) _then) = __$VaultDeviceRequestCopyWithImpl;
@override @useResult
$Res call({
 VaultKey pubkey
});




}
/// @nodoc
class __$VaultDeviceRequestCopyWithImpl<$Res>
    implements _$VaultDeviceRequestCopyWith<$Res> {
  __$VaultDeviceRequestCopyWithImpl(this._self, this._then);

  final _VaultDeviceRequest _self;
  final $Res Function(_VaultDeviceRequest) _then;

/// Create a copy of VaultDeviceRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pubkey = null,}) {
  return _then(_VaultDeviceRequest(
pubkey: null == pubkey ? _self.pubkey : pubkey // ignore: cast_nullable_to_non_nullable
as VaultKey,
  ));
}


}

// dart format on
