// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'changes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Changes {

/// Pass as `since` next time.
 int get cursor; List<ChangeScope> get changed;
/// Create a copy of Changes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangesCopyWith<Changes> get copyWith => _$ChangesCopyWithImpl<Changes>(this as Changes, _$identity);

  /// Serializes this Changes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Changes&&(identical(other.cursor, cursor) || other.cursor == cursor)&&const DeepCollectionEquality().equals(other.changed, changed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cursor,const DeepCollectionEquality().hash(changed));

@override
String toString() {
  return 'Changes(cursor: $cursor, changed: $changed)';
}


}

/// @nodoc
abstract mixin class $ChangesCopyWith<$Res>  {
  factory $ChangesCopyWith(Changes value, $Res Function(Changes) _then) = _$ChangesCopyWithImpl;
@useResult
$Res call({
 int cursor, List<ChangeScope> changed
});




}
/// @nodoc
class _$ChangesCopyWithImpl<$Res>
    implements $ChangesCopyWith<$Res> {
  _$ChangesCopyWithImpl(this._self, this._then);

  final Changes _self;
  final $Res Function(Changes) _then;

/// Create a copy of Changes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? cursor = null,Object? changed = null,}) {
  return _then(_self.copyWith(
cursor: null == cursor ? _self.cursor : cursor // ignore: cast_nullable_to_non_nullable
as int,changed: null == changed ? _self.changed : changed // ignore: cast_nullable_to_non_nullable
as List<ChangeScope>,
  ));
}

}


/// Adds pattern-matching-related methods to [Changes].
extension ChangesPatterns on Changes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Changes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Changes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Changes value)  $default,){
final _that = this;
switch (_that) {
case _Changes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Changes value)?  $default,){
final _that = this;
switch (_that) {
case _Changes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int cursor,  List<ChangeScope> changed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Changes() when $default != null:
return $default(_that.cursor,_that.changed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int cursor,  List<ChangeScope> changed)  $default,) {final _that = this;
switch (_that) {
case _Changes():
return $default(_that.cursor,_that.changed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int cursor,  List<ChangeScope> changed)?  $default,) {final _that = this;
switch (_that) {
case _Changes() when $default != null:
return $default(_that.cursor,_that.changed);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Changes implements Changes {
  const _Changes({required this.cursor, required final  List<ChangeScope> changed}): _changed = changed;
  factory _Changes.fromJson(Map<String, dynamic> json) => _$ChangesFromJson(json);

/// Pass as `since` next time.
@override final  int cursor;
 final  List<ChangeScope> _changed;
@override List<ChangeScope> get changed {
  if (_changed is EqualUnmodifiableListView) return _changed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_changed);
}


/// Create a copy of Changes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangesCopyWith<_Changes> get copyWith => __$ChangesCopyWithImpl<_Changes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChangesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Changes&&(identical(other.cursor, cursor) || other.cursor == cursor)&&const DeepCollectionEquality().equals(other._changed, _changed));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,cursor,const DeepCollectionEquality().hash(_changed));

@override
String toString() {
  return 'Changes(cursor: $cursor, changed: $changed)';
}


}

/// @nodoc
abstract mixin class _$ChangesCopyWith<$Res> implements $ChangesCopyWith<$Res> {
  factory _$ChangesCopyWith(_Changes value, $Res Function(_Changes) _then) = __$ChangesCopyWithImpl;
@override @useResult
$Res call({
 int cursor, List<ChangeScope> changed
});




}
/// @nodoc
class __$ChangesCopyWithImpl<$Res>
    implements _$ChangesCopyWith<$Res> {
  __$ChangesCopyWithImpl(this._self, this._then);

  final _Changes _self;
  final $Res Function(_Changes) _then;

/// Create a copy of Changes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? cursor = null,Object? changed = null,}) {
  return _then(_Changes(
cursor: null == cursor ? _self.cursor : cursor // ignore: cast_nullable_to_non_nullable
as int,changed: null == changed ? _self._changed : changed // ignore: cast_nullable_to_non_nullable
as List<ChangeScope>,
  ));
}


}

// dart format on
