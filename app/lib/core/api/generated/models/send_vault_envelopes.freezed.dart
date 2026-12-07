// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'send_vault_envelopes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SendVaultEnvelopes {

/// The flat info sealed to each device (purpose `info`); at most 256 KB each.
 List<SealedBox> get envelopes;/// The request this answers, if any.
@JsonKey(name: 'request_id') String? get requestId;
/// Create a copy of SendVaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SendVaultEnvelopesCopyWith<SendVaultEnvelopes> get copyWith => _$SendVaultEnvelopesCopyWithImpl<SendVaultEnvelopes>(this as SendVaultEnvelopes, _$identity);

  /// Serializes this SendVaultEnvelopes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SendVaultEnvelopes&&const DeepCollectionEquality().equals(other.envelopes, envelopes)&&(identical(other.requestId, requestId) || other.requestId == requestId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(envelopes),requestId);

@override
String toString() {
  return 'SendVaultEnvelopes(envelopes: $envelopes, requestId: $requestId)';
}


}

/// @nodoc
abstract mixin class $SendVaultEnvelopesCopyWith<$Res>  {
  factory $SendVaultEnvelopesCopyWith(SendVaultEnvelopes value, $Res Function(SendVaultEnvelopes) _then) = _$SendVaultEnvelopesCopyWithImpl;
@useResult
$Res call({
 List<SealedBox> envelopes,@JsonKey(name: 'request_id') String? requestId
});




}
/// @nodoc
class _$SendVaultEnvelopesCopyWithImpl<$Res>
    implements $SendVaultEnvelopesCopyWith<$Res> {
  _$SendVaultEnvelopesCopyWithImpl(this._self, this._then);

  final SendVaultEnvelopes _self;
  final $Res Function(SendVaultEnvelopes) _then;

/// Create a copy of SendVaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? envelopes = null,Object? requestId = freezed,}) {
  return _then(_self.copyWith(
envelopes: null == envelopes ? _self.envelopes : envelopes // ignore: cast_nullable_to_non_nullable
as List<SealedBox>,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [SendVaultEnvelopes].
extension SendVaultEnvelopesPatterns on SendVaultEnvelopes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SendVaultEnvelopes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SendVaultEnvelopes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SendVaultEnvelopes value)  $default,){
final _that = this;
switch (_that) {
case _SendVaultEnvelopes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SendVaultEnvelopes value)?  $default,){
final _that = this;
switch (_that) {
case _SendVaultEnvelopes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SealedBox> envelopes, @JsonKey(name: 'request_id')  String? requestId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SendVaultEnvelopes() when $default != null:
return $default(_that.envelopes,_that.requestId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SealedBox> envelopes, @JsonKey(name: 'request_id')  String? requestId)  $default,) {final _that = this;
switch (_that) {
case _SendVaultEnvelopes():
return $default(_that.envelopes,_that.requestId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SealedBox> envelopes, @JsonKey(name: 'request_id')  String? requestId)?  $default,) {final _that = this;
switch (_that) {
case _SendVaultEnvelopes() when $default != null:
return $default(_that.envelopes,_that.requestId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SendVaultEnvelopes implements SendVaultEnvelopes {
  const _SendVaultEnvelopes({required final  List<SealedBox> envelopes, @JsonKey(name: 'request_id') this.requestId}): _envelopes = envelopes;
  factory _SendVaultEnvelopes.fromJson(Map<String, dynamic> json) => _$SendVaultEnvelopesFromJson(json);

/// The flat info sealed to each device (purpose `info`); at most 256 KB each.
 final  List<SealedBox> _envelopes;
/// The flat info sealed to each device (purpose `info`); at most 256 KB each.
@override List<SealedBox> get envelopes {
  if (_envelopes is EqualUnmodifiableListView) return _envelopes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envelopes);
}

/// The request this answers, if any.
@override@JsonKey(name: 'request_id') final  String? requestId;

/// Create a copy of SendVaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SendVaultEnvelopesCopyWith<_SendVaultEnvelopes> get copyWith => __$SendVaultEnvelopesCopyWithImpl<_SendVaultEnvelopes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SendVaultEnvelopesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SendVaultEnvelopes&&const DeepCollectionEquality().equals(other._envelopes, _envelopes)&&(identical(other.requestId, requestId) || other.requestId == requestId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_envelopes),requestId);

@override
String toString() {
  return 'SendVaultEnvelopes(envelopes: $envelopes, requestId: $requestId)';
}


}

/// @nodoc
abstract mixin class _$SendVaultEnvelopesCopyWith<$Res> implements $SendVaultEnvelopesCopyWith<$Res> {
  factory _$SendVaultEnvelopesCopyWith(_SendVaultEnvelopes value, $Res Function(_SendVaultEnvelopes) _then) = __$SendVaultEnvelopesCopyWithImpl;
@override @useResult
$Res call({
 List<SealedBox> envelopes,@JsonKey(name: 'request_id') String? requestId
});




}
/// @nodoc
class __$SendVaultEnvelopesCopyWithImpl<$Res>
    implements _$SendVaultEnvelopesCopyWith<$Res> {
  __$SendVaultEnvelopesCopyWithImpl(this._self, this._then);

  final _SendVaultEnvelopes _self;
  final $Res Function(_SendVaultEnvelopes) _then;

/// Create a copy of SendVaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? envelopes = null,Object? requestId = freezed,}) {
  return _then(_SendVaultEnvelopes(
envelopes: null == envelopes ? _self._envelopes : envelopes // ignore: cast_nullable_to_non_nullable
as List<SealedBox>,requestId: freezed == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
