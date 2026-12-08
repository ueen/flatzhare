// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'cleaning_history.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CleaningHistory {

/// First day covered.
 Date get from;/// Last day covered (today).
 Date get to;/// Newest first, at most 500.
 List<CleaningHistoryEntry> get entries;/// One per member who did a task or was home while one was done.
 List<CleaningShare> get shares;/// Everyone who was ever in the flat, for names of past doers.
 List<Person> get people;
/// Create a copy of CleaningHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CleaningHistoryCopyWith<CleaningHistory> get copyWith => _$CleaningHistoryCopyWithImpl<CleaningHistory>(this as CleaningHistory, _$identity);

  /// Serializes this CleaningHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CleaningHistory&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&const DeepCollectionEquality().equals(other.entries, entries)&&const DeepCollectionEquality().equals(other.shares, shares)&&const DeepCollectionEquality().equals(other.people, people));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,from,to,const DeepCollectionEquality().hash(entries),const DeepCollectionEquality().hash(shares),const DeepCollectionEquality().hash(people));

@override
String toString() {
  return 'CleaningHistory(from: $from, to: $to, entries: $entries, shares: $shares, people: $people)';
}


}

/// @nodoc
abstract mixin class $CleaningHistoryCopyWith<$Res>  {
  factory $CleaningHistoryCopyWith(CleaningHistory value, $Res Function(CleaningHistory) _then) = _$CleaningHistoryCopyWithImpl;
@useResult
$Res call({
 Date from, Date to, List<CleaningHistoryEntry> entries, List<CleaningShare> shares, List<Person> people
});




}
/// @nodoc
class _$CleaningHistoryCopyWithImpl<$Res>
    implements $CleaningHistoryCopyWith<$Res> {
  _$CleaningHistoryCopyWithImpl(this._self, this._then);

  final CleaningHistory _self;
  final $Res Function(CleaningHistory) _then;

/// Create a copy of CleaningHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? from = null,Object? to = null,Object? entries = null,Object? shares = null,Object? people = null,}) {
  return _then(_self.copyWith(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Date,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as Date,entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<CleaningHistoryEntry>,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as List<CleaningShare>,people: null == people ? _self.people : people // ignore: cast_nullable_to_non_nullable
as List<Person>,
  ));
}

}


/// Adds pattern-matching-related methods to [CleaningHistory].
extension CleaningHistoryPatterns on CleaningHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CleaningHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CleaningHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CleaningHistory value)  $default,){
final _that = this;
switch (_that) {
case _CleaningHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CleaningHistory value)?  $default,){
final _that = this;
switch (_that) {
case _CleaningHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Date from,  Date to,  List<CleaningHistoryEntry> entries,  List<CleaningShare> shares,  List<Person> people)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CleaningHistory() when $default != null:
return $default(_that.from,_that.to,_that.entries,_that.shares,_that.people);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Date from,  Date to,  List<CleaningHistoryEntry> entries,  List<CleaningShare> shares,  List<Person> people)  $default,) {final _that = this;
switch (_that) {
case _CleaningHistory():
return $default(_that.from,_that.to,_that.entries,_that.shares,_that.people);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Date from,  Date to,  List<CleaningHistoryEntry> entries,  List<CleaningShare> shares,  List<Person> people)?  $default,) {final _that = this;
switch (_that) {
case _CleaningHistory() when $default != null:
return $default(_that.from,_that.to,_that.entries,_that.shares,_that.people);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CleaningHistory implements CleaningHistory {
  const _CleaningHistory({required this.from, required this.to, required final  List<CleaningHistoryEntry> entries, required final  List<CleaningShare> shares, required final  List<Person> people}): _entries = entries,_shares = shares,_people = people;
  factory _CleaningHistory.fromJson(Map<String, dynamic> json) => _$CleaningHistoryFromJson(json);

/// First day covered.
@override final  Date from;
/// Last day covered (today).
@override final  Date to;
/// Newest first, at most 500.
 final  List<CleaningHistoryEntry> _entries;
/// Newest first, at most 500.
@override List<CleaningHistoryEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

/// One per member who did a task or was home while one was done.
 final  List<CleaningShare> _shares;
/// One per member who did a task or was home while one was done.
@override List<CleaningShare> get shares {
  if (_shares is EqualUnmodifiableListView) return _shares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_shares);
}

/// Everyone who was ever in the flat, for names of past doers.
 final  List<Person> _people;
/// Everyone who was ever in the flat, for names of past doers.
@override List<Person> get people {
  if (_people is EqualUnmodifiableListView) return _people;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_people);
}


/// Create a copy of CleaningHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CleaningHistoryCopyWith<_CleaningHistory> get copyWith => __$CleaningHistoryCopyWithImpl<_CleaningHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CleaningHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CleaningHistory&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to)&&const DeepCollectionEquality().equals(other._entries, _entries)&&const DeepCollectionEquality().equals(other._shares, _shares)&&const DeepCollectionEquality().equals(other._people, _people));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,from,to,const DeepCollectionEquality().hash(_entries),const DeepCollectionEquality().hash(_shares),const DeepCollectionEquality().hash(_people));

@override
String toString() {
  return 'CleaningHistory(from: $from, to: $to, entries: $entries, shares: $shares, people: $people)';
}


}

/// @nodoc
abstract mixin class _$CleaningHistoryCopyWith<$Res> implements $CleaningHistoryCopyWith<$Res> {
  factory _$CleaningHistoryCopyWith(_CleaningHistory value, $Res Function(_CleaningHistory) _then) = __$CleaningHistoryCopyWithImpl;
@override @useResult
$Res call({
 Date from, Date to, List<CleaningHistoryEntry> entries, List<CleaningShare> shares, List<Person> people
});




}
/// @nodoc
class __$CleaningHistoryCopyWithImpl<$Res>
    implements _$CleaningHistoryCopyWith<$Res> {
  __$CleaningHistoryCopyWithImpl(this._self, this._then);

  final _CleaningHistory _self;
  final $Res Function(_CleaningHistory) _then;

/// Create a copy of CleaningHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? from = null,Object? to = null,Object? entries = null,Object? shares = null,Object? people = null,}) {
  return _then(_CleaningHistory(
from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as Date,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as Date,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<CleaningHistoryEntry>,shares: null == shares ? _self._shares : shares // ignore: cast_nullable_to_non_nullable
as List<CleaningShare>,people: null == people ? _self._people : people // ignore: cast_nullable_to_non_nullable
as List<Person>,
  ));
}


}

// dart format on
