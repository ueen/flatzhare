// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_task_input.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningTaskInput {

 String get name; TaskSchedule get schedule; int get weight;@JsonKey(name: 'every_weeks') int get everyWeeks;/// An existing task of this plan; null or missing adds a task.
 String? get id;/// Required for `interval`.
@JsonKey(name: 'interval_days') int? get intervalDays;/// Required for `weekdays`.
 List<int>? get weekdays;/// Sets the next due date (for `weekdays`: the first matching day on or after it; it also.
/// starts the week count). Not in the past. Missing: today for a new task; an existing task.
/// keeps its due date unless its schedule changes.
///
@JsonKey(name: 'next_due') Date? get nextDue;
/// Create a copy of CleaningTaskInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningTaskInputCopyWith<CleaningTaskInput> get copyWith => _$CleaningTaskInputCopyWithImpl<CleaningTaskInput>(this as CleaningTaskInput, _$identity);

  /// Serializes this CleaningTaskInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningTaskInput&&(identical(other.name, name) || other.name == name)&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.everyWeeks, everyWeeks) || other.everyWeeks == everyWeeks)&&(identical(other.id, id) || other.id == id)&&(identical(other.intervalDays, intervalDays) || other.intervalDays == intervalDays)&&const DeepCollectionEquality().equals(other.weekdays, weekdays)&&(identical(other.nextDue, nextDue) || other.nextDue == nextDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,schedule,weight,everyWeeks,id,intervalDays,const DeepCollectionEquality().hash(weekdays),nextDue);

@override
String toString() {
  return 'CleaningTaskInput(name: $name, schedule: $schedule, weight: $weight, everyWeeks: $everyWeeks, id: $id, intervalDays: $intervalDays, weekdays: $weekdays, nextDue: $nextDue)';
}


}

/// @nodoc
abstract mixin class $CleaningTaskInputCopyWith<$Res>  {
  factory $CleaningTaskInputCopyWith(CleaningTaskInput value, $Res Function(CleaningTaskInput) _then) = _$CleaningTaskInputCopyWithImpl;
@useResult
$Res call({
 String name, TaskSchedule schedule, int weight,@JsonKey(name: 'every_weeks') int everyWeeks, String? id,@JsonKey(name: 'interval_days') int? intervalDays, List<int>? weekdays,@JsonKey(name: 'next_due') Date? nextDue
});




}
/// @nodoc
class _$CleaningTaskInputCopyWithImpl<$Res>
    implements $CleaningTaskInputCopyWith<$Res> {
  _$CleaningTaskInputCopyWithImpl(this._self, this._then);

  final CleaningTaskInput _self;
  final $Res Function(CleaningTaskInput) _then;

/// Create a copy of CleaningTaskInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? schedule = null,Object? weight = null,Object? everyWeeks = null,Object? id = freezed,Object? intervalDays = freezed,Object? weekdays = freezed,Object? nextDue = freezed,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as TaskSchedule,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as int,everyWeeks: null == everyWeeks ? _self.everyWeeks : everyWeeks // ignore: cast_nullable_to_non_nullable
as int,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,intervalDays: freezed == intervalDays ? _self.intervalDays : intervalDays // ignore: cast_nullable_to_non_nullable
as int?,weekdays: freezed == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>?,nextDue: freezed == nextDue ? _self.nextDue : nextDue // ignore: cast_nullable_to_non_nullable
as Date?,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningTaskInput].
extension CleaningTaskInputPatterns on CleaningTaskInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningTaskInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningTaskInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningTaskInput value)  $default,){
final _that = this;
switch (_that) {
case _CleaningTaskInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningTaskInput value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningTaskInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  TaskSchedule schedule,  int weight, @JsonKey(name: 'every_weeks')  int everyWeeks,  String? id, @JsonKey(name: 'interval_days')  int? intervalDays,  List<int>? weekdays, @JsonKey(name: 'next_due')  Date? nextDue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningTaskInput() when $default != null:
return $default(_that.name,_that.schedule,_that.weight,_that.everyWeeks,_that.id,_that.intervalDays,_that.weekdays,_that.nextDue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  TaskSchedule schedule,  int weight, @JsonKey(name: 'every_weeks')  int everyWeeks,  String? id, @JsonKey(name: 'interval_days')  int? intervalDays,  List<int>? weekdays, @JsonKey(name: 'next_due')  Date? nextDue)  $default,) {final _that = this;
switch (_that) {
case _CleaningTaskInput():
return $default(_that.name,_that.schedule,_that.weight,_that.everyWeeks,_that.id,_that.intervalDays,_that.weekdays,_that.nextDue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  TaskSchedule schedule,  int weight, @JsonKey(name: 'every_weeks')  int everyWeeks,  String? id, @JsonKey(name: 'interval_days')  int? intervalDays,  List<int>? weekdays, @JsonKey(name: 'next_due')  Date? nextDue)?  $default,) {final _that = this;
switch (_that) {
case _CleaningTaskInput() when $default != null:
return $default(_that.name,_that.schedule,_that.weight,_that.everyWeeks,_that.id,_that.intervalDays,_that.weekdays,_that.nextDue);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningTaskInput implements CleaningTaskInput {
  const _CleaningTaskInput({required this.name, required this.schedule, this.weight = 1, @JsonKey(name: 'every_weeks') this.everyWeeks = 1, this.id, @JsonKey(name: 'interval_days') this.intervalDays, final  List<int>? weekdays, @JsonKey(name: 'next_due') this.nextDue}): _weekdays = weekdays;
  factory _CleaningTaskInput.fromJson(Map<String, dynamic> json) => _$CleaningTaskInputFromJson(json);

@override final  String name;
@override final  TaskSchedule schedule;
@override@JsonKey() final  int weight;
@override@JsonKey(name: 'every_weeks') final  int everyWeeks;
/// An existing task of this plan; null or missing adds a task.
@override final  String? id;
/// Required for `interval`.
@override@JsonKey(name: 'interval_days') final  int? intervalDays;
/// Required for `weekdays`.
 final  List<int>? _weekdays;
/// Required for `weekdays`.
@override List<int>? get weekdays {
  final value = _weekdays;
  if (value == null) return null;
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Sets the next due date (for `weekdays`: the first matching day on or after it; it also.
/// starts the week count). Not in the past. Missing: today for a new task; an existing task.
/// keeps its due date unless its schedule changes.
///
@override@JsonKey(name: 'next_due') final  Date? nextDue;

/// Create a copy of CleaningTaskInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningTaskInputCopyWith<_CleaningTaskInput> get copyWith => __$CleaningTaskInputCopyWithImpl<_CleaningTaskInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningTaskInputToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningTaskInput&&(identical(other.name, name) || other.name == name)&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.everyWeeks, everyWeeks) || other.everyWeeks == everyWeeks)&&(identical(other.id, id) || other.id == id)&&(identical(other.intervalDays, intervalDays) || other.intervalDays == intervalDays)&&const DeepCollectionEquality().equals(other._weekdays, _weekdays)&&(identical(other.nextDue, nextDue) || other.nextDue == nextDue));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,schedule,weight,everyWeeks,id,intervalDays,const DeepCollectionEquality().hash(_weekdays),nextDue);

@override
String toString() {
  return 'CleaningTaskInput(name: $name, schedule: $schedule, weight: $weight, everyWeeks: $everyWeeks, id: $id, intervalDays: $intervalDays, weekdays: $weekdays, nextDue: $nextDue)';
}


}

/// @nodoc
abstract mixin class _$CleaningTaskInputCopyWith<$Res> implements $CleaningTaskInputCopyWith<$Res> {
  factory _$CleaningTaskInputCopyWith(_CleaningTaskInput value, $Res Function(_CleaningTaskInput) _then) = __$CleaningTaskInputCopyWithImpl;
@override @useResult
$Res call({
 String name, TaskSchedule schedule, int weight,@JsonKey(name: 'every_weeks') int everyWeeks, String? id,@JsonKey(name: 'interval_days') int? intervalDays, List<int>? weekdays,@JsonKey(name: 'next_due') Date? nextDue
});




}
/// @nodoc
class __$CleaningTaskInputCopyWithImpl<$Res>
    implements _$CleaningTaskInputCopyWith<$Res> {
  __$CleaningTaskInputCopyWithImpl(this._self, this._then);

  final _CleaningTaskInput _self;
  final $Res Function(_CleaningTaskInput) _then;

/// Create a copy of CleaningTaskInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? schedule = null,Object? weight = null,Object? everyWeeks = null,Object? id = freezed,Object? intervalDays = freezed,Object? weekdays = freezed,Object? nextDue = freezed,}) {
  return _then(_CleaningTaskInput(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as TaskSchedule,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as int,everyWeeks: null == everyWeeks ? _self.everyWeeks : everyWeeks // ignore: cast_nullable_to_non_nullable
as int,id: freezed == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String?,intervalDays: freezed == intervalDays ? _self.intervalDays : intervalDays // ignore: cast_nullable_to_non_nullable
as int?,weekdays: freezed == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>?,nextDue: freezed == nextDue ? _self.nextDue : nextDue // ignore: cast_nullable_to_non_nullable
as Date?,
  ));
}


}

// dart format on
