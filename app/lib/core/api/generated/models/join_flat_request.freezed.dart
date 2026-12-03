// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'join_flat_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JoinFlatRequest {

/// 4 words; case and separators (space, hyphen, dot) don't matter.
 String get code;/// Join as this flatmate (one of JoinPreview.open_members).
@JsonKey(name: 'member_id') String? get memberId;/// Required without member_id.
@JsonKey(name: 'member_name') String? get memberName;
/// Create a copy of JoinFlatRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JoinFlatRequestCopyWith<JoinFlatRequest> get copyWith => _$JoinFlatRequestCopyWithImpl<JoinFlatRequest>(this as JoinFlatRequest, _$identity);

  /// Serializes this JoinFlatRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JoinFlatRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.memberName, memberName) || other.memberName == memberName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,memberId,memberName);

@override
String toString() {
  return 'JoinFlatRequest(code: $code, memberId: $memberId, memberName: $memberName)';
}


}

/// @nodoc
abstract mixin class $JoinFlatRequestCopyWith<$Res>  {
  factory $JoinFlatRequestCopyWith(JoinFlatRequest value, $Res Function(JoinFlatRequest) _then) = _$JoinFlatRequestCopyWithImpl;
@useResult
$Res call({
 String code,@JsonKey(name: 'member_id') String? memberId,@JsonKey(name: 'member_name') String? memberName
});




}
/// @nodoc
class _$JoinFlatRequestCopyWithImpl<$Res>
    implements $JoinFlatRequestCopyWith<$Res> {
  _$JoinFlatRequestCopyWithImpl(this._self, this._then);

  final JoinFlatRequest _self;
  final $Res Function(JoinFlatRequest) _then;

/// Create a copy of JoinFlatRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? memberId = freezed,Object? memberName = freezed,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,memberId: freezed == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String?,memberName: freezed == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [JoinFlatRequest].
extension JoinFlatRequestPatterns on JoinFlatRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JoinFlatRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JoinFlatRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JoinFlatRequest value)  $default,){
final _that = this;
switch (_that) {
case _JoinFlatRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JoinFlatRequest value)?  $default,){
final _that = this;
switch (_that) {
case _JoinFlatRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'member_id')  String? memberId, @JsonKey(name: 'member_name')  String? memberName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JoinFlatRequest() when $default != null:
return $default(_that.code,_that.memberId,_that.memberName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code, @JsonKey(name: 'member_id')  String? memberId, @JsonKey(name: 'member_name')  String? memberName)  $default,) {final _that = this;
switch (_that) {
case _JoinFlatRequest():
return $default(_that.code,_that.memberId,_that.memberName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code, @JsonKey(name: 'member_id')  String? memberId, @JsonKey(name: 'member_name')  String? memberName)?  $default,) {final _that = this;
switch (_that) {
case _JoinFlatRequest() when $default != null:
return $default(_that.code,_that.memberId,_that.memberName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JoinFlatRequest implements JoinFlatRequest {
  const _JoinFlatRequest({required this.code, @JsonKey(name: 'member_id') this.memberId, @JsonKey(name: 'member_name') this.memberName});
  factory _JoinFlatRequest.fromJson(Map<String, dynamic> json) => _$JoinFlatRequestFromJson(json);

/// 4 words; case and separators (space, hyphen, dot) don't matter.
@override final  String code;
/// Join as this flatmate (one of JoinPreview.open_members).
@override@JsonKey(name: 'member_id') final  String? memberId;
/// Required without member_id.
@override@JsonKey(name: 'member_name') final  String? memberName;

/// Create a copy of JoinFlatRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JoinFlatRequestCopyWith<_JoinFlatRequest> get copyWith => __$JoinFlatRequestCopyWithImpl<_JoinFlatRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JoinFlatRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JoinFlatRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.memberName, memberName) || other.memberName == memberName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,memberId,memberName);

@override
String toString() {
  return 'JoinFlatRequest(code: $code, memberId: $memberId, memberName: $memberName)';
}


}

/// @nodoc
abstract mixin class _$JoinFlatRequestCopyWith<$Res> implements $JoinFlatRequestCopyWith<$Res> {
  factory _$JoinFlatRequestCopyWith(_JoinFlatRequest value, $Res Function(_JoinFlatRequest) _then) = __$JoinFlatRequestCopyWithImpl;
@override @useResult
$Res call({
 String code,@JsonKey(name: 'member_id') String? memberId,@JsonKey(name: 'member_name') String? memberName
});




}
/// @nodoc
class __$JoinFlatRequestCopyWithImpl<$Res>
    implements _$JoinFlatRequestCopyWith<$Res> {
  __$JoinFlatRequestCopyWithImpl(this._self, this._then);

  final _JoinFlatRequest _self;
  final $Res Function(_JoinFlatRequest) _then;

/// Create a copy of JoinFlatRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? memberId = freezed,Object? memberName = freezed,}) {
  return _then(_JoinFlatRequest(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,memberId: freezed == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String?,memberName: freezed == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
