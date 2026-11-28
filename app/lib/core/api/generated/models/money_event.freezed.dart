// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'money_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MoneyEvent {

 String get id; DateTime get at;/// The member, or null when the server booked a fixed cost.
 String? get by; MoneyAction get action; String? get title;@JsonKey(name: 'amount_cents') int? get amountCents;/// For edits, the amount before.
@JsonKey(name: 'previous_amount_cents') int? get previousAmountCents;/// For settlements.
@JsonKey(name: 'from_id') String? get fromId;/// For settlements.
@JsonKey(name: 'to_id') String? get toId;
/// Create a copy of MoneyEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MoneyEventCopyWith<MoneyEvent> get copyWith => _$MoneyEventCopyWithImpl<MoneyEvent>(this as MoneyEvent, _$identity);

  /// Serializes this MoneyEvent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MoneyEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.by, by) || other.by == by)&&(identical(other.action, action) || other.action == action)&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.previousAmountCents, previousAmountCents) || other.previousAmountCents == previousAmountCents)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,at,by,action,title,amountCents,previousAmountCents,fromId,toId);

@override
String toString() {
  return 'MoneyEvent(id: $id, at: $at, by: $by, action: $action, title: $title, amountCents: $amountCents, previousAmountCents: $previousAmountCents, fromId: $fromId, toId: $toId)';
}


}

/// @nodoc
abstract mixin class $MoneyEventCopyWith<$Res>  {
  factory $MoneyEventCopyWith(MoneyEvent value, $Res Function(MoneyEvent) _then) = _$MoneyEventCopyWithImpl;
@useResult
$Res call({
 String id, DateTime at, String? by, MoneyAction action, String? title,@JsonKey(name: 'amount_cents') int? amountCents,@JsonKey(name: 'previous_amount_cents') int? previousAmountCents,@JsonKey(name: 'from_id') String? fromId,@JsonKey(name: 'to_id') String? toId
});




}
/// @nodoc
class _$MoneyEventCopyWithImpl<$Res>
    implements $MoneyEventCopyWith<$Res> {
  _$MoneyEventCopyWithImpl(this._self, this._then);

  final MoneyEvent _self;
  final $Res Function(MoneyEvent) _then;

/// Create a copy of MoneyEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? at = null,Object? by = freezed,Object? action = null,Object? title = freezed,Object? amountCents = freezed,Object? previousAmountCents = freezed,Object? fromId = freezed,Object? toId = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,by: freezed == by ? _self.by : by // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as MoneyAction,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,previousAmountCents: freezed == previousAmountCents ? _self.previousAmountCents : previousAmountCents // ignore: cast_nullable_to_non_nullable
as int?,fromId: freezed == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String?,toId: freezed == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MoneyEvent].
extension MoneyEventPatterns on MoneyEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MoneyEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MoneyEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MoneyEvent value)  $default,){
final _that = this;
switch (_that) {
case _MoneyEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MoneyEvent value)?  $default,){
final _that = this;
switch (_that) {
case _MoneyEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  DateTime at,  String? by,  MoneyAction action,  String? title, @JsonKey(name: 'amount_cents')  int? amountCents, @JsonKey(name: 'previous_amount_cents')  int? previousAmountCents, @JsonKey(name: 'from_id')  String? fromId, @JsonKey(name: 'to_id')  String? toId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MoneyEvent() when $default != null:
return $default(_that.id,_that.at,_that.by,_that.action,_that.title,_that.amountCents,_that.previousAmountCents,_that.fromId,_that.toId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  DateTime at,  String? by,  MoneyAction action,  String? title, @JsonKey(name: 'amount_cents')  int? amountCents, @JsonKey(name: 'previous_amount_cents')  int? previousAmountCents, @JsonKey(name: 'from_id')  String? fromId, @JsonKey(name: 'to_id')  String? toId)  $default,) {final _that = this;
switch (_that) {
case _MoneyEvent():
return $default(_that.id,_that.at,_that.by,_that.action,_that.title,_that.amountCents,_that.previousAmountCents,_that.fromId,_that.toId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  DateTime at,  String? by,  MoneyAction action,  String? title, @JsonKey(name: 'amount_cents')  int? amountCents, @JsonKey(name: 'previous_amount_cents')  int? previousAmountCents, @JsonKey(name: 'from_id')  String? fromId, @JsonKey(name: 'to_id')  String? toId)?  $default,) {final _that = this;
switch (_that) {
case _MoneyEvent() when $default != null:
return $default(_that.id,_that.at,_that.by,_that.action,_that.title,_that.amountCents,_that.previousAmountCents,_that.fromId,_that.toId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _MoneyEvent implements MoneyEvent {
  const _MoneyEvent({required this.id, required this.at, required this.by, required this.action, required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'previous_amount_cents') required this.previousAmountCents, @JsonKey(name: 'from_id') required this.fromId, @JsonKey(name: 'to_id') required this.toId});
  factory _MoneyEvent.fromJson(Map<String, dynamic> json) => _$MoneyEventFromJson(json);

@override final  String id;
@override final  DateTime at;
/// The member, or null when the server booked a fixed cost.
@override final  String? by;
@override final  MoneyAction action;
@override final  String? title;
@override@JsonKey(name: 'amount_cents') final  int? amountCents;
/// For edits, the amount before.
@override@JsonKey(name: 'previous_amount_cents') final  int? previousAmountCents;
/// For settlements.
@override@JsonKey(name: 'from_id') final  String? fromId;
/// For settlements.
@override@JsonKey(name: 'to_id') final  String? toId;

/// Create a copy of MoneyEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MoneyEventCopyWith<_MoneyEvent> get copyWith => __$MoneyEventCopyWithImpl<_MoneyEvent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$MoneyEventToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MoneyEvent&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.by, by) || other.by == by)&&(identical(other.action, action) || other.action == action)&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.previousAmountCents, previousAmountCents) || other.previousAmountCents == previousAmountCents)&&(identical(other.fromId, fromId) || other.fromId == fromId)&&(identical(other.toId, toId) || other.toId == toId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,at,by,action,title,amountCents,previousAmountCents,fromId,toId);

@override
String toString() {
  return 'MoneyEvent(id: $id, at: $at, by: $by, action: $action, title: $title, amountCents: $amountCents, previousAmountCents: $previousAmountCents, fromId: $fromId, toId: $toId)';
}


}

/// @nodoc
abstract mixin class _$MoneyEventCopyWith<$Res> implements $MoneyEventCopyWith<$Res> {
  factory _$MoneyEventCopyWith(_MoneyEvent value, $Res Function(_MoneyEvent) _then) = __$MoneyEventCopyWithImpl;
@override @useResult
$Res call({
 String id, DateTime at, String? by, MoneyAction action, String? title,@JsonKey(name: 'amount_cents') int? amountCents,@JsonKey(name: 'previous_amount_cents') int? previousAmountCents,@JsonKey(name: 'from_id') String? fromId,@JsonKey(name: 'to_id') String? toId
});




}
/// @nodoc
class __$MoneyEventCopyWithImpl<$Res>
    implements _$MoneyEventCopyWith<$Res> {
  __$MoneyEventCopyWithImpl(this._self, this._then);

  final _MoneyEvent _self;
  final $Res Function(_MoneyEvent) _then;

/// Create a copy of MoneyEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? at = null,Object? by = freezed,Object? action = null,Object? title = freezed,Object? amountCents = freezed,Object? previousAmountCents = freezed,Object? fromId = freezed,Object? toId = freezed,}) {
  return _then(_MoneyEvent(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,by: freezed == by ? _self.by : by // ignore: cast_nullable_to_non_nullable
as String?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as MoneyAction,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,amountCents: freezed == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int?,previousAmountCents: freezed == previousAmountCents ? _self.previousAmountCents : previousAmountCents // ignore: cast_nullable_to_non_nullable
as int?,fromId: freezed == fromId ? _self.fromId : fromId // ignore: cast_nullable_to_non_nullable
as String?,toId: freezed == toId ? _self.toId : toId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
