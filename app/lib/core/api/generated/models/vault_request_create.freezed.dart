// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_request_create.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultRequestCreate {

/// The typed address sealed to each device (purpose `address`); at most 1 KB each.
 List<SealedBox>? get boxes;
/// Create a copy of VaultRequestCreate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultRequestCreateCopyWith<VaultRequestCreate> get copyWith => _$VaultRequestCreateCopyWithImpl<VaultRequestCreate>(this as VaultRequestCreate, _$identity);

  /// Serializes this VaultRequestCreate to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultRequestCreate&&const DeepCollectionEquality().equals(other.boxes, boxes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(boxes));

@override
String toString() {
  return 'VaultRequestCreate(boxes: $boxes)';
}


}

/// @nodoc
abstract mixin class $VaultRequestCreateCopyWith<$Res>  {
  factory $VaultRequestCreateCopyWith(VaultRequestCreate value, $Res Function(VaultRequestCreate) _then) = _$VaultRequestCreateCopyWithImpl;
@useResult
$Res call({
 List<SealedBox>? boxes
});




}
/// @nodoc
class _$VaultRequestCreateCopyWithImpl<$Res>
    implements $VaultRequestCreateCopyWith<$Res> {
  _$VaultRequestCreateCopyWithImpl(this._self, this._then);

  final VaultRequestCreate _self;
  final $Res Function(VaultRequestCreate) _then;

/// Create a copy of VaultRequestCreate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? boxes = freezed,}) {
  return _then(_self.copyWith(
boxes: freezed == boxes ? _self.boxes : boxes // ignore: cast_nullable_to_non_nullable
as List<SealedBox>?,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultRequestCreate].
extension VaultRequestCreatePatterns on VaultRequestCreate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultRequestCreate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultRequestCreate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultRequestCreate value)  $default,){
final _that = this;
switch (_that) {
case _VaultRequestCreate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultRequestCreate value)?  $default,){
final _that = this;
switch (_that) {
case _VaultRequestCreate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SealedBox>? boxes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultRequestCreate() when $default != null:
return $default(_that.boxes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SealedBox>? boxes)  $default,) {final _that = this;
switch (_that) {
case _VaultRequestCreate():
return $default(_that.boxes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SealedBox>? boxes)?  $default,) {final _that = this;
switch (_that) {
case _VaultRequestCreate() when $default != null:
return $default(_that.boxes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultRequestCreate implements VaultRequestCreate {
  const _VaultRequestCreate({final  List<SealedBox>? boxes}): _boxes = boxes;
  factory _VaultRequestCreate.fromJson(Map<String, dynamic> json) => _$VaultRequestCreateFromJson(json);

/// The typed address sealed to each device (purpose `address`); at most 1 KB each.
 final  List<SealedBox>? _boxes;
/// The typed address sealed to each device (purpose `address`); at most 1 KB each.
@override List<SealedBox>? get boxes {
  final value = _boxes;
  if (value == null) return null;
  if (_boxes is EqualUnmodifiableListView) return _boxes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of VaultRequestCreate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultRequestCreateCopyWith<_VaultRequestCreate> get copyWith => __$VaultRequestCreateCopyWithImpl<_VaultRequestCreate>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultRequestCreateToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultRequestCreate&&const DeepCollectionEquality().equals(other._boxes, _boxes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_boxes));

@override
String toString() {
  return 'VaultRequestCreate(boxes: $boxes)';
}


}

/// @nodoc
abstract mixin class _$VaultRequestCreateCopyWith<$Res> implements $VaultRequestCreateCopyWith<$Res> {
  factory _$VaultRequestCreateCopyWith(_VaultRequestCreate value, $Res Function(_VaultRequestCreate) _then) = __$VaultRequestCreateCopyWithImpl;
@override @useResult
$Res call({
 List<SealedBox>? boxes
});




}
/// @nodoc
class __$VaultRequestCreateCopyWithImpl<$Res>
    implements _$VaultRequestCreateCopyWith<$Res> {
  __$VaultRequestCreateCopyWithImpl(this._self, this._then);

  final _VaultRequestCreate _self;
  final $Res Function(_VaultRequestCreate) _then;

/// Create a copy of VaultRequestCreate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? boxes = freezed,}) {
  return _then(_VaultRequestCreate(
boxes: freezed == boxes ? _self._boxes : boxes // ignore: cast_nullable_to_non_nullable
as List<SealedBox>?,
  ));
}


}

// dart format on
