// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'vault_envelopes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$VaultEnvelopes {

 List<VaultEnvelope> get envelopes;
/// Create a copy of VaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VaultEnvelopesCopyWith<VaultEnvelopes> get copyWith => _$VaultEnvelopesCopyWithImpl<VaultEnvelopes>(this as VaultEnvelopes, _$identity);

  /// Serializes this VaultEnvelopes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VaultEnvelopes&&const DeepCollectionEquality().equals(other.envelopes, envelopes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(envelopes));

@override
String toString() {
  return 'VaultEnvelopes(envelopes: $envelopes)';
}


}

/// @nodoc
abstract mixin class $VaultEnvelopesCopyWith<$Res>  {
  factory $VaultEnvelopesCopyWith(VaultEnvelopes value, $Res Function(VaultEnvelopes) _then) = _$VaultEnvelopesCopyWithImpl;
@useResult
$Res call({
 List<VaultEnvelope> envelopes
});




}
/// @nodoc
class _$VaultEnvelopesCopyWithImpl<$Res>
    implements $VaultEnvelopesCopyWith<$Res> {
  _$VaultEnvelopesCopyWithImpl(this._self, this._then);

  final VaultEnvelopes _self;
  final $Res Function(VaultEnvelopes) _then;

/// Create a copy of VaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? envelopes = null,}) {
  return _then(_self.copyWith(
envelopes: null == envelopes ? _self.envelopes : envelopes // ignore: cast_nullable_to_non_nullable
as List<VaultEnvelope>,
  ));
}

}


/// Adds pattern-matching-related methods to [VaultEnvelopes].
extension VaultEnvelopesPatterns on VaultEnvelopes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VaultEnvelopes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VaultEnvelopes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VaultEnvelopes value)  $default,){
final _that = this;
switch (_that) {
case _VaultEnvelopes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VaultEnvelopes value)?  $default,){
final _that = this;
switch (_that) {
case _VaultEnvelopes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<VaultEnvelope> envelopes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VaultEnvelopes() when $default != null:
return $default(_that.envelopes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<VaultEnvelope> envelopes)  $default,) {final _that = this;
switch (_that) {
case _VaultEnvelopes():
return $default(_that.envelopes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<VaultEnvelope> envelopes)?  $default,) {final _that = this;
switch (_that) {
case _VaultEnvelopes() when $default != null:
return $default(_that.envelopes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VaultEnvelopes implements VaultEnvelopes {
  const _VaultEnvelopes({required final  List<VaultEnvelope> envelopes}): _envelopes = envelopes;
  factory _VaultEnvelopes.fromJson(Map<String, dynamic> json) => _$VaultEnvelopesFromJson(json);

 final  List<VaultEnvelope> _envelopes;
@override List<VaultEnvelope> get envelopes {
  if (_envelopes is EqualUnmodifiableListView) return _envelopes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_envelopes);
}


/// Create a copy of VaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VaultEnvelopesCopyWith<_VaultEnvelopes> get copyWith => __$VaultEnvelopesCopyWithImpl<_VaultEnvelopes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VaultEnvelopesToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _VaultEnvelopes&&const DeepCollectionEquality().equals(other._envelopes, _envelopes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_envelopes));

@override
String toString() {
  return 'VaultEnvelopes(envelopes: $envelopes)';
}


}

/// @nodoc
abstract mixin class _$VaultEnvelopesCopyWith<$Res> implements $VaultEnvelopesCopyWith<$Res> {
  factory _$VaultEnvelopesCopyWith(_VaultEnvelopes value, $Res Function(_VaultEnvelopes) _then) = __$VaultEnvelopesCopyWithImpl;
@override @useResult
$Res call({
 List<VaultEnvelope> envelopes
});




}
/// @nodoc
class __$VaultEnvelopesCopyWithImpl<$Res>
    implements _$VaultEnvelopesCopyWith<$Res> {
  __$VaultEnvelopesCopyWithImpl(this._self, this._then);

  final _VaultEnvelopes _self;
  final $Res Function(_VaultEnvelopes) _then;

/// Create a copy of VaultEnvelopes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? envelopes = null,}) {
  return _then(_VaultEnvelopes(
envelopes: null == envelopes ? _self._envelopes : envelopes // ignore: cast_nullable_to_non_nullable
as List<VaultEnvelope>,
  ));
}


}

// dart format on
