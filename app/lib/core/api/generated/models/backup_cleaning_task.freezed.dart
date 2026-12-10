// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_cleaning_task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupCleaningTask {

 String get name; int? get weekday;@JsonKey(name: 'interval_days') int? get intervalDays; bool get small;
/// Create a copy of BackupCleaningTask
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupCleaningTaskCopyWith<BackupCleaningTask> get copyWith => _$BackupCleaningTaskCopyWithImpl<BackupCleaningTask>(this as BackupCleaningTask, _$identity);

  /// Serializes this BackupCleaningTask to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupCleaningTask&&(identical(other.name, name) || other.name == name)&&(identical(other.weekday, weekday) || other.weekday == weekday)&&(identical(other.intervalDays, intervalDays) || other.intervalDays == intervalDays)&&(identical(other.small, small) || other.small == small));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,weekday,intervalDays,small);

@override
String toString() {
  return 'BackupCleaningTask(name: $name, weekday: $weekday, intervalDays: $intervalDays, small: $small)';
}


}

/// @nodoc
abstract mixin class $BackupCleaningTaskCopyWith<$Res>  {
  factory $BackupCleaningTaskCopyWith(BackupCleaningTask value, $Res Function(BackupCleaningTask) _then) = _$BackupCleaningTaskCopyWithImpl;
@useResult
$Res call({
 String name, int? weekday,@JsonKey(name: 'interval_days') int? intervalDays, bool small
});




}
/// @nodoc
class _$BackupCleaningTaskCopyWithImpl<$Res>
    implements $BackupCleaningTaskCopyWith<$Res> {
  _$BackupCleaningTaskCopyWithImpl(this._self, this._then);

  final BackupCleaningTask _self;
  final $Res Function(BackupCleaningTask) _then;

/// Create a copy of BackupCleaningTask
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? weekday = freezed,Object? intervalDays = freezed,Object? small = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int?,intervalDays: freezed == intervalDays ? _self.intervalDays : intervalDays // ignore: cast_nullable_to_non_nullable
as int?,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupCleaningTask].
extension BackupCleaningTaskPatterns on BackupCleaningTask {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupCleaningTask value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupCleaningTask() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupCleaningTask value)  $default,){
final _that = this;
switch (_that) {
case _BackupCleaningTask():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupCleaningTask value)?  $default,){
final _that = this;
switch (_that) {
case _BackupCleaningTask() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  int? weekday, @JsonKey(name: 'interval_days')  int? intervalDays,  bool small)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupCleaningTask() when $default != null:
return $default(_that.name,_that.weekday,_that.intervalDays,_that.small);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  int? weekday, @JsonKey(name: 'interval_days')  int? intervalDays,  bool small)  $default,) {final _that = this;
switch (_that) {
case _BackupCleaningTask():
return $default(_that.name,_that.weekday,_that.intervalDays,_that.small);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  int? weekday, @JsonKey(name: 'interval_days')  int? intervalDays,  bool small)?  $default,) {final _that = this;
switch (_that) {
case _BackupCleaningTask() when $default != null:
return $default(_that.name,_that.weekday,_that.intervalDays,_that.small);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupCleaningTask implements BackupCleaningTask {
  const _BackupCleaningTask({required this.name, this.weekday, @JsonKey(name: 'interval_days') this.intervalDays, this.small = false});
  factory _BackupCleaningTask.fromJson(Map<String, dynamic> json) => _$BackupCleaningTaskFromJson(json);

@override final  String name;
@override final  int? weekday;
@override@JsonKey(name: 'interval_days') final  int? intervalDays;
@override@JsonKey() final  bool small;

/// Create a copy of BackupCleaningTask
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupCleaningTaskCopyWith<_BackupCleaningTask> get copyWith => __$BackupCleaningTaskCopyWithImpl<_BackupCleaningTask>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupCleaningTaskToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupCleaningTask&&(identical(other.name, name) || other.name == name)&&(identical(other.weekday, weekday) || other.weekday == weekday)&&(identical(other.intervalDays, intervalDays) || other.intervalDays == intervalDays)&&(identical(other.small, small) || other.small == small));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,weekday,intervalDays,small);

@override
String toString() {
  return 'BackupCleaningTask(name: $name, weekday: $weekday, intervalDays: $intervalDays, small: $small)';
}


}

/// @nodoc
abstract mixin class _$BackupCleaningTaskCopyWith<$Res> implements $BackupCleaningTaskCopyWith<$Res> {
  factory _$BackupCleaningTaskCopyWith(_BackupCleaningTask value, $Res Function(_BackupCleaningTask) _then) = __$BackupCleaningTaskCopyWithImpl;
@override @useResult
$Res call({
 String name, int? weekday,@JsonKey(name: 'interval_days') int? intervalDays, bool small
});




}
/// @nodoc
class __$BackupCleaningTaskCopyWithImpl<$Res>
    implements _$BackupCleaningTaskCopyWith<$Res> {
  __$BackupCleaningTaskCopyWithImpl(this._self, this._then);

  final _BackupCleaningTask _self;
  final $Res Function(_BackupCleaningTask) _then;

/// Create a copy of BackupCleaningTask
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? weekday = freezed,Object? intervalDays = freezed,Object? small = null,}) {
  return _then(_BackupCleaningTask(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,weekday: freezed == weekday ? _self.weekday : weekday // ignore: cast_nullable_to_non_nullable
as int?,intervalDays: freezed == intervalDays ? _self.intervalDays : intervalDays // ignore: cast_nullable_to_non_nullable
as int?,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
