// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'member.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Member {

 String get id; String get name; MemberStatus get status;@JsonKey(name: 'away_from') NullableDate get awayFrom;@JsonKey(name: 'away_until') NullableDate get awayUntil;/// False for a flatmate added by name who hasn't opened the invite yet.
 bool get joined;/// How many devices are signed in as this member.
 int get logins;/// When the member was added to the flat.
@JsonKey(name: 'joined_at') DateTime get joinedAt;@JsonKey(name: 'updated_at') DateTime get updatedAt; int get version;
/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MemberCopyWith<Member> get copyWith => _$MemberCopyWithImpl<Member>(this as Member, _$identity);

  /// Serializes this Member to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Member&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.awayFrom, awayFrom) || other.awayFrom == awayFrom)&&(identical(other.awayUntil, awayUntil) || other.awayUntil == awayUntil)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.logins, logins) || other.logins == logins)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,awayFrom,awayUntil,joined,logins,joinedAt,updatedAt,version);

@override
String toString() {
  return 'Member(id: $id, name: $name, status: $status, awayFrom: $awayFrom, awayUntil: $awayUntil, joined: $joined, logins: $logins, joinedAt: $joinedAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class $MemberCopyWith<$Res>  {
  factory $MemberCopyWith(Member value, $Res Function(Member) _then) = _$MemberCopyWithImpl;
@useResult
$Res call({
 String id, String name, MemberStatus status,@JsonKey(name: 'away_from') NullableDate awayFrom,@JsonKey(name: 'away_until') NullableDate awayUntil, bool joined, int logins,@JsonKey(name: 'joined_at') DateTime joinedAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class _$MemberCopyWithImpl<$Res>
    implements $MemberCopyWith<$Res> {
  _$MemberCopyWithImpl(this._self, this._then);

  final Member _self;
  final $Res Function(Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? status = null,Object? awayFrom = freezed,Object? awayUntil = freezed,Object? joined = null,Object? logins = null,Object? joinedAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MemberStatus,awayFrom: freezed == awayFrom ? _self.awayFrom : awayFrom // ignore: cast_nullable_to_non_nullable
as NullableDate,awayUntil: freezed == awayUntil ? _self.awayUntil : awayUntil // ignore: cast_nullable_to_non_nullable
as NullableDate,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,logins: null == logins ? _self.logins : logins // ignore: cast_nullable_to_non_nullable
as int,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Member].
extension MemberPatterns on Member {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Member value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Member value)  $default,){
final _that = this;
switch (_that) {
case _Member():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Member value)?  $default,){
final _that = this;
switch (_that) {
case _Member() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  MemberStatus status, @JsonKey(name: 'away_from')  NullableDate awayFrom, @JsonKey(name: 'away_until')  NullableDate awayUntil,  bool joined,  int logins, @JsonKey(name: 'joined_at')  DateTime joinedAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.awayFrom,_that.awayUntil,_that.joined,_that.logins,_that.joinedAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  MemberStatus status, @JsonKey(name: 'away_from')  NullableDate awayFrom, @JsonKey(name: 'away_until')  NullableDate awayUntil,  bool joined,  int logins, @JsonKey(name: 'joined_at')  DateTime joinedAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)  $default,) {final _that = this;
switch (_that) {
case _Member():
return $default(_that.id,_that.name,_that.status,_that.awayFrom,_that.awayUntil,_that.joined,_that.logins,_that.joinedAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  MemberStatus status, @JsonKey(name: 'away_from')  NullableDate awayFrom, @JsonKey(name: 'away_until')  NullableDate awayUntil,  bool joined,  int logins, @JsonKey(name: 'joined_at')  DateTime joinedAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,) {final _that = this;
switch (_that) {
case _Member() when $default != null:
return $default(_that.id,_that.name,_that.status,_that.awayFrom,_that.awayUntil,_that.joined,_that.logins,_that.joinedAt,_that.updatedAt,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Member implements Member {
  const _Member({required this.id, required this.name, required this.status, @JsonKey(name: 'away_from') required this.awayFrom, @JsonKey(name: 'away_until') required this.awayUntil, required this.joined, required this.logins, @JsonKey(name: 'joined_at') required this.joinedAt, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version});
  factory _Member.fromJson(Map<String, dynamic> json) => _$MemberFromJson(json);

@override final  String id;
@override final  String name;
@override final  MemberStatus status;
@override@JsonKey(name: 'away_from') final  NullableDate awayFrom;
@override@JsonKey(name: 'away_until') final  NullableDate awayUntil;
/// False for a flatmate added by name who hasn't opened the invite yet.
@override final  bool joined;
/// How many devices are signed in as this member.
@override final  int logins;
/// When the member was added to the flat.
@override@JsonKey(name: 'joined_at') final  DateTime joinedAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override final  int version;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MemberCopyWith<_Member> get copyWith => __$MemberCopyWithImpl<_Member>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MemberToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Member&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.status, status) || other.status == status)&&(identical(other.awayFrom, awayFrom) || other.awayFrom == awayFrom)&&(identical(other.awayUntil, awayUntil) || other.awayUntil == awayUntil)&&(identical(other.joined, joined) || other.joined == joined)&&(identical(other.logins, logins) || other.logins == logins)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,status,awayFrom,awayUntil,joined,logins,joinedAt,updatedAt,version);

@override
String toString() {
  return 'Member(id: $id, name: $name, status: $status, awayFrom: $awayFrom, awayUntil: $awayUntil, joined: $joined, logins: $logins, joinedAt: $joinedAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class _$MemberCopyWith<$Res> implements $MemberCopyWith<$Res> {
  factory _$MemberCopyWith(_Member value, $Res Function(_Member) _then) = __$MemberCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, MemberStatus status,@JsonKey(name: 'away_from') NullableDate awayFrom,@JsonKey(name: 'away_until') NullableDate awayUntil, bool joined, int logins,@JsonKey(name: 'joined_at') DateTime joinedAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class __$MemberCopyWithImpl<$Res>
    implements _$MemberCopyWith<$Res> {
  __$MemberCopyWithImpl(this._self, this._then);

  final _Member _self;
  final $Res Function(_Member) _then;

/// Create a copy of Member
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? status = null,Object? awayFrom = freezed,Object? awayUntil = freezed,Object? joined = null,Object? logins = null,Object? joinedAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_Member(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MemberStatus,awayFrom: freezed == awayFrom ? _self.awayFrom : awayFrom // ignore: cast_nullable_to_non_nullable
as NullableDate,awayUntil: freezed == awayUntil ? _self.awayUntil : awayUntil // ignore: cast_nullable_to_non_nullable
as NullableDate,joined: null == joined ? _self.joined : joined // ignore: cast_nullable_to_non_nullable
as bool,logins: null == logins ? _self.logins : logins // ignore: cast_nullable_to_non_nullable
as int,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
