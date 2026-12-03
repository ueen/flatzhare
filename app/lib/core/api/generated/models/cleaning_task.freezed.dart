// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningTask {

 String get id; String get name;/// Effort (1 = quick, 5 = big job). Drives fairness; the app shows it only in the plan editor.
 int get weight; TaskSchedule get schedule;/// For `interval`.
@JsonKey(name: 'interval_days') int? get intervalDays;/// For `weekdays`; ISO weekdays, ascending. Empty for `interval`.
 List<int> get weekdays;/// For `weekdays`.
@JsonKey(name: 'every_weeks') int? get everyWeeks;@JsonKey(name: 'due_on') Date get dueOn; TaskState get state;/// Rotation plans only; null when nobody is home.
@JsonKey(name: 'assignee_id') String? get assigneeId;@JsonKey(name: 'last_done_on') NullableDate get lastDoneOn;/// May have left the flat since; see `people`.
@JsonKey(name: 'last_done_by') String? get lastDoneBy;/// The latest "done", for undo.
@JsonKey(name: 'last_completion_id') String? get lastCompletionId; int get version;
/// Create a copy of CleaningTask
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningTaskCopyWith<CleaningTask> get copyWith => _$CleaningTaskCopyWithImpl<CleaningTask>(this as CleaningTask, _$identity);

  /// Serializes this CleaningTask to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningTask&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.intervalDays, intervalDays) || other.intervalDays == intervalDays)&&const DeepCollectionEquality().equals(other.weekdays, weekdays)&&(identical(other.everyWeeks, everyWeeks) || other.everyWeeks == everyWeeks)&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn)&&(identical(other.state, state) || other.state == state)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.lastDoneOn, lastDoneOn) || other.lastDoneOn == lastDoneOn)&&(identical(other.lastDoneBy, lastDoneBy) || other.lastDoneBy == lastDoneBy)&&(identical(other.lastCompletionId, lastCompletionId) || other.lastCompletionId == lastCompletionId)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,weight,schedule,intervalDays,const DeepCollectionEquality().hash(weekdays),everyWeeks,dueOn,state,assigneeId,lastDoneOn,lastDoneBy,lastCompletionId,version);

@override
String toString() {
  return 'CleaningTask(id: $id, name: $name, weight: $weight, schedule: $schedule, intervalDays: $intervalDays, weekdays: $weekdays, everyWeeks: $everyWeeks, dueOn: $dueOn, state: $state, assigneeId: $assigneeId, lastDoneOn: $lastDoneOn, lastDoneBy: $lastDoneBy, lastCompletionId: $lastCompletionId, version: $version)';
}


}

/// @nodoc
abstract mixin class $CleaningTaskCopyWith<$Res>  {
  factory $CleaningTaskCopyWith(CleaningTask value, $Res Function(CleaningTask) _then) = _$CleaningTaskCopyWithImpl;
@useResult
$Res call({
 String id, String name, int weight, TaskSchedule schedule,@JsonKey(name: 'interval_days') int? intervalDays, List<int> weekdays,@JsonKey(name: 'every_weeks') int? everyWeeks,@JsonKey(name: 'due_on') Date dueOn, TaskState state,@JsonKey(name: 'assignee_id') String? assigneeId,@JsonKey(name: 'last_done_on') NullableDate lastDoneOn,@JsonKey(name: 'last_done_by') String? lastDoneBy,@JsonKey(name: 'last_completion_id') String? lastCompletionId, int version
});




}
/// @nodoc
class _$CleaningTaskCopyWithImpl<$Res>
    implements $CleaningTaskCopyWith<$Res> {
  _$CleaningTaskCopyWithImpl(this._self, this._then);

  final CleaningTask _self;
  final $Res Function(CleaningTask) _then;

/// Create a copy of CleaningTask
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? weight = null,Object? schedule = null,Object? intervalDays = freezed,Object? weekdays = null,Object? everyWeeks = freezed,Object? dueOn = null,Object? state = null,Object? assigneeId = freezed,Object? lastDoneOn = freezed,Object? lastDoneBy = freezed,Object? lastCompletionId = freezed,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as int,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as TaskSchedule,intervalDays: freezed == intervalDays ? _self.intervalDays : intervalDays // ignore: cast_nullable_to_non_nullable
as int?,weekdays: null == weekdays ? _self.weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,everyWeeks: freezed == everyWeeks ? _self.everyWeeks : everyWeeks // ignore: cast_nullable_to_non_nullable
as int?,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as Date,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as TaskState,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,lastDoneOn: freezed == lastDoneOn ? _self.lastDoneOn : lastDoneOn // ignore: cast_nullable_to_non_nullable
as NullableDate,lastDoneBy: freezed == lastDoneBy ? _self.lastDoneBy : lastDoneBy // ignore: cast_nullable_to_non_nullable
as String?,lastCompletionId: freezed == lastCompletionId ? _self.lastCompletionId : lastCompletionId // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningTask].
extension CleaningTaskPatterns on CleaningTask {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningTask value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningTask() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningTask value)  $default,){
final _that = this;
switch (_that) {
case _CleaningTask():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningTask value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningTask() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int weight,  TaskSchedule schedule, @JsonKey(name: 'interval_days')  int? intervalDays,  List<int> weekdays, @JsonKey(name: 'every_weeks')  int? everyWeeks, @JsonKey(name: 'due_on')  Date dueOn,  TaskState state, @JsonKey(name: 'assignee_id')  String? assigneeId, @JsonKey(name: 'last_done_on')  NullableDate lastDoneOn, @JsonKey(name: 'last_done_by')  String? lastDoneBy, @JsonKey(name: 'last_completion_id')  String? lastCompletionId,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningTask() when $default != null:
return $default(_that.id,_that.name,_that.weight,_that.schedule,_that.intervalDays,_that.weekdays,_that.everyWeeks,_that.dueOn,_that.state,_that.assigneeId,_that.lastDoneOn,_that.lastDoneBy,_that.lastCompletionId,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int weight,  TaskSchedule schedule, @JsonKey(name: 'interval_days')  int? intervalDays,  List<int> weekdays, @JsonKey(name: 'every_weeks')  int? everyWeeks, @JsonKey(name: 'due_on')  Date dueOn,  TaskState state, @JsonKey(name: 'assignee_id')  String? assigneeId, @JsonKey(name: 'last_done_on')  NullableDate lastDoneOn, @JsonKey(name: 'last_done_by')  String? lastDoneBy, @JsonKey(name: 'last_completion_id')  String? lastCompletionId,  int version)  $default,) {final _that = this;
switch (_that) {
case _CleaningTask():
return $default(_that.id,_that.name,_that.weight,_that.schedule,_that.intervalDays,_that.weekdays,_that.everyWeeks,_that.dueOn,_that.state,_that.assigneeId,_that.lastDoneOn,_that.lastDoneBy,_that.lastCompletionId,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int weight,  TaskSchedule schedule, @JsonKey(name: 'interval_days')  int? intervalDays,  List<int> weekdays, @JsonKey(name: 'every_weeks')  int? everyWeeks, @JsonKey(name: 'due_on')  Date dueOn,  TaskState state, @JsonKey(name: 'assignee_id')  String? assigneeId, @JsonKey(name: 'last_done_on')  NullableDate lastDoneOn, @JsonKey(name: 'last_done_by')  String? lastDoneBy, @JsonKey(name: 'last_completion_id')  String? lastCompletionId,  int version)?  $default,) {final _that = this;
switch (_that) {
case _CleaningTask() when $default != null:
return $default(_that.id,_that.name,_that.weight,_that.schedule,_that.intervalDays,_that.weekdays,_that.everyWeeks,_that.dueOn,_that.state,_that.assigneeId,_that.lastDoneOn,_that.lastDoneBy,_that.lastCompletionId,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningTask implements CleaningTask {
  const _CleaningTask({required this.id, required this.name, required this.weight, required this.schedule, @JsonKey(name: 'interval_days') required this.intervalDays, required final  List<int> weekdays, @JsonKey(name: 'every_weeks') required this.everyWeeks, @JsonKey(name: 'due_on') required this.dueOn, required this.state, @JsonKey(name: 'assignee_id') required this.assigneeId, @JsonKey(name: 'last_done_on') required this.lastDoneOn, @JsonKey(name: 'last_done_by') required this.lastDoneBy, @JsonKey(name: 'last_completion_id') required this.lastCompletionId, required this.version}): _weekdays = weekdays;
  factory _CleaningTask.fromJson(Map<String, dynamic> json) => _$CleaningTaskFromJson(json);

@override final  String id;
@override final  String name;
/// Effort (1 = quick, 5 = big job). Drives fairness; the app shows it only in the plan editor.
@override final  int weight;
@override final  TaskSchedule schedule;
/// For `interval`.
@override@JsonKey(name: 'interval_days') final  int? intervalDays;
/// For `weekdays`; ISO weekdays, ascending. Empty for `interval`.
 final  List<int> _weekdays;
/// For `weekdays`; ISO weekdays, ascending. Empty for `interval`.
@override List<int> get weekdays {
  if (_weekdays is EqualUnmodifiableListView) return _weekdays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_weekdays);
}

/// For `weekdays`.
@override@JsonKey(name: 'every_weeks') final  int? everyWeeks;
@override@JsonKey(name: 'due_on') final  Date dueOn;
@override final  TaskState state;
/// Rotation plans only; null when nobody is home.
@override@JsonKey(name: 'assignee_id') final  String? assigneeId;
@override@JsonKey(name: 'last_done_on') final  NullableDate lastDoneOn;
/// May have left the flat since; see `people`.
@override@JsonKey(name: 'last_done_by') final  String? lastDoneBy;
/// The latest "done", for undo.
@override@JsonKey(name: 'last_completion_id') final  String? lastCompletionId;
@override final  int version;

/// Create a copy of CleaningTask
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningTaskCopyWith<_CleaningTask> get copyWith => __$CleaningTaskCopyWithImpl<_CleaningTask>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningTaskToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningTask&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.schedule, schedule) || other.schedule == schedule)&&(identical(other.intervalDays, intervalDays) || other.intervalDays == intervalDays)&&const DeepCollectionEquality().equals(other._weekdays, _weekdays)&&(identical(other.everyWeeks, everyWeeks) || other.everyWeeks == everyWeeks)&&(identical(other.dueOn, dueOn) || other.dueOn == dueOn)&&(identical(other.state, state) || other.state == state)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.lastDoneOn, lastDoneOn) || other.lastDoneOn == lastDoneOn)&&(identical(other.lastDoneBy, lastDoneBy) || other.lastDoneBy == lastDoneBy)&&(identical(other.lastCompletionId, lastCompletionId) || other.lastCompletionId == lastCompletionId)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,weight,schedule,intervalDays,const DeepCollectionEquality().hash(_weekdays),everyWeeks,dueOn,state,assigneeId,lastDoneOn,lastDoneBy,lastCompletionId,version);

@override
String toString() {
  return 'CleaningTask(id: $id, name: $name, weight: $weight, schedule: $schedule, intervalDays: $intervalDays, weekdays: $weekdays, everyWeeks: $everyWeeks, dueOn: $dueOn, state: $state, assigneeId: $assigneeId, lastDoneOn: $lastDoneOn, lastDoneBy: $lastDoneBy, lastCompletionId: $lastCompletionId, version: $version)';
}


}

/// @nodoc
abstract mixin class _$CleaningTaskCopyWith<$Res> implements $CleaningTaskCopyWith<$Res> {
  factory _$CleaningTaskCopyWith(_CleaningTask value, $Res Function(_CleaningTask) _then) = __$CleaningTaskCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int weight, TaskSchedule schedule,@JsonKey(name: 'interval_days') int? intervalDays, List<int> weekdays,@JsonKey(name: 'every_weeks') int? everyWeeks,@JsonKey(name: 'due_on') Date dueOn, TaskState state,@JsonKey(name: 'assignee_id') String? assigneeId,@JsonKey(name: 'last_done_on') NullableDate lastDoneOn,@JsonKey(name: 'last_done_by') String? lastDoneBy,@JsonKey(name: 'last_completion_id') String? lastCompletionId, int version
});




}
/// @nodoc
class __$CleaningTaskCopyWithImpl<$Res>
    implements _$CleaningTaskCopyWith<$Res> {
  __$CleaningTaskCopyWithImpl(this._self, this._then);

  final _CleaningTask _self;
  final $Res Function(_CleaningTask) _then;

/// Create a copy of CleaningTask
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? weight = null,Object? schedule = null,Object? intervalDays = freezed,Object? weekdays = null,Object? everyWeeks = freezed,Object? dueOn = null,Object? state = null,Object? assigneeId = freezed,Object? lastDoneOn = freezed,Object? lastDoneBy = freezed,Object? lastCompletionId = freezed,Object? version = null,}) {
  return _then(_CleaningTask(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as int,schedule: null == schedule ? _self.schedule : schedule // ignore: cast_nullable_to_non_nullable
as TaskSchedule,intervalDays: freezed == intervalDays ? _self.intervalDays : intervalDays // ignore: cast_nullable_to_non_nullable
as int?,weekdays: null == weekdays ? _self._weekdays : weekdays // ignore: cast_nullable_to_non_nullable
as List<int>,everyWeeks: freezed == everyWeeks ? _self.everyWeeks : everyWeeks // ignore: cast_nullable_to_non_nullable
as int?,dueOn: null == dueOn ? _self.dueOn : dueOn // ignore: cast_nullable_to_non_nullable
as Date,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as TaskState,assigneeId: freezed == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String?,lastDoneOn: freezed == lastDoneOn ? _self.lastDoneOn : lastDoneOn // ignore: cast_nullable_to_non_nullable
as NullableDate,lastDoneBy: freezed == lastDoneBy ? _self.lastDoneBy : lastDoneBy // ignore: cast_nullable_to_non_nullable
as String?,lastCompletionId: freezed == lastCompletionId ? _self.lastCompletionId : lastCompletionId // ignore: cast_nullable_to_non_nullable
as String?,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
