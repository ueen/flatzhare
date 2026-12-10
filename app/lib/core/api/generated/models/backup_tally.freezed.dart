// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_tally.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupTally {

 String get name; TallyPeriod get period; bool get rolling;
/// Create a copy of BackupTally
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupTallyCopyWith<BackupTally> get copyWith => _$BackupTallyCopyWithImpl<BackupTally>(this as BackupTally, _$identity);

  /// Serializes this BackupTally to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupTally&&(identical(other.name, name) || other.name == name)&&(identical(other.period, period) || other.period == period)&&(identical(other.rolling, rolling) || other.rolling == rolling));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,period,rolling);

@override
String toString() {
  return 'BackupTally(name: $name, period: $period, rolling: $rolling)';
}


}

/// @nodoc
abstract mixin class $BackupTallyCopyWith<$Res>  {
  factory $BackupTallyCopyWith(BackupTally value, $Res Function(BackupTally) _then) = _$BackupTallyCopyWithImpl;
@useResult
$Res call({
 String name, TallyPeriod period, bool rolling
});




}
/// @nodoc
class _$BackupTallyCopyWithImpl<$Res>
    implements $BackupTallyCopyWith<$Res> {
  _$BackupTallyCopyWithImpl(this._self, this._then);

  final BackupTally _self;
  final $Res Function(BackupTally) _then;

/// Create a copy of BackupTally
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? period = null,Object? rolling = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as TallyPeriod,rolling: null == rolling ? _self.rolling : rolling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupTally].
extension BackupTallyPatterns on BackupTally {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupTally value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupTally() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupTally value)  $default,){
final _that = this;
switch (_that) {
case _BackupTally():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupTally value)?  $default,){
final _that = this;
switch (_that) {
case _BackupTally() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  TallyPeriod period,  bool rolling)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupTally() when $default != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  TallyPeriod period,  bool rolling)  $default,) {final _that = this;
switch (_that) {
case _BackupTally():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  TallyPeriod period,  bool rolling)?  $default,) {final _that = this;
switch (_that) {
case _BackupTally() when $default != null:
return $default(_that.name,_that.period,_that.rolling);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupTally implements BackupTally {
  const _BackupTally({required this.name, required this.period, this.rolling = true});
  factory _BackupTally.fromJson(Map<String, dynamic> json) => _$BackupTallyFromJson(json);

@override final  String name;
@override final  TallyPeriod period;
@override@JsonKey() final  bool rolling;

/// Create a copy of BackupTally
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupTallyCopyWith<_BackupTally> get copyWith => __$BackupTallyCopyWithImpl<_BackupTally>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupTallyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupTally&&(identical(other.name, name) || other.name == name)&&(identical(other.period, period) || other.period == period)&&(identical(other.rolling, rolling) || other.rolling == rolling));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,period,rolling);

@override
String toString() {
  return 'BackupTally(name: $name, period: $period, rolling: $rolling)';
}


}

/// @nodoc
abstract mixin class _$BackupTallyCopyWith<$Res> implements $BackupTallyCopyWith<$Res> {
  factory _$BackupTallyCopyWith(_BackupTally value, $Res Function(_BackupTally) _then) = __$BackupTallyCopyWithImpl;
@override @useResult
$Res call({
 String name, TallyPeriod period, bool rolling
});




}
/// @nodoc
class __$BackupTallyCopyWithImpl<$Res>
    implements _$BackupTallyCopyWith<$Res> {
  __$BackupTallyCopyWithImpl(this._self, this._then);

  final _BackupTally _self;
  final $Res Function(_BackupTally) _then;

/// Create a copy of BackupTally
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? period = null,Object? rolling = null,}) {
  return _then(_BackupTally(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as TallyPeriod,rolling: null == rolling ? _self.rolling : rolling // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
