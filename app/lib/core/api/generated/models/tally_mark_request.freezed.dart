// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tally_mark_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TallyMarkRequest {

/// Who did it; default the caller.
@JsonKey(name: 'member_id') String? get memberId;
/// Create a copy of TallyMarkRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TallyMarkRequestCopyWith<TallyMarkRequest> get copyWith => _$TallyMarkRequestCopyWithImpl<TallyMarkRequest>(this as TallyMarkRequest, _$identity);

  /// Serializes this TallyMarkRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TallyMarkRequest&&(identical(other.memberId, memberId) || other.memberId == memberId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId);

@override
String toString() {
  return 'TallyMarkRequest(memberId: $memberId)';
}


}

/// @nodoc
abstract mixin class $TallyMarkRequestCopyWith<$Res>  {
  factory $TallyMarkRequestCopyWith(TallyMarkRequest value, $Res Function(TallyMarkRequest) _then) = _$TallyMarkRequestCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'member_id') String? memberId
});




}
/// @nodoc
class _$TallyMarkRequestCopyWithImpl<$Res>
    implements $TallyMarkRequestCopyWith<$Res> {
  _$TallyMarkRequestCopyWithImpl(this._self, this._then);

  final TallyMarkRequest _self;
  final $Res Function(TallyMarkRequest) _then;

/// Create a copy of TallyMarkRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = freezed,}) {
  return _then(_self.copyWith(
memberId: freezed == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TallyMarkRequest].
extension TallyMarkRequestPatterns on TallyMarkRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TallyMarkRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TallyMarkRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TallyMarkRequest value)  $default,){
final _that = this;
switch (_that) {
case _TallyMarkRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TallyMarkRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TallyMarkRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String? memberId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TallyMarkRequest() when $default != null:
return $default(_that.memberId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String? memberId)  $default,) {final _that = this;
switch (_that) {
case _TallyMarkRequest():
return $default(_that.memberId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'member_id')  String? memberId)?  $default,) {final _that = this;
switch (_that) {
case _TallyMarkRequest() when $default != null:
return $default(_that.memberId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TallyMarkRequest implements TallyMarkRequest {
  const _TallyMarkRequest({@JsonKey(name: 'member_id') this.memberId});
  factory _TallyMarkRequest.fromJson(Map<String, dynamic> json) => _$TallyMarkRequestFromJson(json);

/// Who did it; default the caller.
@override@JsonKey(name: 'member_id') final  String? memberId;

/// Create a copy of TallyMarkRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TallyMarkRequestCopyWith<_TallyMarkRequest> get copyWith => __$TallyMarkRequestCopyWithImpl<_TallyMarkRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TallyMarkRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TallyMarkRequest&&(identical(other.memberId, memberId) || other.memberId == memberId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId);

@override
String toString() {
  return 'TallyMarkRequest(memberId: $memberId)';
}


}

/// @nodoc
abstract mixin class _$TallyMarkRequestCopyWith<$Res> implements $TallyMarkRequestCopyWith<$Res> {
  factory _$TallyMarkRequestCopyWith(_TallyMarkRequest value, $Res Function(_TallyMarkRequest) _then) = __$TallyMarkRequestCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'member_id') String? memberId
});




}
/// @nodoc
class __$TallyMarkRequestCopyWithImpl<$Res>
    implements _$TallyMarkRequestCopyWith<$Res> {
  __$TallyMarkRequestCopyWithImpl(this._self, this._then);

  final _TallyMarkRequest _self;
  final $Res Function(_TallyMarkRequest) _then;

/// Create a copy of TallyMarkRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = freezed,}) {
  return _then(_TallyMarkRequest(
memberId: freezed == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
