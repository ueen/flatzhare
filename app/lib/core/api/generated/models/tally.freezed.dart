// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tally.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Tally {

 String get id; String get name; TallyPeriod get period;@JsonKey(name: 'period_start') Date get periodStart;@JsonKey(name: 'period_end') Date get periodEnd;/// This period; every current member (also with 0), plus people who left but have strokes.
 List<TallyCount> get counts;/// The period before, for "last week" / "last month"; only people with strokes.
@JsonKey(name: 'previous_counts') List<TallyCount> get previousCounts;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt; int get version;
/// Create a copy of Tally
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TallyCopyWith<Tally> get copyWith => _$TallyCopyWithImpl<Tally>(this as Tally, _$identity);

  /// Serializes this Tally to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Tally&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.period, period) || other.period == period)&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&const DeepCollectionEquality().equals(other.counts, counts)&&const DeepCollectionEquality().equals(other.previousCounts, previousCounts)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,period,periodStart,periodEnd,const DeepCollectionEquality().hash(counts),const DeepCollectionEquality().hash(previousCounts),createdAt,updatedAt,version);

@override
String toString() {
  return 'Tally(id: $id, name: $name, period: $period, periodStart: $periodStart, periodEnd: $periodEnd, counts: $counts, previousCounts: $previousCounts, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class $TallyCopyWith<$Res>  {
  factory $TallyCopyWith(Tally value, $Res Function(Tally) _then) = _$TallyCopyWithImpl;
@useResult
$Res call({
 String id, String name, TallyPeriod period,@JsonKey(name: 'period_start') Date periodStart,@JsonKey(name: 'period_end') Date periodEnd, List<TallyCount> counts,@JsonKey(name: 'previous_counts') List<TallyCount> previousCounts,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class _$TallyCopyWithImpl<$Res>
    implements $TallyCopyWith<$Res> {
  _$TallyCopyWithImpl(this._self, this._then);

  final Tally _self;
  final $Res Function(Tally) _then;

/// Create a copy of Tally
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? period = null,Object? periodStart = null,Object? periodEnd = null,Object? counts = null,Object? previousCounts = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as TallyPeriod,periodStart: null == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as Date,periodEnd: null == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as Date,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as List<TallyCount>,previousCounts: null == previousCounts ? _self.previousCounts : previousCounts // ignore: cast_nullable_to_non_nullable
as List<TallyCount>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Tally].
extension TallyPatterns on Tally {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Tally value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Tally() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Tally value)  $default,){
final _that = this;
switch (_that) {
case _Tally():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Tally value)?  $default,){
final _that = this;
switch (_that) {
case _Tally() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  TallyPeriod period, @JsonKey(name: 'period_start')  Date periodStart, @JsonKey(name: 'period_end')  Date periodEnd,  List<TallyCount> counts, @JsonKey(name: 'previous_counts')  List<TallyCount> previousCounts, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Tally() when $default != null:
return $default(_that.id,_that.name,_that.period,_that.periodStart,_that.periodEnd,_that.counts,_that.previousCounts,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  TallyPeriod period, @JsonKey(name: 'period_start')  Date periodStart, @JsonKey(name: 'period_end')  Date periodEnd,  List<TallyCount> counts, @JsonKey(name: 'previous_counts')  List<TallyCount> previousCounts, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)  $default,) {final _that = this;
switch (_that) {
case _Tally():
return $default(_that.id,_that.name,_that.period,_that.periodStart,_that.periodEnd,_that.counts,_that.previousCounts,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  TallyPeriod period, @JsonKey(name: 'period_start')  Date periodStart, @JsonKey(name: 'period_end')  Date periodEnd,  List<TallyCount> counts, @JsonKey(name: 'previous_counts')  List<TallyCount> previousCounts, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,) {final _that = this;
switch (_that) {
case _Tally() when $default != null:
return $default(_that.id,_that.name,_that.period,_that.periodStart,_that.periodEnd,_that.counts,_that.previousCounts,_that.createdAt,_that.updatedAt,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Tally implements Tally {
  const _Tally({required this.id, required this.name, required this.period, @JsonKey(name: 'period_start') required this.periodStart, @JsonKey(name: 'period_end') required this.periodEnd, required final  List<TallyCount> counts, @JsonKey(name: 'previous_counts') required final  List<TallyCount> previousCounts, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version}): _counts = counts,_previousCounts = previousCounts;
  factory _Tally.fromJson(Map<String, dynamic> json) => _$TallyFromJson(json);

@override final  String id;
@override final  String name;
@override final  TallyPeriod period;
@override@JsonKey(name: 'period_start') final  Date periodStart;
@override@JsonKey(name: 'period_end') final  Date periodEnd;
/// This period; every current member (also with 0), plus people who left but have strokes.
 final  List<TallyCount> _counts;
/// This period; every current member (also with 0), plus people who left but have strokes.
@override List<TallyCount> get counts {
  if (_counts is EqualUnmodifiableListView) return _counts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_counts);
}

/// The period before, for "last week" / "last month"; only people with strokes.
 final  List<TallyCount> _previousCounts;
/// The period before, for "last week" / "last month"; only people with strokes.
@override@JsonKey(name: 'previous_counts') List<TallyCount> get previousCounts {
  if (_previousCounts is EqualUnmodifiableListView) return _previousCounts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_previousCounts);
}

@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
@override final  int version;

/// Create a copy of Tally
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TallyCopyWith<_Tally> get copyWith => __$TallyCopyWithImpl<_Tally>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TallyToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Tally&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.period, period) || other.period == period)&&(identical(other.periodStart, periodStart) || other.periodStart == periodStart)&&(identical(other.periodEnd, periodEnd) || other.periodEnd == periodEnd)&&const DeepCollectionEquality().equals(other._counts, _counts)&&const DeepCollectionEquality().equals(other._previousCounts, _previousCounts)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,period,periodStart,periodEnd,const DeepCollectionEquality().hash(_counts),const DeepCollectionEquality().hash(_previousCounts),createdAt,updatedAt,version);

@override
String toString() {
  return 'Tally(id: $id, name: $name, period: $period, periodStart: $periodStart, periodEnd: $periodEnd, counts: $counts, previousCounts: $previousCounts, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class _$TallyCopyWith<$Res> implements $TallyCopyWith<$Res> {
  factory _$TallyCopyWith(_Tally value, $Res Function(_Tally) _then) = __$TallyCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, TallyPeriod period,@JsonKey(name: 'period_start') Date periodStart,@JsonKey(name: 'period_end') Date periodEnd, List<TallyCount> counts,@JsonKey(name: 'previous_counts') List<TallyCount> previousCounts,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class __$TallyCopyWithImpl<$Res>
    implements _$TallyCopyWith<$Res> {
  __$TallyCopyWithImpl(this._self, this._then);

  final _Tally _self;
  final $Res Function(_Tally) _then;

/// Create a copy of Tally
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? period = null,Object? periodStart = null,Object? periodEnd = null,Object? counts = null,Object? previousCounts = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_Tally(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,period: null == period ? _self.period : period // ignore: cast_nullable_to_non_nullable
as TallyPeriod,periodStart: null == periodStart ? _self.periodStart : periodStart // ignore: cast_nullable_to_non_nullable
as Date,periodEnd: null == periodEnd ? _self.periodEnd : periodEnd // ignore: cast_nullable_to_non_nullable
as Date,counts: null == counts ? _self._counts : counts // ignore: cast_nullable_to_non_nullable
as List<TallyCount>,previousCounts: null == previousCounts ? _self._previousCounts : previousCounts // ignore: cast_nullable_to_non_nullable
as List<TallyCount>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
