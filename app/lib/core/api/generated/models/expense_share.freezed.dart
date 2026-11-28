// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_share.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExpenseShare {

@JsonKey(name: 'member_id') String get memberId;@JsonKey(name: 'share_cents') Cents get shareCents;
/// Create a copy of ExpenseShare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseShareCopyWith<ExpenseShare> get copyWith => _$ExpenseShareCopyWithImpl<ExpenseShare>(this as ExpenseShare, _$identity);

  /// Serializes this ExpenseShare to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseShare&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.shareCents, shareCents) || other.shareCents == shareCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,shareCents);

@override
String toString() {
  return 'ExpenseShare(memberId: $memberId, shareCents: $shareCents)';
}


}

/// @nodoc
abstract mixin class $ExpenseShareCopyWith<$Res>  {
  factory $ExpenseShareCopyWith(ExpenseShare value, $Res Function(ExpenseShare) _then) = _$ExpenseShareCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'share_cents') Cents shareCents
});




}
/// @nodoc
class _$ExpenseShareCopyWithImpl<$Res>
    implements $ExpenseShareCopyWith<$Res> {
  _$ExpenseShareCopyWithImpl(this._self, this._then);

  final ExpenseShare _self;
  final $Res Function(ExpenseShare) _then;

/// Create a copy of ExpenseShare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? memberId = null,Object? shareCents = null,}) {
  return _then(_self.copyWith(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,shareCents: null == shareCents ? _self.shareCents : shareCents // ignore: cast_nullable_to_non_nullable
as Cents,
  ));
}

}


/// Adds pattern-matching-related methods to [ExpenseShare].
extension ExpenseSharePatterns on ExpenseShare {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseShare value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseShare() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseShare value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseShare():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseShare value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseShare() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'share_cents')  Cents shareCents)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseShare() when $default != null:
return $default(_that.memberId,_that.shareCents);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'share_cents')  Cents shareCents)  $default,) {final _that = this;
switch (_that) {
case _ExpenseShare():
return $default(_that.memberId,_that.shareCents);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: 'member_id')  String memberId, @JsonKey(name: 'share_cents')  Cents shareCents)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseShare() when $default != null:
return $default(_that.memberId,_that.shareCents);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExpenseShare implements ExpenseShare {
  const _ExpenseShare({@JsonKey(name: 'member_id') required this.memberId, @JsonKey(name: 'share_cents') required this.shareCents});
  factory _ExpenseShare.fromJson(Map<String, dynamic> json) => _$ExpenseShareFromJson(json);

@override@JsonKey(name: 'member_id') final  String memberId;
@override@JsonKey(name: 'share_cents') final  Cents shareCents;

/// Create a copy of ExpenseShare
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseShareCopyWith<_ExpenseShare> get copyWith => __$ExpenseShareCopyWithImpl<_ExpenseShare>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpenseShareToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseShare&&(identical(other.memberId, memberId) || other.memberId == memberId)&&(identical(other.shareCents, shareCents) || other.shareCents == shareCents));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,memberId,shareCents);

@override
String toString() {
  return 'ExpenseShare(memberId: $memberId, shareCents: $shareCents)';
}


}

/// @nodoc
abstract mixin class _$ExpenseShareCopyWith<$Res> implements $ExpenseShareCopyWith<$Res> {
  factory _$ExpenseShareCopyWith(_ExpenseShare value, $Res Function(_ExpenseShare) _then) = __$ExpenseShareCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: 'member_id') String memberId,@JsonKey(name: 'share_cents') Cents shareCents
});




}
/// @nodoc
class __$ExpenseShareCopyWithImpl<$Res>
    implements _$ExpenseShareCopyWith<$Res> {
  __$ExpenseShareCopyWithImpl(this._self, this._then);

  final _ExpenseShare _self;
  final $Res Function(_ExpenseShare) _then;

/// Create a copy of ExpenseShare
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? memberId = null,Object? shareCents = null,}) {
  return _then(_ExpenseShare(
memberId: null == memberId ? _self.memberId : memberId // ignore: cast_nullable_to_non_nullable
as String,shareCents: null == shareCents ? _self.shareCents : shareCents // ignore: cast_nullable_to_non_nullable
as Cents,
  ));
}


}

// dart format on
