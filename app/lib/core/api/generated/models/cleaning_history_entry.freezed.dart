// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_history_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningHistoryEntry {

/// The completion id.
 String get id;@JsonKey(name: 'plan_name') String get planName;@JsonKey(name: 'task_name') String get taskName;/// Who did it.
@JsonKey(name: 'member_id') String get memberId;@JsonKey(name: 'done_on') Date get doneOn;/// A small task (counts a third).
 bool get small;/// Rotation only, set when someone did a task assigned to another member.
@JsonKey(name: 'for_member_id') String? get forMemberId;
/// Create a copy of CleaningHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningHistoryEntryCopyWith<CleaningHistoryEntry> get copyWith => _$CleaningHistoryEntryCopyWithImpl<CleaningHistoryEntry>(this as CleaningHistoryEntry, _$identity);

  /// Serializes this CleaningHistoryEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningHistoryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.taskName, taskName) || other.taskName == taskName)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.doneOn, doneOn) || other.doneOn == doneOn)&&(identical(other.small, small) || other.small == small)&&(identical(other.forMemberId, forMemberId) || other.forMemberId == forMemberId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,planName,taskName,memberId,doneOn,small,forMemberId);

@override
String toString() {
  return 'CleaningHistoryEntry(id: $id, planName: $planName, taskName: $taskName, memberId: $memberId, doneOn: $doneOn, small: $small, forMemberId: $forMemberId)';
}


}

/// @nodoc
abstract mixin class $CleaningHistoryEntryCopyWith<$Res>  {
  factory $CleaningHistoryEntryCopyWith(CleaningHistoryEntry value, $Res Function(CleaningHistoryEntry) _then) = _$CleaningHistoryEntryCopyWithImpl;
@useResult
$Res call({
 String id,@JsonKey(name: 'plan_name') String planName,@JsonKey(name: 'task_name') String taskName,@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'done_on') Date doneOn, bool small,@JsonKey(name: 'for_member_id') String? forMemberId
});




}
/// @nodoc
class _$CleaningHistoryEntryCopyWithImpl<$Res>
    implements $CleaningHistoryEntryCopyWith<$Res> {
  _$CleaningHistoryEntryCopyWithImpl(this._self, this._then);

  final CleaningHistoryEntry _self;
  final $Res Function(CleaningHistoryEntry) _then;

/// Create a copy of CleaningHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? planName = null,Object? taskName = null,Object? memberId = null,Object? doneOn = null,Object? small = null,Object? forMemberId = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,taskName: null == taskName ? _self.taskName : taskName // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,doneOn: null == doneOn ? _self.doneOn : doneOn // ignore: cast_nullable_to_non_nullable
as Date,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as bool,forMemberId: freezed == forMemberId ? _self.forMemberId : forMemberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningHistoryEntry].
extension CleaningHistoryEntryPatterns on CleaningHistoryEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningHistoryEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningHistoryEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningHistoryEntry value)  $default,){
final _that = this;
switch (_that) {
case _CleaningHistoryEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningHistoryEntry value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningHistoryEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'plan_name')  String planName, @JsonKey(name: 'task_name')  String taskName, @JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'done_on')  Date doneOn,  bool small, @JsonKey(name: 'for_member_id')  String? forMemberId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningHistoryEntry() when $default != null:
return $default(_that.id,_that.planName,_that.taskName,_that.memberId,_that.doneOn,_that.small,_that.forMemberId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id, @JsonKey(name: 'plan_name')  String planName, @JsonKey(name: 'task_name')  String taskName, @JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'done_on')  Date doneOn,  bool small, @JsonKey(name: 'for_member_id')  String? forMemberId)  $default,) {final _that = this;
switch (_that) {
case _CleaningHistoryEntry():
return $default(_that.id,_that.planName,_that.taskName,_that.memberId,_that.doneOn,_that.small,_that.forMemberId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id, @JsonKey(name: 'plan_name')  String planName, @JsonKey(name: 'task_name')  String taskName, @JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'done_on')  Date doneOn,  bool small, @JsonKey(name: 'for_member_id')  String? forMemberId)?  $default,) {final _that = this;
switch (_that) {
case _CleaningHistoryEntry() when $default != null:
return $default(_that.id,_that.planName,_that.taskName,_that.memberId,_that.doneOn,_that.small,_that.forMemberId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningHistoryEntry implements CleaningHistoryEntry {
  const _CleaningHistoryEntry({required this.id, @JsonKey(name: 'plan_name') required this.planName, @JsonKey(name: 'task_name') required this.taskName, @JsonKey(name: 'member_id') required this.memberId, @JsonKey(name: 'done_on') required this.doneOn, required this.small, @JsonKey(name: 'for_member_id') this.forMemberId});
  factory _CleaningHistoryEntry.fromJson(Map<String, dynamic> json) => _$CleaningHistoryEntryFromJson(json);

/// The completion id.
@override final  String id;
@override@JsonKey(name: 'plan_name') final  String planName;
@override@JsonKey(name: 'task_name') final  String taskName;
/// Who did it.
@override@JsonKey(name: 'member_id') final  String memberId;
@override@JsonKey(name: 'done_on') final  Date doneOn;
/// A small task (counts a third).
@override final  bool small;
/// Rotation only, set when someone did a task assigned to another member.
@override@JsonKey(name: 'for_member_id') final  String? forMemberId;

/// Create a copy of CleaningHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningHistoryEntryCopyWith<_CleaningHistoryEntry> get copyWith => __$CleaningHistoryEntryCopyWithImpl<_CleaningHistoryEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningHistoryEntryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningHistoryEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.planName, planName) || other.planName == planName)&&(identical(other.taskName, taskName) || other.taskName == taskName)&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.doneOn, doneOn) || other.doneOn == doneOn)&&(identical(other.small, small) || other.small == small)&&(identical(other.forMemberId, forMemberId) || other.forMemberId == forMemberId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,planName,taskName,memberId,doneOn,small,forMemberId);

@override
String toString() {
  return 'CleaningHistoryEntry(id: $id, planName: $planName, taskName: $taskName, memberId: $memberId, doneOn: $doneOn, small: $small, forMemberId: $forMemberId)';
}


}

/// @nodoc
abstract mixin class _$CleaningHistoryEntryCopyWith<$Res> implements $CleaningHistoryEntryCopyWith<$Res> {
  factory _$CleaningHistoryEntryCopyWith(_CleaningHistoryEntry value, $Res Function(_CleaningHistoryEntry) _then) = __$CleaningHistoryEntryCopyWithImpl;
@override @useResult
$Res call({
 String id,@JsonKey(name: 'plan_name') String planName,@JsonKey(name: 'task_name') String taskName,@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'done_on') Date doneOn, bool small,@JsonKey(name: 'for_member_id') String? forMemberId
});




}
/// @nodoc
class __$CleaningHistoryEntryCopyWithImpl<$Res>
    implements _$CleaningHistoryEntryCopyWith<$Res> {
  __$CleaningHistoryEntryCopyWithImpl(this._self, this._then);

  final _CleaningHistoryEntry _self;
  final $Res Function(_CleaningHistoryEntry) _then;

/// Create a copy of CleaningHistoryEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? planName = null,Object? taskName = null,Object? memberId = null,Object? doneOn = null,Object? small = null,Object? forMemberId = freezed,}) {
  return _then(_CleaningHistoryEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,planName: null == planName ? _self.planName : planName // ignore: cast_nullable_to_non_nullable
as String,taskName: null == taskName ? _self.taskName : taskName // ignore: cast_nullable_to_non_nullable
as String,memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,doneOn: null == doneOn ? _self.doneOn : doneOn // ignore: cast_nullable_to_non_nullable
as Date,small: null == small ? _self.small : small // ignore: cast_nullable_to_non_nullable
as bool,forMemberId: freezed == forMemberId ? _self.forMemberId : forMemberId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
