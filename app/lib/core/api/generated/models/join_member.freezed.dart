// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinMember {

 String get id; String get name;/// Already uses the app on a device (false = added by name only).
 bool get joined;
/// Create a copy of JoinMember
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinMemberCopyWith<JoinMember> get copyWith => _$JoinMemberCopyWithImpl<JoinMember>(this as JoinMember, _$identity);

  /// Serializes this JoinMember to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinMember&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.joined, joined) || other.joined == joined));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,joined);

@override
String toString() {
  return 'JoinMember(id: $id, name: $name, joined: $joined)';
}


}

/// @nodoc
abstract mixin class $JoinMemberCopyWith<$Res>  {
  factory $JoinMemberCopyWith(JoinMember value, $Res Function(JoinMember) _then) = _$JoinMemberCopyWithImpl;
@useResult
$Res call({
 String id, String name, bool joined
});




}
/// @nodoc
class _$JoinMemberCopyWithImpl<$Res>
    implements $JoinMemberCopyWith<$Res> {
  _$JoinMemberCopyWithImpl(this._self, this._then);

  final JoinMember _self;
  final $Res Function(JoinMember) _then;

/// Create a copy of JoinMember
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? joined = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinMember].
extension JoinMemberPatterns on JoinMember {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinMember value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinMember() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinMember value)  $default,){
final _that = this;
switch (_that) {
case _JoinMember():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinMember value)?  $default,){
final _that = this;
switch (_that) {
case _JoinMember() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  bool joined)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinMember() when $default != null:
return $default(_that.id,_that.name,_that.joined);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  bool joined)  $default,) {final _that = this;
switch (_that) {
case _JoinMember():
return $default(_that.id,_that.name,_that.joined);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  bool joined)?  $default,) {final _that = this;
switch (_that) {
case _JoinMember() when $default != null:
return $default(_that.id,_that.name,_that.joined);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinMember implements JoinMember {
  const _JoinMember({required this.id, required this.name, required this.joined});
  factory _JoinMember.fromJson(Map<String, dynamic> json) => _$JoinMemberFromJson(json);

@override final  String id;
@override final  String name;
/// Already uses the app on a device (false = added by name only).
@override final  bool joined;

/// Create a copy of JoinMember
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinMemberCopyWith<_JoinMember> get copyWith => __$JoinMemberCopyWithImpl<_JoinMember>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JoinMemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinMember&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.joined, joined) || other.joined == joined));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,joined);

@override
String toString() {
  return 'JoinMember(id: $id, name: $name, joined: $joined)';
}


}

/// @nodoc
abstract mixin class _$JoinMemberCopyWith<$Res> implements $JoinMemberCopyWith<$Res> {
  factory _$JoinMemberCopyWith(_JoinMember value, $Res Function(_JoinMember) _then) = __$JoinMemberCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, bool joined
});




}
/// @nodoc
class __$JoinMemberCopyWithImpl<$Res>
    implements _$JoinMemberCopyWith<$Res> {
  __$JoinMemberCopyWithImpl(this._self, this._then);

  final _JoinMember _self;
  final $Res Function(_JoinMember) _then;

/// Create a copy of JoinMember
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? joined = null,}) {
  return _then(_JoinMember(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
