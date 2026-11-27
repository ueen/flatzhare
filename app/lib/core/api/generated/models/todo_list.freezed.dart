// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'todo_list.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TodoList {

 List<Todo> get items;/// Done to-dos are deleted this many days after they were ticked off.
@JsonKey(name: 'done_retention_days') int get doneRetentionDays;
/// Create a copy of TodoList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TodoListCopyWith<TodoList> get copyWith => _$TodoListCopyWithImpl<TodoList>(this as TodoList, _$identity);

  /// Serializes this TodoList to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TodoList&&const DeepCollectionEquality().equals(other.items, items)&&(identical(other.doneRetentionDays, doneRetentionDays) || other.doneRetentionDays == doneRetentionDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(items),doneRetentionDays);

@override
String toString() {
  return 'TodoList(items: $items, doneRetentionDays: $doneRetentionDays)';
}


}

/// @nodoc
abstract mixin class $TodoListCopyWith<$Res>  {
  factory $TodoListCopyWith(TodoList value, $Res Function(TodoList) _then) = _$TodoListCopyWithImpl;
@useResult
$Res call({
 List<Todo> items,@JsonKey(name: 'done_retention_days') int doneRetentionDays
});




}
/// @nodoc
class _$TodoListCopyWithImpl<$Res>
    implements $TodoListCopyWith<$Res> {
  _$TodoListCopyWithImpl(this._self, this._then);

  final TodoList _self;
  final $Res Function(TodoList) _then;

/// Create a copy of TodoList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? doneRetentionDays = null,}) {
  return _then(_self.copyWith(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<Todo>,doneRetentionDays: null == doneRetentionDays ? _self.doneRetentionDays : doneRetentionDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TodoList].
extension TodoListPatterns on TodoList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TodoList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TodoList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TodoList value)  $default,){
final _that = this;
switch (_that) {
case _TodoList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TodoList value)?  $default,){
final _that = this;
switch (_that) {
case _TodoList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Todo> items, @JsonKey(name: 'done_retention_days')  int doneRetentionDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TodoList() when $default != null:
return $default(_that.items,_that.doneRetentionDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Todo> items, @JsonKey(name: 'done_retention_days')  int doneRetentionDays)  $default,) {final _that = this;
switch (_that) {
case _TodoList():
return $default(_that.items,_that.doneRetentionDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Todo> items, @JsonKey(name: 'done_retention_days')  int doneRetentionDays)?  $default,) {final _that = this;
switch (_that) {
case _TodoList() when $default != null:
return $default(_that.items,_that.doneRetentionDays);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TodoList implements TodoList {
  const _TodoList({required final  List<Todo> items, @JsonKey(name: 'done_retention_days') required this.doneRetentionDays}): _items = items;
  factory _TodoList.fromJson(Map<String, dynamic> json) => _$TodoListFromJson(json);

 final  List<Todo> _items;
@override List<Todo> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

/// Done to-dos are deleted this many days after they were ticked off.
@override@JsonKey(name: 'done_retention_days') final  int doneRetentionDays;

/// Create a copy of TodoList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TodoListCopyWith<_TodoList> get copyWith => __$TodoListCopyWithImpl<_TodoList>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TodoListToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TodoList&&const DeepCollectionEquality().equals(other._items, _items)&&(identical(other.doneRetentionDays, doneRetentionDays) || other.doneRetentionDays == doneRetentionDays));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),doneRetentionDays);

@override
String toString() {
  return 'TodoList(items: $items, doneRetentionDays: $doneRetentionDays)';
}


}

/// @nodoc
abstract mixin class _$TodoListCopyWith<$Res> implements $TodoListCopyWith<$Res> {
  factory _$TodoListCopyWith(_TodoList value, $Res Function(_TodoList) _then) = __$TodoListCopyWithImpl;
@override @useResult
$Res call({
 List<Todo> items,@JsonKey(name: 'done_retention_days') int doneRetentionDays
});




}
/// @nodoc
class __$TodoListCopyWithImpl<$Res>
    implements _$TodoListCopyWith<$Res> {
  __$TodoListCopyWithImpl(this._self, this._then);

  final _TodoList _self;
  final $Res Function(_TodoList) _then;

/// Create a copy of TodoList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? doneRetentionDays = null,}) {
  return _then(_TodoList(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<Todo>,doneRetentionDays: null == doneRetentionDays ? _self.doneRetentionDays : doneRetentionDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
