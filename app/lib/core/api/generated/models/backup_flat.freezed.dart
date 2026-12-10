// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_flat.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupFlat {

 String? get name;
/// Create a copy of BackupFlat
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupFlatCopyWith<BackupFlat> get copyWith => _$BackupFlatCopyWithImpl<BackupFlat>(this as BackupFlat, _$identity);

  /// Serializes this BackupFlat to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupFlat&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name);

@override
String toString() {
  return 'BackupFlat(name: $name)';
}


}

/// @nodoc
abstract mixin class $BackupFlatCopyWith<$Res>  {
  factory $BackupFlatCopyWith(BackupFlat value, $Res Function(BackupFlat) _then) = _$BackupFlatCopyWithImpl;
@useResult
$Res call({
 String? name
});




}
/// @nodoc
class _$BackupFlatCopyWithImpl<$Res>
    implements $BackupFlatCopyWith<$Res> {
  _$BackupFlatCopyWithImpl(this._self, this._then);

  final BackupFlat _self;
  final $Res Function(BackupFlat) _then;

/// Create a copy of BackupFlat
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = freezed,}) {
  return _then(_self.copyWith(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupFlat].
extension BackupFlatPatterns on BackupFlat {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupFlat value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupFlat() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupFlat value)  $default,){
final _that = this;
switch (_that) {
case _BackupFlat():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupFlat value)?  $default,){
final _that = this;
switch (_that) {
case _BackupFlat() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupFlat() when $default != null:
return $default(_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? name)  $default,) {final _that = this;
switch (_that) {
case _BackupFlat():
return $default(_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? name)?  $default,) {final _that = this;
switch (_that) {
case _BackupFlat() when $default != null:
return $default(_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupFlat implements BackupFlat {
  const _BackupFlat({this.name});
  factory _BackupFlat.fromJson(Map<String, dynamic> json) => _$BackupFlatFromJson(json);

@override final  String? name;

/// Create a copy of BackupFlat
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupFlatCopyWith<_BackupFlat> get copyWith => __$BackupFlatCopyWithImpl<_BackupFlat>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupFlatToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupFlat&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name);

@override
String toString() {
  return 'BackupFlat(name: $name)';
}


}

/// @nodoc
abstract mixin class _$BackupFlatCopyWith<$Res> implements $BackupFlatCopyWith<$Res> {
  factory _$BackupFlatCopyWith(_BackupFlat value, $Res Function(_BackupFlat) _then) = __$BackupFlatCopyWithImpl;
@override @useResult
$Res call({
 String? name
});




}
/// @nodoc
class __$BackupFlatCopyWithImpl<$Res>
    implements _$BackupFlatCopyWith<$Res> {
  __$BackupFlatCopyWithImpl(this._self, this._then);

  final _BackupFlat _self;
  final $Res Function(_BackupFlat) _then;

/// Create a copy of BackupFlat
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = freezed,}) {
  return _then(_BackupFlat(
name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
