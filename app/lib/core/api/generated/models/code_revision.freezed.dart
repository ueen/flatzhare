// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'code_revision.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CodeRevision {

@JsonKey(name: 'code_rev') int get codeRev;
/// Create a copy of CodeRevision
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CodeRevisionCopyWith<CodeRevision> get copyWith => _$CodeRevisionCopyWithImpl<CodeRevision>(this as CodeRevision, _$identity);

  /// Serializes this CodeRevision to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CodeRevision&&(identical(other.codeRev, codeRev) || other.codeRev == codeRev));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codeRev);

@override
String toString() {
  return 'CodeRevision(codeRev: $codeRev)';
}


}

/// @nodoc
abstract mixin class $CodeRevisionCopyWith<$Res>  {
  factory $CodeRevisionCopyWith(CodeRevision value, $Res Function(CodeRevision) _then) = _$CodeRevisionCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'code_rev') int codeRev
});




}
/// @nodoc
class _$CodeRevisionCopyWithImpl<$Res>
    implements $CodeRevisionCopyWith<$Res> {
  _$CodeRevisionCopyWithImpl(this._self, this._then);

  final CodeRevision _self;
  final $Res Function(CodeRevision) _then;

/// Create a copy of CodeRevision
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? codeRev = null,}) {
  return _then(_self.copyWith(
codeRev: null == codeRev ? _self.codeRev : codeRev // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CodeRevision].
extension CodeRevisionPatterns on CodeRevision {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CodeRevision value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CodeRevision() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CodeRevision value)  $default,){
final _that = this;
switch (_that) {
case _CodeRevision():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CodeRevision value)?  $default,){
final _that = this;
switch (_that) {
case _CodeRevision() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'code_rev')  int codeRev)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CodeRevision() when $default != null:
return $default(_that.codeRev);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'code_rev')  int codeRev)  $default,) {final _that = this;
switch (_that) {
case _CodeRevision():
return $default(_that.codeRev);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'code_rev')  int codeRev)?  $default,) {final _that = this;
switch (_that) {
case _CodeRevision() when $default != null:
return $default(_that.codeRev);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CodeRevision implements CodeRevision {
  const _CodeRevision({@JsonKey(name: 'code_rev') required this.codeRev});
  factory _CodeRevision.fromJson(Map<String, dynamic> json) => _$CodeRevisionFromJson(json);

@override@JsonKey(name: 'code_rev') final  int codeRev;

/// Create a copy of CodeRevision
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CodeRevisionCopyWith<_CodeRevision> get copyWith => __$CodeRevisionCopyWithImpl<_CodeRevision>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CodeRevisionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CodeRevision&&(identical(other.codeRev, codeRev) || other.codeRev == codeRev));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,codeRev);

@override
String toString() {
  return 'CodeRevision(codeRev: $codeRev)';
}


}

/// @nodoc
abstract mixin class _$CodeRevisionCopyWith<$Res> implements $CodeRevisionCopyWith<$Res> {
  factory _$CodeRevisionCopyWith(_CodeRevision value, $Res Function(_CodeRevision) _then) = __$CodeRevisionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'code_rev') int codeRev
});




}
/// @nodoc
class __$CodeRevisionCopyWithImpl<$Res>
    implements _$CodeRevisionCopyWith<$Res> {
  __$CodeRevisionCopyWithImpl(this._self, this._then);

  final _CodeRevision _self;
  final $Res Function(_CodeRevision) _then;

/// Create a copy of CodeRevision
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? codeRev = null,}) {
  return _then(_CodeRevision(
codeRev: null == codeRev ? _self.codeRev : codeRev // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
