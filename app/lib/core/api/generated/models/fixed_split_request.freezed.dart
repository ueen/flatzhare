// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_split_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedSplitRequest {

 CostSplit get split;@JsonKey(name: 'buffer_cents') int get bufferCents;
/// Create a copy of FixedSplitRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedSplitRequestCopyWith<FixedSplitRequest> get copyWith => _$FixedSplitRequestCopyWithImpl<FixedSplitRequest>(this as FixedSplitRequest, _$identity);

  /// Serializes this FixedSplitRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedSplitRequest&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,split,bufferCents);

@override
String toString() {
  return 'FixedSplitRequest(split: $split, bufferCents: $bufferCents)';
}


}

/// @nodoc
abstract mixin class $FixedSplitRequestCopyWith<$Res>  {
  factory $FixedSplitRequestCopyWith(FixedSplitRequest value, $Res Function(FixedSplitRequest) _then) = _$FixedSplitRequestCopyWithImpl;
@useResult
$Res call({
 CostSplit split,@JsonKey(name: 'buffer_cents') int bufferCents
});


$CostSplitCopyWith<$Res> get split;

}
/// @nodoc
class _$FixedSplitRequestCopyWithImpl<$Res>
    implements $FixedSplitRequestCopyWith<$Res> {
  _$FixedSplitRequestCopyWithImpl(this._self, this._then);

  final FixedSplitRequest _self;
  final $Res Function(FixedSplitRequest) _then;

/// Create a copy of FixedSplitRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? split = null,Object? bufferCents = null,}) {
  return _then(_self.copyWith(
split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of FixedSplitRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res> get split {
  
  return $CostSplitCopyWith<$Res>(_self.split, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}


/// Adds pattern-matching-related methods to [FixedSplitRequest].
extension FixedSplitRequestPatterns on FixedSplitRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedSplitRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedSplitRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedSplitRequest value)  $default,){
final _that = this;
switch (_that) {
case _FixedSplitRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedSplitRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FixedSplitRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedSplitRequest() when $default != null:
return $default(_that.split,_that.bufferCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents)  $default,) {final _that = this;
switch (_that) {
case _FixedSplitRequest():
return $default(_that.split,_that.bufferCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CostSplit split, @JsonKey(name: 'buffer_cents')  int bufferCents)?  $default,) {final _that = this;
switch (_that) {
case _FixedSplitRequest() when $default != null:
return $default(_that.split,_that.bufferCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedSplitRequest implements FixedSplitRequest {
  const _FixedSplitRequest({required this.split, @JsonKey(name: 'buffer_cents') this.bufferCents = 0});
  factory _FixedSplitRequest.fromJson(Map<String, dynamic> json) => _$FixedSplitRequestFromJson(json);

@override final  CostSplit split;
@override@JsonKey(name: 'buffer_cents') final  int bufferCents;

/// Create a copy of FixedSplitRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedSplitRequestCopyWith<_FixedSplitRequest> get copyWith => __$FixedSplitRequestCopyWithImpl<_FixedSplitRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedSplitRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedSplitRequest&&(identical(other.split, split) || other.split == split)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,split,bufferCents);

@override
String toString() {
  return 'FixedSplitRequest(split: $split, bufferCents: $bufferCents)';
}


}

/// @nodoc
abstract mixin class _$FixedSplitRequestCopyWith<$Res> implements $FixedSplitRequestCopyWith<$Res> {
  factory _$FixedSplitRequestCopyWith(_FixedSplitRequest value, $Res Function(_FixedSplitRequest) _then) = __$FixedSplitRequestCopyWithImpl;
@override @useResult
$Res call({
 CostSplit split,@JsonKey(name: 'buffer_cents') int bufferCents
});


@override $CostSplitCopyWith<$Res> get split;

}
/// @nodoc
class __$FixedSplitRequestCopyWithImpl<$Res>
    implements _$FixedSplitRequestCopyWith<$Res> {
  __$FixedSplitRequestCopyWithImpl(this._self, this._then);

  final _FixedSplitRequest _self;
  final $Res Function(_FixedSplitRequest) _then;

/// Create a copy of FixedSplitRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? split = null,Object? bufferCents = null,}) {
  return _then(_FixedSplitRequest(
split: null == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of FixedSplitRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res> get split {
  
  return $CostSplitCopyWith<$Res>(_self.split, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}

// dart format on
