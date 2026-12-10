// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_cleaning.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupCleaning {

 List<BackupCleaningPlan>? get plans; List<BackupTally>? get tallies;
/// Create a copy of BackupCleaning
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupCleaningCopyWith<BackupCleaning> get copyWith => _$BackupCleaningCopyWithImpl<BackupCleaning>(this as BackupCleaning, _$identity);

  /// Serializes this BackupCleaning to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupCleaning&&const DeepCollectionEquality().equals(other.plans, plans)&&const DeepCollectionEquality().equals(other.tallies, tallies));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(plans),const DeepCollectionEquality().hash(tallies));

@override
String toString() {
  return 'BackupCleaning(plans: $plans, tallies: $tallies)';
}


}

/// @nodoc
abstract mixin class $BackupCleaningCopyWith<$Res>  {
  factory $BackupCleaningCopyWith(BackupCleaning value, $Res Function(BackupCleaning) _then) = _$BackupCleaningCopyWithImpl;
@useResult
$Res call({
 List<BackupCleaningPlan>? plans, List<BackupTally>? tallies
});




}
/// @nodoc
class _$BackupCleaningCopyWithImpl<$Res>
    implements $BackupCleaningCopyWith<$Res> {
  _$BackupCleaningCopyWithImpl(this._self, this._then);

  final BackupCleaning _self;
  final $Res Function(BackupCleaning) _then;

/// Create a copy of BackupCleaning
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? plans = freezed,Object? tallies = freezed,}) {
  return _then(_self.copyWith(
plans: freezed == plans ? _self.plans : plans // ignore: cast_nullable_to_non_nullable
as List<BackupCleaningPlan>?,tallies: freezed == tallies ? _self.tallies : tallies // ignore: cast_nullable_to_non_nullable
as List<BackupTally>?,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupCleaning].
extension BackupCleaningPatterns on BackupCleaning {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupCleaning value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupCleaning() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupCleaning value)  $default,){
final _that = this;
switch (_that) {
case _BackupCleaning():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupCleaning value)?  $default,){
final _that = this;
switch (_that) {
case _BackupCleaning() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BackupCleaningPlan>? plans,  List<BackupTally>? tallies)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupCleaning() when $default != null:
return $default(_that.plans,_that.tallies);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BackupCleaningPlan>? plans,  List<BackupTally>? tallies)  $default,) {final _that = this;
switch (_that) {
case _BackupCleaning():
return $default(_that.plans,_that.tallies);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BackupCleaningPlan>? plans,  List<BackupTally>? tallies)?  $default,) {final _that = this;
switch (_that) {
case _BackupCleaning() when $default != null:
return $default(_that.plans,_that.tallies);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupCleaning implements BackupCleaning {
  const _BackupCleaning({final  List<BackupCleaningPlan>? plans, final  List<BackupTally>? tallies}): _plans = plans,_tallies = tallies;
  factory _BackupCleaning.fromJson(Map<String, dynamic> json) => _$BackupCleaningFromJson(json);

 final  List<BackupCleaningPlan>? _plans;
@override List<BackupCleaningPlan>? get plans {
  final value = _plans;
  if (value == null) return null;
  if (_plans is EqualUnmodifiableListView) return _plans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<BackupTally>? _tallies;
@override List<BackupTally>? get tallies {
  final value = _tallies;
  if (value == null) return null;
  if (_tallies is EqualUnmodifiableListView) return _tallies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of BackupCleaning
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupCleaningCopyWith<_BackupCleaning> get copyWith => __$BackupCleaningCopyWithImpl<_BackupCleaning>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupCleaningToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupCleaning&&const DeepCollectionEquality().equals(other._plans, _plans)&&const DeepCollectionEquality().equals(other._tallies, _tallies));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_plans),const DeepCollectionEquality().hash(_tallies));

@override
String toString() {
  return 'BackupCleaning(plans: $plans, tallies: $tallies)';
}


}

/// @nodoc
abstract mixin class _$BackupCleaningCopyWith<$Res> implements $BackupCleaningCopyWith<$Res> {
  factory _$BackupCleaningCopyWith(_BackupCleaning value, $Res Function(_BackupCleaning) _then) = __$BackupCleaningCopyWithImpl;
@override @useResult
$Res call({
 List<BackupCleaningPlan>? plans, List<BackupTally>? tallies
});




}
/// @nodoc
class __$BackupCleaningCopyWithImpl<$Res>
    implements _$BackupCleaningCopyWith<$Res> {
  __$BackupCleaningCopyWithImpl(this._self, this._then);

  final _BackupCleaning _self;
  final $Res Function(_BackupCleaning) _then;

/// Create a copy of BackupCleaning
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? plans = freezed,Object? tallies = freezed,}) {
  return _then(_BackupCleaning(
plans: freezed == plans ? _self._plans : plans // ignore: cast_nullable_to_non_nullable
as List<BackupCleaningPlan>?,tallies: freezed == tallies ? _self._tallies : tallies // ignore: cast_nullable_to_non_nullable
as List<BackupTally>?,
  ));
}


}

// dart format on
