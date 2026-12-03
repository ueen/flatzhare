// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'fixed_cost_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FixedCostRequest {

 String get title;@JsonKey(name: 'amount_cents') int get amountCents;@JsonKey(name: 'paid_by') String get paidBy; bool get active;/// Added to every share each period, e.g. towards a utilities top-up later.
@JsonKey(name: 'buffer_cents') int get bufferCents;/// Member ids; null or missing = everyone. Ignored unless the split mode is equal.
@JsonKey(name: 'split_between') List<String>? get splitBetween; FixedCostInterval? get interval;/// Default the current month.
@JsonKey(name: 'start_month') String? get startMonth;/// Optional breakdown. When given, amount_cents must be the sum of the parts.
 List<FixedCostPart>? get parts;/// Missing = equal.
 CostSplit? get split;
/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FixedCostRequestCopyWith<FixedCostRequest> get copyWith => _$FixedCostRequestCopyWithImpl<FixedCostRequest>(this as FixedCostRequest, _$identity);

  /// Serializes this FixedCostRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FixedCostRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.active, active) || other.active == active)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&const DeepCollectionEquality().equals(other.splitBetween, splitBetween)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.startMonth, startMonth) || other.startMonth == startMonth)&&const DeepCollectionEquality().equals(other.parts, parts)&&(identical(other.split, split) || other.split == split));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,active,bufferCents,const DeepCollectionEquality().hash(splitBetween),interval,startMonth,const DeepCollectionEquality().hash(parts),split);

@override
String toString() {
  return 'FixedCostRequest(title: $title, amountCents: $amountCents, paidBy: $paidBy, active: $active, bufferCents: $bufferCents, splitBetween: $splitBetween, interval: $interval, startMonth: $startMonth, parts: $parts, split: $split)';
}


}

/// @nodoc
abstract mixin class $FixedCostRequestCopyWith<$Res>  {
  factory $FixedCostRequestCopyWith(FixedCostRequest value, $Res Function(FixedCostRequest) _then) = _$FixedCostRequestCopyWithImpl;
@useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy, bool active,@JsonKey(name: 'buffer_cents') int bufferCents,@JsonKey(name: 'split_between') List<String>? splitBetween, FixedCostInterval? interval,@JsonKey(name: 'start_month') String? startMonth, List<FixedCostPart>? parts, CostSplit? split
});


$CostSplitCopyWith<$Res>? get split;

}
/// @nodoc
class _$FixedCostRequestCopyWithImpl<$Res>
    implements $FixedCostRequestCopyWith<$Res> {
  _$FixedCostRequestCopyWithImpl(this._self, this._then);

  final FixedCostRequest _self;
  final $Res Function(FixedCostRequest) _then;

/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? active = null,Object? bufferCents = null,Object? splitBetween = freezed,Object? interval = freezed,Object? startMonth = freezed,Object? parts = freezed,Object? split = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,splitBetween: freezed == splitBetween ? _self.splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>?,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval?,startMonth: freezed == startMonth ? _self.startMonth : startMonth // ignore: cast_nullable_to_non_nullable
as String?,parts: freezed == parts ? _self.parts : parts // ignore: cast_nullable_to_non_nullable
as List<FixedCostPart>?,split: freezed == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit?,
  ));
}
/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res>? get split {
    if (_self.split == null) {
    return null;
  }

  return $CostSplitCopyWith<$Res>(_self.split!, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}


/// Adds pattern-matching-related methods to [FixedCostRequest].
extension FixedCostRequestPatterns on FixedCostRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FixedCostRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FixedCostRequest value)  $default,){
final _that = this;
switch (_that) {
case _FixedCostRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FixedCostRequest value)?  $default,){
final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy,  bool active, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'split_between')  List<String>? splitBetween,  FixedCostInterval? interval, @JsonKey(name: 'start_month')  String? startMonth,  List<FixedCostPart>? parts,  CostSplit? split)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.active,_that.bufferCents,_that.splitBetween,_that.interval,_that.startMonth,_that.parts,_that.split);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy,  bool active, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'split_between')  List<String>? splitBetween,  FixedCostInterval? interval, @JsonKey(name: 'start_month')  String? startMonth,  List<FixedCostPart>? parts,  CostSplit? split)  $default,) {final _that = this;
switch (_that) {
case _FixedCostRequest():
return $default(_that.title,_that.amountCents,_that.paidBy,_that.active,_that.bufferCents,_that.splitBetween,_that.interval,_that.startMonth,_that.parts,_that.split);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title, @JsonKey(name: 'amount_cents')  int amountCents, @JsonKey(name: 'paid_by')  String paidBy,  bool active, @JsonKey(name: 'buffer_cents')  int bufferCents, @JsonKey(name: 'split_between')  List<String>? splitBetween,  FixedCostInterval? interval, @JsonKey(name: 'start_month')  String? startMonth,  List<FixedCostPart>? parts,  CostSplit? split)?  $default,) {final _that = this;
switch (_that) {
case _FixedCostRequest() when $default != null:
return $default(_that.title,_that.amountCents,_that.paidBy,_that.active,_that.bufferCents,_that.splitBetween,_that.interval,_that.startMonth,_that.parts,_that.split);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FixedCostRequest implements FixedCostRequest {
  const _FixedCostRequest({required this.title, @JsonKey(name: 'amount_cents') required this.amountCents, @JsonKey(name: 'paid_by') required this.paidBy, this.active = true, @JsonKey(name: 'buffer_cents') this.bufferCents = 0, @JsonKey(name: 'split_between') final  List<String>? splitBetween, this.interval, @JsonKey(name: 'start_month') this.startMonth, final  List<FixedCostPart>? parts, this.split}): _splitBetween = splitBetween,_parts = parts;
  factory _FixedCostRequest.fromJson(Map<String, dynamic> json) => _$FixedCostRequestFromJson(json);

@override final  String title;
@override@JsonKey(name: 'amount_cents') final  int amountCents;
@override@JsonKey(name: 'paid_by') final  String paidBy;
@override@JsonKey() final  bool active;
/// Added to every share each period, e.g. towards a utilities top-up later.
@override@JsonKey(name: 'buffer_cents') final  int bufferCents;
/// Member ids; null or missing = everyone. Ignored unless the split mode is equal.
 final  List<String>? _splitBetween;
/// Member ids; null or missing = everyone. Ignored unless the split mode is equal.
@override@JsonKey(name: 'split_between') List<String>? get splitBetween {
  final value = _splitBetween;
  if (value == null) return null;
  if (_splitBetween is EqualUnmodifiableListView) return _splitBetween;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  FixedCostInterval? interval;
/// Default the current month.
@override@JsonKey(name: 'start_month') final  String? startMonth;
/// Optional breakdown. When given, amount_cents must be the sum of the parts.
 final  List<FixedCostPart>? _parts;
/// Optional breakdown. When given, amount_cents must be the sum of the parts.
@override List<FixedCostPart>? get parts {
  final value = _parts;
  if (value == null) return null;
  if (_parts is EqualUnmodifiableListView) return _parts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Missing = equal.
@override final  CostSplit? split;

/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FixedCostRequestCopyWith<_FixedCostRequest> get copyWith => __$FixedCostRequestCopyWithImpl<_FixedCostRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FixedCostRequestToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FixedCostRequest&&(identical(other.title, title) || other.title == title)&&(identical(other.amountCents, amountCents) || other.amountCents == amountCents)&&(identical(other.paidBy, paidBy) || other.paidBy == paidBy)&&(identical(other.active, active) || other.active == active)&&(identical(other.bufferCents, bufferCents) || other.bufferCents == bufferCents)&&const DeepCollectionEquality().equals(other._splitBetween, _splitBetween)&&(identical(other.interval, interval) || other.interval == interval)&&(identical(other.startMonth, startMonth) || other.startMonth == startMonth)&&const DeepCollectionEquality().equals(other._parts, _parts)&&(identical(other.split, split) || other.split == split));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,amountCents,paidBy,active,bufferCents,const DeepCollectionEquality().hash(_splitBetween),interval,startMonth,const DeepCollectionEquality().hash(_parts),split);

@override
String toString() {
  return 'FixedCostRequest(title: $title, amountCents: $amountCents, paidBy: $paidBy, active: $active, bufferCents: $bufferCents, splitBetween: $splitBetween, interval: $interval, startMonth: $startMonth, parts: $parts, split: $split)';
}


}

/// @nodoc
abstract mixin class _$FixedCostRequestCopyWith<$Res> implements $FixedCostRequestCopyWith<$Res> {
  factory _$FixedCostRequestCopyWith(_FixedCostRequest value, $Res Function(_FixedCostRequest) _then) = __$FixedCostRequestCopyWithImpl;
@override @useResult
$Res call({
 String title,@JsonKey(name: 'amount_cents') int amountCents,@JsonKey(name: 'paid_by') String paidBy, bool active,@JsonKey(name: 'buffer_cents') int bufferCents,@JsonKey(name: 'split_between') List<String>? splitBetween, FixedCostInterval? interval,@JsonKey(name: 'start_month') String? startMonth, List<FixedCostPart>? parts, CostSplit? split
});


@override $CostSplitCopyWith<$Res>? get split;

}
/// @nodoc
class __$FixedCostRequestCopyWithImpl<$Res>
    implements _$FixedCostRequestCopyWith<$Res> {
  __$FixedCostRequestCopyWithImpl(this._self, this._then);

  final _FixedCostRequest _self;
  final $Res Function(_FixedCostRequest) _then;

/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? amountCents = null,Object? paidBy = null,Object? active = null,Object? bufferCents = null,Object? splitBetween = freezed,Object? interval = freezed,Object? startMonth = freezed,Object? parts = freezed,Object? split = freezed,}) {
  return _then(_FixedCostRequest(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,amountCents: null == amountCents ? _self.amountCents : amountCents // ignore: cast_nullable_to_non_nullable
as int,paidBy: null == paidBy ? _self.paidBy : paidBy // ignore: cast_nullable_to_non_nullable
as String,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,bufferCents: null == bufferCents ? _self.bufferCents : bufferCents // ignore: cast_nullable_to_non_nullable
as int,splitBetween: freezed == splitBetween ? _self._splitBetween : splitBetween // ignore: cast_nullable_to_non_nullable
as List<String>?,interval: freezed == interval ? _self.interval : interval // ignore: cast_nullable_to_non_nullable
as FixedCostInterval?,startMonth: freezed == startMonth ? _self.startMonth : startMonth // ignore: cast_nullable_to_non_nullable
as String?,parts: freezed == parts ? _self._parts : parts // ignore: cast_nullable_to_non_nullable
as List<FixedCostPart>?,split: freezed == split ? _self.split : split // ignore: cast_nullable_to_non_nullable
as CostSplit?,
  ));
}

/// Create a copy of FixedCostRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CostSplitCopyWith<$Res>? get split {
    if (_self.split == null) {
    return null;
  }

  return $CostSplitCopyWith<$Res>(_self.split!, (value) {
    return _then(_self.copyWith(split: value));
  });
}
}

// dart format on
