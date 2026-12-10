// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupMember {

 String get id; String get name;/// A former member, kept because an expense, settlement or to-do refers to them.
 bool get left;
/// Create a copy of BackupMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupMemberCopyWith<BackupMember> get copyWith => _$BackupMemberCopyWithImpl<BackupMember>(this as BackupMember, _$identity);

  /// Serializes this BackupMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupMember&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.left, left) || other.left == left));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,left);

@override
String toString() {
  return 'BackupMember(id: $id, name: $name, left: $left)';
}


}

/// @nodoc
abstract mixin class $BackupMemberCopyWith<$Res>  {
  factory $BackupMemberCopyWith(BackupMember value, $Res Function(BackupMember) _then) = _$BackupMemberCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool left
});




}
/// @nodoc
class _$BackupMemberCopyWithImpl<$Res>
    implements $BackupMemberCopyWith<$Res> {
  _$BackupMemberCopyWithImpl(this._self, this._then);

  final BackupMember _self;
  final $Res Function(BackupMember) _then;

/// Create a copy of BackupMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? left = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupMember].
extension BackupMemberPatterns on BackupMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupMember value)  $default,){
final _that = this;
switch (_that) {
case _BackupMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupMember value)?  $default,){
final _that = this;
switch (_that) {
case _BackupMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool left)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupMember() when $default != null:
return $default(_that.id,_that.name,_that.left);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool left)  $default,) {final _that = this;
switch (_that) {
case _BackupMember():
return $default(_that.id,_that.name,_that.left);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool left)?  $default,) {final _that = this;
switch (_that) {
case _BackupMember() when $default != null:
return $default(_that.id,_that.name,_that.left);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupMember implements BackupMember {
  const _BackupMember({required this.id, required this.name, this.left = false});
  factory _BackupMember.fromJson(Map<String, dynamic> json) => _$BackupMemberFromJson(json);

@override final  String id;
@override final  String name;
/// A former member, kept because an expense, settlement or to-do refers to them.
@override@JsonKey() final  bool left;

/// Create a copy of BackupMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupMemberCopyWith<_BackupMember> get copyWith => __$BackupMemberCopyWithImpl<_BackupMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupMemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupMember&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.left, left) || other.left == left));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,left);

@override
String toString() {
  return 'BackupMember(id: $id, name: $name, left: $left)';
}


}

/// @nodoc
abstract mixin class _$BackupMemberCopyWith<$Res> implements $BackupMemberCopyWith<$Res> {
  factory _$BackupMemberCopyWith(_BackupMember value, $Res Function(_BackupMember) _then) = __$BackupMemberCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool left
});




}
/// @nodoc
class __$BackupMemberCopyWithImpl<$Res>
    implements _$BackupMemberCopyWith<$Res> {
  __$BackupMemberCopyWithImpl(this._self, this._then);

  final _BackupMember _self;
  final $Res Function(_BackupMember) _then;

/// Create a copy of BackupMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? left = null,}) {
  return _then(_BackupMember(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,left: null == left ? _self.left : left // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
