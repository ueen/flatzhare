// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flat.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Flat {

 String get id;/// Display name chosen by the members (shown on top of every screen). The server stores it.
/// in plain text, so it should not be the street address: the address is the secret that.
/// protects the flat info (vault).
///
 String get name;/// Counts invitation code changes. The server never knows the code itself; members' devices.
/// remember it with this number, and a different number means the remembered code is out.
/// of date. 0 means the flat has no code yet (flats from before codes were made on the device).
///
@JsonKey(name: 'code_rev') int get codeRev;/// An open request to delete the flat, or null.
 FlatDeletion? get deletion;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt; int get version;
/// Create a copy of Flat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlatCopyWith<Flat> get copyWith => _$FlatCopyWithImpl<Flat>(this as Flat, _$identity);

  /// Serializes this Flat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Flat&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.codeRev, codeRev) || other.codeRev == codeRev)&&(identical(other.deletion, deletion) || other.deletion == deletion)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,codeRev,deletion,createdAt,updatedAt,version);

@override
String toString() {
  return 'Flat(id: $id, name: $name, codeRev: $codeRev, deletion: $deletion, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class $FlatCopyWith<$Res>  {
  factory $FlatCopyWith(Flat value, $Res Function(Flat) _then) = _$FlatCopyWithImpl;
@useResult
$Res call({
 String id, String name,@JsonKey(name: 'code_rev') int codeRev, FlatDeletion? deletion,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});


$FlatDeletionCopyWith<$Res>? get deletion;

}
/// @nodoc
class _$FlatCopyWithImpl<$Res>
    implements $FlatCopyWith<$Res> {
  _$FlatCopyWithImpl(this._self, this._then);

  final Flat _self;
  final $Res Function(Flat) _then;

/// Create a copy of Flat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? codeRev = null,Object? deletion = freezed,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,codeRev: null == codeRev ? _self.codeRev : codeRev // ignore: cast_nullable_to_non_nullable
as int,deletion: freezed == deletion ? _self.deletion : deletion // ignore: cast_nullable_to_non_nullable
as FlatDeletion?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Flat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FlatDeletionCopyWith<$Res>? get deletion {
    if (_self.deletion == null) {
    return null;
  }

  return $FlatDeletionCopyWith<$Res>(_self.deletion!, (value) {
    return _then(_self.copyWith(deletion: value));
  });
}
}


/// Adds pattern-matching-related methods to [Flat].
extension FlatPatterns on Flat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Flat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Flat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Flat value)  $default,){
final _that = this;
switch (_that) {
case _Flat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Flat value)?  $default,){
final _that = this;
switch (_that) {
case _Flat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(name: 'code_rev')  int codeRev,  FlatDeletion? deletion, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Flat() when $default != null:
return $default(_that.id,_that.name,_that.codeRev,_that.deletion,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name, @JsonKey(name: 'code_rev')  int codeRev,  FlatDeletion? deletion, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)  $default,) {final _that = this;
switch (_that) {
case _Flat():
return $default(_that.id,_that.name,_that.codeRev,_that.deletion,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name, @JsonKey(name: 'code_rev')  int codeRev,  FlatDeletion? deletion, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,) {final _that = this;
switch (_that) {
case _Flat() when $default != null:
return $default(_that.id,_that.name,_that.codeRev,_that.deletion,_that.createdAt,_that.updatedAt,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Flat implements Flat {
  const _Flat({required this.id, required this.name, @JsonKey(name: 'code_rev') required this.codeRev, required this.deletion, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version});
  factory _Flat.fromJson(Map<String, dynamic> json) => _$FlatFromJson(json);

@override final  String id;
/// Display name chosen by the members (shown on top of every screen). The server stores it.
/// in plain text, so it should not be the street address: the address is the secret that.
/// protects the flat info (vault).
///
@override final  String name;
/// Counts invitation code changes. The server never knows the code itself; members' devices.
/// remember it with this number, and a different number means the remembered code is out.
/// of date. 0 means the flat has no code yet (flats from before codes were made on the device).
///
@override@JsonKey(name: 'code_rev') final  int codeRev;
/// An open request to delete the flat, or null.
@override final  FlatDeletion? deletion;
@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override final  int version;

/// Create a copy of Flat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlatCopyWith<_Flat> get copyWith => __$FlatCopyWithImpl<_Flat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlatToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Flat&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.codeRev, codeRev) || other.codeRev == codeRev)&&(identical(other.deletion, deletion) || other.deletion == deletion)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,codeRev,deletion,createdAt,updatedAt,version);

@override
String toString() {
  return 'Flat(id: $id, name: $name, codeRev: $codeRev, deletion: $deletion, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class _$FlatCopyWith<$Res> implements $FlatCopyWith<$Res> {
  factory _$FlatCopyWith(_Flat value, $Res Function(_Flat) _then) = __$FlatCopyWithImpl;
@override @useResult
$Res call({
 String id, String name,@JsonKey(name: 'code_rev') int codeRev, FlatDeletion? deletion,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});


@override $FlatDeletionCopyWith<$Res>? get deletion;

}
/// @nodoc
class __$FlatCopyWithImpl<$Res>
    implements _$FlatCopyWith<$Res> {
  __$FlatCopyWithImpl(this._self, this._then);

  final _Flat _self;
  final $Res Function(_Flat) _then;

/// Create a copy of Flat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? codeRev = null,Object? deletion = freezed,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_Flat(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,codeRev: null == codeRev ? _self.codeRev : codeRev // ignore: cast_nullable_to_non_nullable
as int,deletion: freezed == deletion ? _self.deletion : deletion // ignore: cast_nullable_to_non_nullable
as FlatDeletion?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Flat
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FlatDeletionCopyWith<$Res>? get deletion {
    if (_self.deletion == null) {
    return null;
  }

  return $FlatDeletionCopyWith<$Res>(_self.deletion!, (value) {
    return _then(_self.copyWith(deletion: value));
  });
}
}

// dart format on
