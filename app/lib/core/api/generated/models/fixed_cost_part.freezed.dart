// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_cost_part.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedCostPart {

 String get label;@JsonKey(name: 'amount_cents') int get amountCents;
/// Create a copy of FixedCostPart
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedCostPartCopyWith<FixedCostPart> get copyWith => _$FixedCostPartCopyWithImpl<FixedCostPart>(this as FixedCostPart, _$identity);

  /// Serializes this FixedCostPart to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedCostPart&&(identical(other.label, label) || other.label == label)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,amountCents);

@override
String toString() {
  return 'FixedCostPart(label: $label, amountCents: $amountCents)';
}


}

/// @nodoc
abstract mixin class $FixedCostPartCopyWith<$Res>  {
  factory $FixedCostPartCopyWith(FixedCostPart value, $Res Function(FixedCostPart) _then) = _$FixedCostPartCopyWithImpl;
@useResult
$Res call({
 String label,@JsonKey(name: 'amount_cents') int amountCents
});




}
/// @nodoc
class _$FixedCostPartCopyWithImpl<$Res>
    implements $FixedCostPartCopyWith<$Res> {
  _$FixedCostPartCopyWithImpl(this._self, this._then);

  final FixedCostPart _self;
  final $Res Function(FixedCostPart) _then;

/// Create a copy of FixedCostPart
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? label = null,Object? amountCents = null,}) {
  return _then(_self.copyWith(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FixedCostPart].
extension FixedCostPartPatterns on FixedCostPart {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedCostPart value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedCostPart() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedCostPart value)  $default,){
final _that = this;
switch (_that) {
case _FixedCostPart():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedCostPart value)?  $default,){
final _that = this;
switch (_that) {
case _FixedCostPart() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String label, @JsonKey(name: 'amount_cents')  int amountCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedCostPart() when $default != null:
return $default(_that.label,_that.amountCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String label, @JsonKey(name: 'amount_cents')  int amountCents)  $default,) {final _that = this;
switch (_that) {
case _FixedCostPart():
return $default(_that.label,_that.amountCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String label, @JsonKey(name: 'amount_cents')  int amountCents)?  $default,) {final _that = this;
switch (_that) {
case _FixedCostPart() when $default != null:
return $default(_that.label,_that.amountCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedCostPart implements FixedCostPart {
  const _FixedCostPart({required this.label, @JsonKey(name: 'amount_cents') required this.amountCents});
  factory _FixedCostPart.fromJson(Map<String, dynamic> json) => _$FixedCostPartFromJson(json);

@override final  String label;
@override@JsonKey(name: 'amount_cents') final  int amountCents;

/// Create a copy of FixedCostPart
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedCostPartCopyWith<_FixedCostPart> get copyWith => __$FixedCostPartCopyWithImpl<_FixedCostPart>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedCostPartToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedCostPart&&(identical(other.label, label) || other.label == label)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,label,amountCents);

@override
String toString() {
  return 'FixedCostPart(label: $label, amountCents: $amountCents)';
}


}

/// @nodoc
abstract mixin class _$FixedCostPartCopyWith<$Res> implements $FixedCostPartCopyWith<$Res> {
  factory _$FixedCostPartCopyWith(_FixedCostPart value, $Res Function(_FixedCostPart) _then) = __$FixedCostPartCopyWithImpl;
@override @useResult
$Res call({
 String label,@JsonKey(name: 'amount_cents') int amountCents
});




}
/// @nodoc
class __$FixedCostPartCopyWithImpl<$Res>
    implements _$FixedCostPartCopyWith<$Res> {
  __$FixedCostPartCopyWithImpl(this._self, this._then);

  final _FixedCostPart _self;
  final $Res Function(_FixedCostPart) _then;

/// Create a copy of FixedCostPart
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? label = null,Object? amountCents = null,}) {
  return _then(_FixedCostPart(
label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
