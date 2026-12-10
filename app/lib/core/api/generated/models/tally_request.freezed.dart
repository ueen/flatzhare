// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tally_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TallyRequest {

 String get name; TallyPeriod get period;/// Default true when created; on update, unchanged when left out.
 bool? get rolling;
/// Create a copy of TallyRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TallyRequestCopyWith<TallyRequest> get copyWith => _$TallyRequestCopyWithImpl<TallyRequest>(this as TallyRequest, _$identity);

  /// Serializes this TallyRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TallyRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.period, period) || other.period == period)&&(identical(other.rolling, rolling) || other.rolling == rolling));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,period,rolling);

@override
String toString() {
  return 'TallyRequest(name: $name, period: $period, rolling: $rolling)';
}


}

/// @nodoc
abstract mixin class $TallyRequestCopyWith<$Res>  {
  factory $TallyRequestCopyWith(TallyRequest value, $Res Function(TallyRequest) _then) = _$TallyRequestCopyWithImpl;
@useResult
$Res call({
 String name, TallyPeriod period, bool? rolling
});




}
/// @nodoc
class _$TallyRequestCopyWithImpl<$Res>
    implements $TallyRequestCopyWith<$Res> {
  _$TallyRequestCopyWithImpl(this._self, this._then);

  final TallyRequest _self;
  final $Res Function(TallyRequest) _then;

/// Create a copy of TallyRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? period = null,Object? rolling = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as TallyPeriod,rolling: freezed == rolling ? _self.rolling : rolling // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [TallyRequest].
extension TallyRequestPatterns on TallyRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TallyRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TallyRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TallyRequest value)  $default,){
final _that = this;
switch (_that) {
case _TallyRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TallyRequest value)?  $default,){
final _that = this;
switch (_that) {
case _TallyRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  TallyPeriod period,  bool? rolling)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TallyRequest() when $default != null:
return $default(_that.name,_that.period,_that.rolling);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  TallyPeriod period,  bool? rolling)  $default,) {final _that = this;
switch (_that) {
case _TallyRequest():
return $default(_that.name,_that.period,_that.rolling);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  TallyPeriod period,  bool? rolling)?  $default,) {final _that = this;
switch (_that) {
case _TallyRequest() when $default != null:
return $default(_that.name,_that.period,_that.rolling);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TallyRequest implements TallyRequest {
  const _TallyRequest({required this.name, required this.period, this.rolling});
  factory _TallyRequest.fromJson(Map<String, dynamic> json) => _$TallyRequestFromJson(json);

@override final  String name;
@override final  TallyPeriod period;
/// Default true when created; on update, unchanged when left out.
@override final  bool? rolling;

/// Create a copy of TallyRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TallyRequestCopyWith<_TallyRequest> get copyWith => __$TallyRequestCopyWithImpl<_TallyRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TallyRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TallyRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.period, period) || other.period == period)&&(identical(other.rolling, rolling) || other.rolling == rolling));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,period,rolling);

@override
String toString() {
  return 'TallyRequest(name: $name, period: $period, rolling: $rolling)';
}


}

/// @nodoc
abstract mixin class _$TallyRequestCopyWith<$Res> implements $TallyRequestCopyWith<$Res> {
  factory _$TallyRequestCopyWith(_TallyRequest value, $Res Function(_TallyRequest) _then) = __$TallyRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, TallyPeriod period, bool? rolling
});




}
/// @nodoc
class __$TallyRequestCopyWithImpl<$Res>
    implements _$TallyRequestCopyWith<$Res> {
  __$TallyRequestCopyWithImpl(this._self, this._then);

  final _TallyRequest _self;
  final $Res Function(_TallyRequest) _then;

/// Create a copy of TallyRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? period = null,Object? rolling = freezed,}) {
  return _then(_TallyRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as TallyPeriod,rolling: freezed == rolling ? _self.rolling : rolling // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
