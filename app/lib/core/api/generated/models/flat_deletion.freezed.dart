// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flat_deletion.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FlatDeletion {

/// Member id of the member who asked.
@JsonKey(name: 'requested_by') String get requestedBy;/// The request lapses at this time unless someone confirms it.
@JsonKey(name: 'expires_at') DateTime get expiresAt;
/// Create a copy of FlatDeletion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlatDeletionCopyWith<FlatDeletion> get copyWith => _$FlatDeletionCopyWithImpl<FlatDeletion>(this as FlatDeletion, _$identity);

  /// Serializes this FlatDeletion to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlatDeletion&&(identical(other.requestedBy, requestedBy) || other.requestedBy == requestedBy)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestedBy,expiresAt);

@override
String toString() {
  return 'FlatDeletion(requestedBy: $requestedBy, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class $FlatDeletionCopyWith<$Res>  {
  factory $FlatDeletionCopyWith(FlatDeletion value, $Res Function(FlatDeletion) _then) = _$FlatDeletionCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'requested_by') String requestedBy,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class _$FlatDeletionCopyWithImpl<$Res>
    implements $FlatDeletionCopyWith<$Res> {
  _$FlatDeletionCopyWithImpl(this._self, this._then);

  final FlatDeletion _self;
  final $Res Function(FlatDeletion) _then;

/// Create a copy of FlatDeletion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestedBy = null,Object? expiresAt = null,}) {
  return _then(_self.copyWith(
requestedBy: null == requestedBy ? _self.requestedBy : requestedBy // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [FlatDeletion].
extension FlatDeletionPatterns on FlatDeletion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlatDeletion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlatDeletion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlatDeletion value)  $default,){
final _that = this;
switch (_that) {
case _FlatDeletion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlatDeletion value)?  $default,){
final _that = this;
switch (_that) {
case _FlatDeletion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'requested_by')  String requestedBy, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlatDeletion() when $default != null:
return $default(_that.requestedBy,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'requested_by')  String requestedBy, @JsonKey(name: 'expires_at')  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _FlatDeletion():
return $default(_that.requestedBy,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'requested_by')  String requestedBy, @JsonKey(name: 'expires_at')  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _FlatDeletion() when $default != null:
return $default(_that.requestedBy,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FlatDeletion implements FlatDeletion {
  const _FlatDeletion({@JsonKey(name: 'requested_by') required this.requestedBy, @JsonKey(name: 'expires_at') required this.expiresAt});
  factory _FlatDeletion.fromJson(Map<String, dynamic> json) => _$FlatDeletionFromJson(json);

/// Member id of the member who asked.
@override@JsonKey(name: 'requested_by') final  String requestedBy;
/// The request lapses at this time unless someone confirms it.
@override@JsonKey(name: 'expires_at') final  DateTime expiresAt;

/// Create a copy of FlatDeletion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlatDeletionCopyWith<_FlatDeletion> get copyWith => __$FlatDeletionCopyWithImpl<_FlatDeletion>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlatDeletionToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlatDeletion&&(identical(other.requestedBy, requestedBy) || other.requestedBy == requestedBy)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,requestedBy,expiresAt);

@override
String toString() {
  return 'FlatDeletion(requestedBy: $requestedBy, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$FlatDeletionCopyWith<$Res> implements $FlatDeletionCopyWith<$Res> {
  factory _$FlatDeletionCopyWith(_FlatDeletion value, $Res Function(_FlatDeletion) _then) = __$FlatDeletionCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'requested_by') String requestedBy,@JsonKey(name: 'expires_at') DateTime expiresAt
});




}
/// @nodoc
class __$FlatDeletionCopyWithImpl<$Res>
    implements _$FlatDeletionCopyWith<$Res> {
  __$FlatDeletionCopyWithImpl(this._self, this._then);

  final _FlatDeletion _self;
  final $Res Function(_FlatDeletion) _then;

/// Create a copy of FlatDeletion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestedBy = null,Object? expiresAt = null,}) {
  return _then(_FlatDeletion(
requestedBy: null == requestedBy ? _self.requestedBy : requestedBy // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
