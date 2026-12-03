// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_overview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningOverview {

/// Today in the flat's time zone; `state` is relative to it.
 Date get today;/// In the order they were created.
 List<CleaningPlan> get plans;/// Tally lists (Strichliste), in the order they were created.
 List<Tally> get tallies;/// Everyone who was ever in the flat, for names of past doers.
 List<Person> get people;
/// Create a copy of CleaningOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningOverviewCopyWith<CleaningOverview> get copyWith => _$CleaningOverviewCopyWithImpl<CleaningOverview>(this as CleaningOverview, _$identity);

  /// Serializes this CleaningOverview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningOverview&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other.plans, plans)&&const DeepCollectionEquality().equals(other.tallies, tallies)&&const DeepCollectionEquality().equals(other.people, people));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,today,const DeepCollectionEquality().hash(plans),const DeepCollectionEquality().hash(tallies),const DeepCollectionEquality().hash(people));

@override
String toString() {
  return 'CleaningOverview(today: $today, plans: $plans, tallies: $tallies, people: $people)';
}


}

/// @nodoc
abstract mixin class $CleaningOverviewCopyWith<$Res>  {
  factory $CleaningOverviewCopyWith(CleaningOverview value, $Res Function(CleaningOverview) _then) = _$CleaningOverviewCopyWithImpl;
@useResult
$Res call({
 Date today, List<CleaningPlan> plans, List<Tally> tallies, List<Person> people
});




}
/// @nodoc
class _$CleaningOverviewCopyWithImpl<$Res>
    implements $CleaningOverviewCopyWith<$Res> {
  _$CleaningOverviewCopyWithImpl(this._self, this._then);

  final CleaningOverview _self;
  final $Res Function(CleaningOverview) _then;

/// Create a copy of CleaningOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? today = null,Object? plans = null,Object? tallies = null,Object? people = null,}) {
  return _then(_self.copyWith(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as Date,plans: null == plans ? _self.plans : plans // ignore: cast_nullable_to_non_nullable
as List<CleaningPlan>,tallies: null == tallies ? _self.tallies : tallies // ignore: cast_nullable_to_non_nullable
as List<Tally>,people: null == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as List<Person>,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningOverview].
extension CleaningOverviewPatterns on CleaningOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningOverview value)  $default,){
final _that = this;
switch (_that) {
case _CleaningOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningOverview value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Date today,  List<CleaningPlan> plans,  List<Tally> tallies,  List<Person> people)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningOverview() when $default != null:
return $default(_that.today,_that.plans,_that.tallies,_that.people);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Date today,  List<CleaningPlan> plans,  List<Tally> tallies,  List<Person> people)  $default,) {final _that = this;
switch (_that) {
case _CleaningOverview():
return $default(_that.today,_that.plans,_that.tallies,_that.people);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Date today,  List<CleaningPlan> plans,  List<Tally> tallies,  List<Person> people)?  $default,) {final _that = this;
switch (_that) {
case _CleaningOverview() when $default != null:
return $default(_that.today,_that.plans,_that.tallies,_that.people);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningOverview implements CleaningOverview {
  const _CleaningOverview({required this.today, required final  List<CleaningPlan> plans, required final  List<Tally> tallies, required final  List<Person> people}): _plans = plans,_tallies = tallies,_people = people;
  factory _CleaningOverview.fromJson(Map<String, dynamic> json) => _$CleaningOverviewFromJson(json);

/// Today in the flat's time zone; `state` is relative to it.
@override final  Date today;
/// In the order they were created.
 final  List<CleaningPlan> _plans;
/// In the order they were created.
@override List<CleaningPlan> get plans {
  if (_plans is EqualUnmodifiableListView) return _plans;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_plans);
}

/// Tally lists (Strichliste), in the order they were created.
 final  List<Tally> _tallies;
/// Tally lists (Strichliste), in the order they were created.
@override List<Tally> get tallies {
  if (_tallies is EqualUnmodifiableListView) return _tallies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tallies);
}

/// Everyone who was ever in the flat, for names of past doers.
 final  List<Person> _people;
/// Everyone who was ever in the flat, for names of past doers.
@override List<Person> get people {
  if (_people is EqualUnmodifiableListView) return _people;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_people);
}


/// Create a copy of CleaningOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningOverviewCopyWith<_CleaningOverview> get copyWith => __$CleaningOverviewCopyWithImpl<_CleaningOverview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningOverviewToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningOverview&&(identical(other.today, today) || other.today == today)&&const DeepCollectionEquality().equals(other._plans, _plans)&&const DeepCollectionEquality().equals(other._tallies, _tallies)&&const DeepCollectionEquality().equals(other._people, _people));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,today,const DeepCollectionEquality().hash(_plans),const DeepCollectionEquality().hash(_tallies),const DeepCollectionEquality().hash(_people));

@override
String toString() {
  return 'CleaningOverview(today: $today, plans: $plans, tallies: $tallies, people: $people)';
}


}

/// @nodoc
abstract mixin class _$CleaningOverviewCopyWith<$Res> implements $CleaningOverviewCopyWith<$Res> {
  factory _$CleaningOverviewCopyWith(_CleaningOverview value, $Res Function(_CleaningOverview) _then) = __$CleaningOverviewCopyWithImpl;
@override @useResult
$Res call({
 Date today, List<CleaningPlan> plans, List<Tally> tallies, List<Person> people
});




}
/// @nodoc
class __$CleaningOverviewCopyWithImpl<$Res>
    implements _$CleaningOverviewCopyWith<$Res> {
  __$CleaningOverviewCopyWithImpl(this._self, this._then);

  final _CleaningOverview _self;
  final $Res Function(_CleaningOverview) _then;

/// Create a copy of CleaningOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? today = null,Object? plans = null,Object? tallies = null,Object? people = null,}) {
  return _then(_CleaningOverview(
today: null == today ? _self.today : today // ignore: cast_nullable_to_non_nullable
as Date,plans: null == plans ? _self._plans : plans // ignore: cast_nullable_to_non_nullable
as List<CleaningPlan>,tallies: null == tallies ? _self._tallies : tallies // ignore: cast_nullable_to_non_nullable
as List<Tally>,people: null == people ? _self._people : people // ignore: cast_nullable_to_non_nullable
as List<Person>,
  ));
}


}

// dart format on
