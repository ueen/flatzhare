// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_request_created.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultRequestCreated {

 String get id;@JsonKey(name: 'expires_at') DateTime get expiresAt;
/// Create a copy of VaultRequestCreated
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultRequestCreatedCopyWith<VaultRequestCreated> get copyWith => _$VaultRequestCreatedCopyWithImpl<VaultRequestCreated>(this as VaultRequestCreated, _$identity);

  /// Serializes this VaultRequestCreated to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultRequestCreated&&(identical(other.id, id) || other.id == id)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,expiresAt);

@override
String toString() {
  return 'VaultRequestCreated(id: $id, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class $VaultRequestCreatedCopyWith<$Res>  {
  factory $VaultRequestCreatedCopyWith(VaultRequestCreated value, $Res Function(VaultRequestCreated) _then) = _$VaultRequestCreatedCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class _$VaultRequestCreatedCopyWithImpl<$Res>
    implements $VaultRequestCreatedCopyWith<$Res> {
  _$VaultRequestCreatedCopyWithImpl(this._self, this._then);

  final VaultRequestCreated _self;
  final $Res Function(VaultRequestCreated) _then;

/// Create a copy of VaultRequestCreated
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? expiresAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultRequestCreated].
extension VaultRequestCreatedPatterns on VaultRequestCreated {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultRequestCreated value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultRequestCreated() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultRequestCreated value)  $default,){
final _that = this;
switch (_that) {
case _VaultRequestCreated():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultRequestCreated value)?  $default,){
final _that = this;
switch (_that) {
case _VaultRequestCreated() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultRequestCreated() when $default != null:
return $default(_that.id,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'expires_at')  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _VaultRequestCreated():
return $default(_that.id,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _VaultRequestCreated() when $default != null:
return $default(_that.id,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultRequestCreated implements VaultRequestCreated {
  const _VaultRequestCreated({required this.id, @JsonKey(name: 'expires_at') required this.expiresAt});
  factory _VaultRequestCreated.fromJson(Map<String, dynamic> json) => _$VaultRequestCreatedFromJson(json);

@override final  String id;
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;

/// Create a copy of VaultRequestCreated
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultRequestCreatedCopyWith<_VaultRequestCreated> get copyWith => __$VaultRequestCreatedCopyWithImpl<_VaultRequestCreated>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultRequestCreatedToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultRequestCreated&&(identical(other.id, id) || other.id == id)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,expiresAt);

@override
String toString() {
  return 'VaultRequestCreated(id: $id, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$VaultRequestCreatedCopyWith<$Res> implements $VaultRequestCreatedCopyWith<$Res> {
  factory _$VaultRequestCreatedCopyWith(_VaultRequestCreated value, $Res Function(_VaultRequestCreated) _then) = __$VaultRequestCreatedCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class __$VaultRequestCreatedCopyWithImpl<$Res>
    implements _$VaultRequestCreatedCopyWith<$Res> {
  __$VaultRequestCreatedCopyWithImpl(this._self, this._then);

  final _VaultRequestCreated _self;
  final $Res Function(_VaultRequestCreated) _then;

/// Create a copy of VaultRequestCreated
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? expiresAt = null,}) {
  return _then(_VaultRequestCreated(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
