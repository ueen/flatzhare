// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_plan_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningPlanRequest {

 String get name; CleaningMode get mode; List<CleaningTaskInput> get tasks;
/// Create a copy of CleaningPlanRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningPlanRequestCopyWith<CleaningPlanRequest> get copyWith => _$CleaningPlanRequestCopyWithImpl<CleaningPlanRequest>(this as CleaningPlanRequest, _$identity);

  /// Serializes this CleaningPlanRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningPlanRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other.tasks, tasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,mode,const DeepCollectionEquality().hash(tasks));

@override
String toString() {
  return 'CleaningPlanRequest(name: $name, mode: $mode, tasks: $tasks)';
}


}

/// @nodoc
abstract mixin class $CleaningPlanRequestCopyWith<$Res>  {
  factory $CleaningPlanRequestCopyWith(CleaningPlanRequest value, $Res Function(CleaningPlanRequest) _then) = _$CleaningPlanRequestCopyWithImpl;
@useResult
$Res call({
 String name, CleaningMode mode, List<CleaningTaskInput> tasks
});




}
/// @nodoc
class _$CleaningPlanRequestCopyWithImpl<$Res>
    implements $CleaningPlanRequestCopyWith<$Res> {
  _$CleaningPlanRequestCopyWithImpl(this._self, this._then);

  final CleaningPlanRequest _self;
  final $Res Function(CleaningPlanRequest) _then;

/// Create a copy of CleaningPlanRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? mode = null,Object? tasks = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CleaningMode,tasks: null == tasks ? _self.tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<CleaningTaskInput>,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningPlanRequest].
extension CleaningPlanRequestPatterns on CleaningPlanRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningPlanRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningPlanRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningPlanRequest value)  $default,){
final _that = this;
switch (_that) {
case _CleaningPlanRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningPlanRequest value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningPlanRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  CleaningMode mode,  List<CleaningTaskInput> tasks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningPlanRequest() when $default != null:
return $default(_that.name,_that.mode,_that.tasks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  CleaningMode mode,  List<CleaningTaskInput> tasks)  $default,) {final _that = this;
switch (_that) {
case _CleaningPlanRequest():
return $default(_that.name,_that.mode,_that.tasks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  CleaningMode mode,  List<CleaningTaskInput> tasks)?  $default,) {final _that = this;
switch (_that) {
case _CleaningPlanRequest() when $default != null:
return $default(_that.name,_that.mode,_that.tasks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningPlanRequest implements CleaningPlanRequest {
  const _CleaningPlanRequest({required this.name, required this.mode, required final  List<CleaningTaskInput> tasks}): _tasks = tasks;
  factory _CleaningPlanRequest.fromJson(Map<String, dynamic> json) => _$CleaningPlanRequestFromJson(json);

@override final  String name;
@override final  CleaningMode mode;
 final  List<CleaningTaskInput> _tasks;
@override List<CleaningTaskInput> get tasks {
  if (_tasks is EqualUnmodifiableListView) return _tasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tasks);
}


/// Create a copy of CleaningPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningPlanRequestCopyWith<_CleaningPlanRequest> get copyWith => __$CleaningPlanRequestCopyWithImpl<_CleaningPlanRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningPlanRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningPlanRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.mode, mode) || other.mode == mode)&&const DeepCollectionEquality().equals(other._tasks, _tasks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,mode,const DeepCollectionEquality().hash(_tasks));

@override
String toString() {
  return 'CleaningPlanRequest(name: $name, mode: $mode, tasks: $tasks)';
}


}

/// @nodoc
abstract mixin class _$CleaningPlanRequestCopyWith<$Res> implements $CleaningPlanRequestCopyWith<$Res> {
  factory _$CleaningPlanRequestCopyWith(_CleaningPlanRequest value, $Res Function(_CleaningPlanRequest) _then) = __$CleaningPlanRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, CleaningMode mode, List<CleaningTaskInput> tasks
});




}
/// @nodoc
class __$CleaningPlanRequestCopyWithImpl<$Res>
    implements _$CleaningPlanRequestCopyWith<$Res> {
  __$CleaningPlanRequestCopyWithImpl(this._self, this._then);

  final _CleaningPlanRequest _self;
  final $Res Function(_CleaningPlanRequest) _then;

/// Create a copy of CleaningPlanRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? mode = null,Object? tasks = null,}) {
  return _then(_CleaningPlanRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as CleaningMode,tasks: null == tasks ? _self._tasks : tasks // ignore: cast_nullable_to_non_nullable
as List<CleaningTaskInput>,
  ));
}


}

// dart format on
