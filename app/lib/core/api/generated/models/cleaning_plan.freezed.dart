// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_plan.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningPlan {

 String get id; String get name; CleaningMode get mode;/// In the order of the plan; it doesn't change when a task is done.
 List<CleaningTask> get tasks;@JsonKey(name: 'created_at') DateTime get createdAt;@JsonKey(name: 'updated_at') DateTime get updatedAt;/// Changes when the plan or its task list is edited (not when a task is done).
 int get version;
/// Create a copy of CleaningPlan
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningPlanCopyWith<CleaningPlan> get copyWith => _$CleaningPlanCopyWithImpl<CleaningPlan>(this as CleaningPlan, _$identity);

  /// Serializes this CleaningPlan to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.tasks, tasks)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,mode,const DeepCollectionEquality().hash(tasks),createdAt,updatedAt,version);

@override
String toString() {
  return 'CleaningPlan(id: $id, name: $name, mode: $mode, tasks: $tasks, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class $CleaningPlanCopyWith<$Res>  {
  factory $CleaningPlanCopyWith(CleaningPlan value, $Res Function(CleaningPlan) _then) = _$CleaningPlanCopyWithImpl;
@useResult
$Res call({
 String id, String name, CleaningMode mode, List<CleaningTask> tasks,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class _$CleaningPlanCopyWithImpl<$Res>
    implements $CleaningPlanCopyWith<$Res> {
  _$CleaningPlanCopyWithImpl(this._self, this._then);

  final CleaningPlan _self;
  final $Res Function(CleaningPlan) _then;

/// Create a copy of CleaningPlan
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? mode = null,Object? tasks = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CleaningMode,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<CleaningTask>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningPlan].
extension CleaningPlanPatterns on CleaningPlan {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningPlan value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningPlan() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningPlan value)  $default,){
final _that = this;
switch (_that) {
case _CleaningPlan():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningPlan value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningPlan() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  CleaningMode mode,  List<CleaningTask> tasks, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningPlan() when $default != null:
return $default(_that.id,_that.name,_that.mode,_that.tasks,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  CleaningMode mode,  List<CleaningTask> tasks, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)  $default,) {final _that = this;
switch (_that) {
case _CleaningPlan():
return $default(_that.id,_that.name,_that.mode,_that.tasks,_that.createdAt,_that.updatedAt,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  CleaningMode mode,  List<CleaningTask> tasks, @JsonKey(name: 'created_at')  DateTime createdAt, @JsonKey(name: 'updated_at')  DateTime updatedAt,  int version)?  $default,) {final _that = this;
switch (_that) {
case _CleaningPlan() when $default != null:
return $default(_that.id,_that.name,_that.mode,_that.tasks,_that.createdAt,_that.updatedAt,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningPlan implements CleaningPlan {
  const _CleaningPlan({required this.id, required this.name, required this.mode, required final  List<CleaningTask> tasks, @JsonKey(name: 'created_at') required this.createdAt, @JsonKey(name: 'updated_at') required this.updatedAt, required this.version}): _tasks = tasks;
  factory _CleaningPlan.fromJson(Map<String, dynamic> json) => _$CleaningPlanFromJson(json);

@override final  String id;
@override final  String name;
@override final  CleaningMode mode;
/// In the order of the plan; it doesn't change when a task is done.
 final  List<CleaningTask> _tasks;
/// In the order of the plan; it doesn't change when a task is done.
@override List<CleaningTask> get tasks {
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tasks);
}

@override@JsonKey(name: 'created_at') final  DateTime createdAt;
@override@JsonKey(name: 'updated_at') final  DateTime updatedAt;
/// Changes when the plan or its task list is edited (not when a task is done).
@override final  int version;

/// Create a copy of CleaningPlan
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningPlanCopyWith<_CleaningPlan> get copyWith => __$CleaningPlanCopyWithImpl<_CleaningPlan>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningPlanToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningPlan&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other._tasks, _tasks)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,name,mode,const DeepCollectionEquality().hash(_tasks),createdAt,updatedAt,version);

@override
String toString() {
  return 'CleaningPlan(id: $id, name: $name, mode: $mode, tasks: $tasks, createdAt: $createdAt, updatedAt: $updatedAt, version: $version)';
}


}

/// @nodoc
abstract mixin class _$CleaningPlanCopyWith<$Res> implements $CleaningPlanCopyWith<$Res> {
  factory _$CleaningPlanCopyWith(_CleaningPlan value, $Res Function(_CleaningPlan) _then) = __$CleaningPlanCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, CleaningMode mode, List<CleaningTask> tasks,@JsonKey(name: 'created_at') DateTime createdAt,@JsonKey(name: 'updated_at') DateTime updatedAt, int version
});




}
/// @nodoc
class __$CleaningPlanCopyWithImpl<$Res>
    implements _$CleaningPlanCopyWith<$Res> {
  __$CleaningPlanCopyWithImpl(this._self, this._then);

  final _CleaningPlan _self;
  final $Res Function(_CleaningPlan) _then;

/// Create a copy of CleaningPlan
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? mode = null,Object? tasks = null,Object? createdAt = null,Object? updatedAt = null,Object? version = null,}) {
  return _then(_CleaningPlan(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CleaningMode,tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<CleaningTask>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
