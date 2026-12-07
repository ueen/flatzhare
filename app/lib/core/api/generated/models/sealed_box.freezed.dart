// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'sealed_box.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SealedBox {

/// The recipient device.
@JsonKey(name: 'device_id') String get deviceId; VaultKey get ephemeral; VaultBox get box;
/// Create a copy of SealedBox
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SealedBoxCopyWith<SealedBox> get copyWith => _$SealedBoxCopyWithImpl<SealedBox>(this as SealedBox, _$identity);

  /// Serializes this SealedBox to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SealedBox&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.ephemeral, ephemeral) || other.ephemeral == ephemeral)&&(identical(other.box, box) || other.box == box));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceId,ephemeral,box);

@override
String toString() {
  return 'SealedBox(deviceId: $deviceId, ephemeral: $ephemeral, box: $box)';
}


}

/// @nodoc
abstract mixin class $SealedBoxCopyWith<$Res>  {
  factory $SealedBoxCopyWith(SealedBox value, $Res Function(SealedBox) _then) = _$SealedBoxCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'device_id') String deviceId, VaultKey ephemeral, VaultBox box
});




}
/// @nodoc
class _$SealedBoxCopyWithImpl<$Res>
    implements $SealedBoxCopyWith<$Res> {
  _$SealedBoxCopyWithImpl(this._self, this._then);

  final SealedBox _self;
  final $Res Function(SealedBox) _then;

/// Create a copy of SealedBox
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? deviceId = null,Object? ephemeral = null,Object? box = null,}) {
  return _then(_self.copyWith(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,ephemeral: null == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as VaultKey,box: null == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as VaultBox,
  ));
}

}


/// Adds pattern-matching-related methods to [SealedBox].
extension SealedBoxPatterns on SealedBox {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SealedBox value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SealedBox() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SealedBox value)  $default,){
final _that = this;
switch (_that) {
case _SealedBox():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SealedBox value)?  $default,){
final _that = this;
switch (_that) {
case _SealedBox() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_id')  String deviceId,  VaultKey ephemeral,  VaultBox box)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SealedBox() when $default != null:
return $default(_that.deviceId,_that.ephemeral,_that.box);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'device_id')  String deviceId,  VaultKey ephemeral,  VaultBox box)  $default,) {final _that = this;
switch (_that) {
case _SealedBox():
return $default(_that.deviceId,_that.ephemeral,_that.box);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'device_id')  String deviceId,  VaultKey ephemeral,  VaultBox box)?  $default,) {final _that = this;
switch (_that) {
case _SealedBox() when $default != null:
return $default(_that.deviceId,_that.ephemeral,_that.box);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SealedBox implements SealedBox {
  const _SealedBox({@JsonKey(name: 'device_id') required this.deviceId, required this.ephemeral, required this.box});
  factory _SealedBox.fromJson(Map<String, dynamic> json) => _$SealedBoxFromJson(json);

/// The recipient device.
@override@JsonKey(name: 'device_id') final  String deviceId;
@override final  VaultKey ephemeral;
@override final  VaultBox box;

/// Create a copy of SealedBox
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SealedBoxCopyWith<_SealedBox> get copyWith => __$SealedBoxCopyWithImpl<_SealedBox>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SealedBoxToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SealedBox&&(identical(other.deviceId, deviceId) || other.deviceId == deviceId)&&(identical(other.ephemeral, ephemeral) || other.ephemeral == ephemeral)&&(identical(other.box, box) || other.box == box));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,deviceId,ephemeral,box);

@override
String toString() {
  return 'SealedBox(deviceId: $deviceId, ephemeral: $ephemeral, box: $box)';
}


}

/// @nodoc
abstract mixin class _$SealedBoxCopyWith<$Res> implements $SealedBoxCopyWith<$Res> {
  factory _$SealedBoxCopyWith(_SealedBox value, $Res Function(_SealedBox) _then) = __$SealedBoxCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'device_id') String deviceId, VaultKey ephemeral, VaultBox box
});




}
/// @nodoc
class __$SealedBoxCopyWithImpl<$Res>
    implements _$SealedBoxCopyWith<$Res> {
  __$SealedBoxCopyWithImpl(this._self, this._then);

  final _SealedBox _self;
  final $Res Function(_SealedBox) _then;

/// Create a copy of SealedBox
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? deviceId = null,Object? ephemeral = null,Object? box = null,}) {
  return _then(_SealedBox(
deviceId: null == deviceId ? _self.deviceId : deviceId // ignore: cast_nullable_to_non_nullable
as String,ephemeral: null == ephemeral ? _self.ephemeral : ephemeral // ignore: cast_nullable_to_non_nullable
as VaultKey,box: null == box ? _self.box : box // ignore: cast_nullable_to_non_nullable
as VaultBox,
  ));
}


}

// dart format on
