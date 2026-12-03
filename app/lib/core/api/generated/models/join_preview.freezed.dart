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

@JsonKey(name: 'flat_name') String get flatName;/// Flatmates added by name who haven't joined yet, by name.
@JsonKey(name: 'open_members') List<OpenMember> get openMembers;
/// Create a copy of JoinPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinPreviewCopyWith<JoinPreview> get copyWith => _$JoinPreviewCopyWithImpl<JoinPreview>(this as JoinPreview, _$identity);

  /// Serializes this JoinPreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinPreview&&(identical(other.flatName, flatName) || other.flatName == flatName)&&const DeepCollectionEquality().equals(other.openMembers, openMembers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flatName,const DeepCollectionEquality().hash(openMembers));

@override
String toString() {
  return 'JoinPreview(flatName: $flatName, openMembers: $openMembers)';
}


}

/// @nodoc
abstract mixin class $JoinPreviewCopyWith<$Res>  {
  factory $JoinPreviewCopyWith(JoinPreview value, $Res Function(JoinPreview) _then) = _$JoinPreviewCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'flat_name') String flatName,@JsonKey(name: 'open_members') List<OpenMember> openMembers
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
@pragma('vm:prefer-inline') @override $Res call({Object? flatName = null,Object? openMembers = null,}) {
  return _then(_self.copyWith(
flatName: null == flatName ? _self.flatName : flatName // ignore: cast_nullable_to_non_nullable
as String,openMembers: null == openMembers ? _self.openMembers : openMembers // ignore: cast_nullable_to_non_nullable
as List<OpenMember>,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'flat_name')  String flatName, @JsonKey(name: 'open_members')  List<OpenMember> openMembers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
return $default(_that.flatName,_that.openMembers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'flat_name')  String flatName, @JsonKey(name: 'open_members')  List<OpenMember> openMembers)  $default,) {final _that = this;
switch (_that) {
case _JoinPreview():
return $default(_that.flatName,_that.openMembers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'flat_name')  String flatName, @JsonKey(name: 'open_members')  List<OpenMember> openMembers)?  $default,) {final _that = this;
switch (_that) {
case _JoinPreview() when $default != null:
return $default(_that.flatName,_that.openMembers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinPreview implements JoinPreview {
  const _JoinPreview({@JsonKey(name: 'flat_name') required this.flatName, @JsonKey(name: 'open_members') required final  List<OpenMember> openMembers}): _openMembers = openMembers;
  factory _JoinPreview.fromJson(Map<String, dynamic> json) => _$JoinPreviewFromJson(json);

@override@JsonKey(name: 'flat_name') final  String flatName;
/// Flatmates added by name who haven't joined yet, by name.
 final  List<OpenMember> _openMembers;
/// Flatmates added by name who haven't joined yet, by name.
@override@JsonKey(name: 'open_members') List<OpenMember> get openMembers {
  if (_openMembers is EqualUnmodifiableListView) return _openMembers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_openMembers);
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
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinPreview&&(identical(other.flatName, flatName) || other.flatName == flatName)&&const DeepCollectionEquality().equals(other._openMembers, _openMembers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,flatName,const DeepCollectionEquality().hash(_openMembers));

@override
String toString() {
  return 'JoinPreview(flatName: $flatName, openMembers: $openMembers)';
}


}

/// @nodoc
abstract mixin class _$JoinPreviewCopyWith<$Res> implements $JoinPreviewCopyWith<$Res> {
  factory _$JoinPreviewCopyWith(_JoinPreview value, $Res Function(_JoinPreview) _then) = __$JoinPreviewCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'flat_name') String flatName,@JsonKey(name: 'open_members') List<OpenMember> openMembers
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
@override @pragma('vm:prefer-inline') $Res call({Object? flatName = null,Object? openMembers = null,}) {
  return _then(_JoinPreview(
flatName: null == flatName ? _self.flatName : flatName // ignore: cast_nullable_to_non_nullable
as String,openMembers: null == openMembers ? _self._openMembers : openMembers // ignore: cast_nullable_to_non_nullable
as List<OpenMember>,
  ));
}


}

// dart format on
