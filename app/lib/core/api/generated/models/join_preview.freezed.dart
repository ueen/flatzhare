// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_preview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinPreview {

@JsonKey(name: 'flat_name') String get flatName;/// The flat's members, by name.
 List<JoinMember> get members;
/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinPreviewCopyWith<JoinPreview> get copyWith => _$JoinPreviewCopyWithImpl<JoinPreview>(this as JoinPreview, _$identity);

  /// Serializes this JoinPreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinPreview&&(identical(other.flatName, flatName) || other.flatName == flatName)&&const DeepCollectionEquality().equals(other.members, members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flatName,const DeepCollectionEquality().hash(members));

@override
String toString() {
  return 'JoinPreview(flatName: $flatName, members: $members)';
}


}

/// @nodoc
abstract mixin class $JoinPreviewCopyWith<$Res>  {
  factory $JoinPreviewCopyWith(JoinPreview value, $Res Function(JoinPreview) _then) = _$JoinPreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'flat_name') String flatName, List<JoinMember> members
});




}
/// @nodoc
class _$JoinPreviewCopyWithImpl<$Res>
    implements $JoinPreviewCopyWith<$Res> {
  _$JoinPreviewCopyWithImpl(this._self, this._then);

  final JoinPreview _self;
  final $Res Function(JoinPreview) _then;

/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? flatName = null,Object? members = null,}) {
  return _then(_self.copyWith(
flatName: null == flatName ? _self.flatName : flatName // ignore: cast_nullable_to_non_nullable
as String,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<JoinMember>,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinPreview].
extension JoinPreviewPatterns on JoinPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinPreview value)  $default,){
final _that = this;
switch (_that) {
case _JoinPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinPreview value)?  $default,){
final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'flat_name')  String flatName,  List<JoinMember> members)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
return $default(_that.flatName,_that.members);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'flat_name')  String flatName,  List<JoinMember> members)  $default,) {final _that = this;
switch (_that) {
case _JoinPreview():
return $default(_that.flatName,_that.members);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'flat_name')  String flatName,  List<JoinMember> members)?  $default,) {final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
return $default(_that.flatName,_that.members);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinPreview implements JoinPreview {
  const _JoinPreview({@JsonKey(name: 'flat_name') required this.flatName, required final  List<JoinMember> members}): _members = members;
  factory _JoinPreview.fromJson(Map<String, dynamic> json) => _$JoinPreviewFromJson(json);

@override@JsonKey(name: 'flat_name') final  String flatName;
/// The flat's members, by name.
 final  List<JoinMember> _members;
/// The flat's members, by name.
@override List<JoinMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}


/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinPreviewCopyWith<_JoinPreview> get copyWith => __$JoinPreviewCopyWithImpl<_JoinPreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JoinPreviewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinPreview&&(identical(other.flatName, flatName) || other.flatName == flatName)&&const DeepCollectionEquality().equals(other._members, _members));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flatName,const DeepCollectionEquality().hash(_members));

@override
String toString() {
  return 'JoinPreview(flatName: $flatName, members: $members)';
}


}

/// @nodoc
abstract mixin class _$JoinPreviewCopyWith<$Res> implements $JoinPreviewCopyWith<$Res> {
  factory _$JoinPreviewCopyWith(_JoinPreview value, $Res Function(_JoinPreview) _then) = __$JoinPreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'flat_name') String flatName, List<JoinMember> members
});




}
/// @nodoc
class __$JoinPreviewCopyWithImpl<$Res>
    implements _$JoinPreviewCopyWith<$Res> {
  __$JoinPreviewCopyWithImpl(this._self, this._then);

  final _JoinPreview _self;
  final $Res Function(_JoinPreview) _then;

/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? flatName = null,Object? members = null,}) {
  return _then(_JoinPreview(
flatName: null == flatName ? _self.flatName : flatName // ignore: cast_nullable_to_non_nullable
as String,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<JoinMember>,
  ));
}


}

// dart format on
