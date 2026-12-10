// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'backup_todo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$BackupTodo {

 String get text;@JsonKey(name: 'created_by') String? get createdBy; bool get priority;
/// Create a copy of BackupTodo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BackupTodoCopyWith<BackupTodo> get copyWith => _$BackupTodoCopyWithImpl<BackupTodo>(this as BackupTodo, _$identity);

  /// Serializes this BackupTodo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BackupTodo&&(identical(other.text, text) || other.text == text)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.priority, priority) || other.priority == priority));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,createdBy,priority);

@override
String toString() {
  return 'BackupTodo(text: $text, createdBy: $createdBy, priority: $priority)';
}


}

/// @nodoc
abstract mixin class $BackupTodoCopyWith<$Res>  {
  factory $BackupTodoCopyWith(BackupTodo value, $Res Function(BackupTodo) _then) = _$BackupTodoCopyWithImpl;
@useResult
$Res call({
 String text,@JsonKey(name: 'created_by') String? createdBy, bool priority
});




}
/// @nodoc
class _$BackupTodoCopyWithImpl<$Res>
    implements $BackupTodoCopyWith<$Res> {
  _$BackupTodoCopyWithImpl(this._self, this._then);

  final BackupTodo _self;
  final $Res Function(BackupTodo) _then;

/// Create a copy of BackupTodo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? createdBy = freezed,Object? priority = null,}) {
  return _then(_self.copyWith(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BackupTodo].
extension BackupTodoPatterns on BackupTodo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BackupTodo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BackupTodo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BackupTodo value)  $default,){
final _that = this;
switch (_that) {
case _BackupTodo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BackupTodo value)?  $default,){
final _that = this;
switch (_that) {
case _BackupTodo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text, @JsonKey(name: 'created_by')  String? createdBy,  bool priority)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BackupTodo() when $default != null:
return $default(_that.text,_that.createdBy,_that.priority);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text, @JsonKey(name: 'created_by')  String? createdBy,  bool priority)  $default,) {final _that = this;
switch (_that) {
case _BackupTodo():
return $default(_that.text,_that.createdBy,_that.priority);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text, @JsonKey(name: 'created_by')  String? createdBy,  bool priority)?  $default,) {final _that = this;
switch (_that) {
case _BackupTodo() when $default != null:
return $default(_that.text,_that.createdBy,_that.priority);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BackupTodo implements BackupTodo {
  const _BackupTodo({required this.text, @JsonKey(name: 'created_by') this.createdBy, this.priority = false});
  factory _BackupTodo.fromJson(Map<String, dynamic> json) => _$BackupTodoFromJson(json);

@override final  String text;
@override@JsonKey(name: 'created_by') final  String? createdBy;
@override@JsonKey() final  bool priority;

/// Create a copy of BackupTodo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BackupTodoCopyWith<_BackupTodo> get copyWith => __$BackupTodoCopyWithImpl<_BackupTodo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BackupTodoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _BackupTodo&&(identical(other.text, text) || other.text == text)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.priority, priority) || other.priority == priority));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,text,createdBy,priority);

@override
String toString() {
  return 'BackupTodo(text: $text, createdBy: $createdBy, priority: $priority)';
}


}

/// @nodoc
abstract mixin class _$BackupTodoCopyWith<$Res> implements $BackupTodoCopyWith<$Res> {
  factory _$BackupTodoCopyWith(_BackupTodo value, $Res Function(_BackupTodo) _then) = __$BackupTodoCopyWithImpl;
@override @useResult
$Res call({
 String text,@JsonKey(name: 'created_by') String? createdBy, bool priority
});




}
/// @nodoc
class __$BackupTodoCopyWithImpl<$Res>
    implements _$BackupTodoCopyWith<$Res> {
  __$BackupTodoCopyWithImpl(this._self, this._then);

  final _BackupTodo _self;
  final $Res Function(_BackupTodo) _then;

/// Create a copy of BackupTodo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? createdBy = freezed,Object? priority = null,}) {
  return _then(_BackupTodo(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,createdBy: freezed == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
