// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'create_flat_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CreateFlatRequest {

/// A code from reserveFlatCode.
 String get code;/// The flat's display name.
 String get name;@JsonKey(name: 'member_name') String get memberName;/// Names of the other flatmates; they join later by picking their name.
 List<String>? get flatmates;
/// Create a copy of CreateFlatRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateFlatRequestCopyWith<CreateFlatRequest> get copyWith => _$CreateFlatRequestCopyWithImpl<CreateFlatRequest>(this as CreateFlatRequest, _$identity);

  /// Serializes this CreateFlatRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateFlatRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&const DeepCollectionEquality().equals(other.flatmates, flatmates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,name,memberName,const DeepCollectionEquality().hash(flatmates));

@override
String toString() {
  return 'CreateFlatRequest(code: $code, name: $name, memberName: $memberName, flatmates: $flatmates)';
}


}

/// @nodoc
abstract mixin class $CreateFlatRequestCopyWith<$Res>  {
  factory $CreateFlatRequestCopyWith(CreateFlatRequest value, $Res Function(CreateFlatRequest) _then) = _$CreateFlatRequestCopyWithImpl;
@useResult
$Res call({
 String code, String name,@JsonKey(name: 'member_name') String memberName, List<String>? flatmates
});




}
/// @nodoc
class _$CreateFlatRequestCopyWithImpl<$Res>
    implements $CreateFlatRequestCopyWith<$Res> {
  _$CreateFlatRequestCopyWithImpl(this._self, this._then);

  final CreateFlatRequest _self;
  final $Res Function(CreateFlatRequest) _then;

/// Create a copy of CreateFlatRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? code = null,Object? name = null,Object? memberName = null,Object? flatmates = freezed,}) {
  return _then(_self.copyWith(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,flatmates: freezed == flatmates ? _self.flatmates : flatmates // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateFlatRequest].
extension CreateFlatRequestPatterns on CreateFlatRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateFlatRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateFlatRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateFlatRequest value)  $default,){
final _that = this;
switch (_that) {
case _CreateFlatRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateFlatRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CreateFlatRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String code,  String name, @JsonKey(name: 'member_name')  String memberName,  List<String>? flatmates)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateFlatRequest() when $default != null:
return $default(_that.code,_that.name,_that.memberName,_that.flatmates);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String code,  String name, @JsonKey(name: 'member_name')  String memberName,  List<String>? flatmates)  $default,) {final _that = this;
switch (_that) {
case _CreateFlatRequest():
return $default(_that.code,_that.name,_that.memberName,_that.flatmates);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String code,  String name, @JsonKey(name: 'member_name')  String memberName,  List<String>? flatmates)?  $default,) {final _that = this;
switch (_that) {
case _CreateFlatRequest() when $default != null:
return $default(_that.code,_that.name,_that.memberName,_that.flatmates);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateFlatRequest implements CreateFlatRequest {
  const _CreateFlatRequest({required this.code, required this.name, @JsonKey(name: 'member_name') required this.memberName, final  List<String>? flatmates}): _flatmates = flatmates;
  factory _CreateFlatRequest.fromJson(Map<String, dynamic> json) => _$CreateFlatRequestFromJson(json);

/// A code from reserveFlatCode.
@override final  String code;
/// The flat's display name.
@override final  String name;
@override@JsonKey(name: 'member_name') final  String memberName;
/// Names of the other flatmates; they join later by picking their name.
 final  List<String>? _flatmates;
/// Names of the other flatmates; they join later by picking their name.
@override List<String>? get flatmates {
  final value = _flatmates;
  if (value == null) return null;
  if (_flatmates is EqualUnmodifiableListView) return _flatmates;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of CreateFlatRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateFlatRequestCopyWith<_CreateFlatRequest> get copyWith => __$CreateFlatRequestCopyWithImpl<_CreateFlatRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateFlatRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateFlatRequest&&(identical(other.code, code) || other.code == code)&&(identical(other.name, name) || other.name == name)&&(identical(other.memberName, memberName) || other.memberName == memberName)&&const DeepCollectionEquality().equals(other._flatmates, _flatmates));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,code,name,memberName,const DeepCollectionEquality().hash(_flatmates));

@override
String toString() {
  return 'CreateFlatRequest(code: $code, name: $name, memberName: $memberName, flatmates: $flatmates)';
}


}

/// @nodoc
abstract mixin class _$CreateFlatRequestCopyWith<$Res> implements $CreateFlatRequestCopyWith<$Res> {
  factory _$CreateFlatRequestCopyWith(_CreateFlatRequest value, $Res Function(_CreateFlatRequest) _then) = __$CreateFlatRequestCopyWithImpl;
@override @useResult
$Res call({
 String code, String name,@JsonKey(name: 'member_name') String memberName, List<String>? flatmates
});




}
/// @nodoc
class __$CreateFlatRequestCopyWithImpl<$Res>
    implements _$CreateFlatRequestCopyWith<$Res> {
  __$CreateFlatRequestCopyWithImpl(this._self, this._then);

  final _CreateFlatRequest _self;
  final $Res Function(_CreateFlatRequest) _then;

/// Create a copy of CreateFlatRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? code = null,Object? name = null,Object? memberName = null,Object? flatmates = freezed,}) {
  return _then(_CreateFlatRequest(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,memberName: null == memberName ? _self.memberName : memberName // ignore: cast_nullable_to_non_nullable
as String,flatmates: freezed == flatmates ? _self._flatmates : flatmates // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}

// dart format on
