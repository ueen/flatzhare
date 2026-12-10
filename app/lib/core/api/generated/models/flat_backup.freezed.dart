// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flat_backup.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FlatBackup {

 String get format; int get version; List<BackupMember> get members;@JsonKey(name: 'exported_at') DateTime? get exportedAt; BackupFlat? get flat; List<BackupTodo>? get todos; BackupCleaning? get cleaning; BackupMoney? get money;
/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlatBackupCopyWith<FlatBackup> get copyWith => _$FlatBackupCopyWithImpl<FlatBackup>(this as FlatBackup, _$identity);

  /// Serializes this FlatBackup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlatBackup&&(identical(other.format, format) || other.format == format)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other.members, members)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.flat, flat) || other.flat == flat)&&const DeepCollectionEquality().equals(other.todos, todos)&&(identical(other.cleaning, cleaning) || other.cleaning == cleaning)&&(identical(other.money, money) || other.money == money));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,format,version,const DeepCollectionEquality().hash(members),exportedAt,flat,const DeepCollectionEquality().hash(todos),cleaning,money);

@override
String toString() {
  return 'FlatBackup(format: $format, version: $version, members: $members, exportedAt: $exportedAt, flat: $flat, todos: $todos, cleaning: $cleaning, money: $money)';
}


}

/// @nodoc
abstract mixin class $FlatBackupCopyWith<$Res>  {
  factory $FlatBackupCopyWith(FlatBackup value, $Res Function(FlatBackup) _then) = _$FlatBackupCopyWithImpl;
@useResult
$Res call({
 String format, int version, List<BackupMember> members,@JsonKey(name: 'exported_at') DateTime? exportedAt, BackupFlat? flat, List<BackupTodo>? todos, BackupCleaning? cleaning, BackupMoney? money
});


$BackupFlatCopyWith<$Res>? get flat;$BackupCleaningCopyWith<$Res>? get cleaning;$BackupMoneyCopyWith<$Res>? get money;

}
/// @nodoc
class _$FlatBackupCopyWithImpl<$Res>
    implements $FlatBackupCopyWith<$Res> {
  _$FlatBackupCopyWithImpl(this._self, this._then);

  final FlatBackup _self;
  final $Res Function(FlatBackup) _then;

/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? format = null,Object? version = null,Object? members = null,Object? exportedAt = freezed,Object? flat = freezed,Object? todos = freezed,Object? cleaning = freezed,Object? money = freezed,}) {
  return _then(_self.copyWith(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,members: null == members ? _self.members : members // ignore: cast_nullable_to_non_nullable
as List<BackupMember>,exportedAt: freezed == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,flat: freezed == flat ? _self.flat : flat // ignore: cast_nullable_to_non_nullable
as BackupFlat?,todos: freezed == todos ? _self.todos : todos // ignore: cast_nullable_to_non_nullable
as List<BackupTodo>?,cleaning: freezed == cleaning ? _self.cleaning : cleaning // ignore: cast_nullable_to_non_nullable
as BackupCleaning?,money: freezed == money ? _self.money : money // ignore: cast_nullable_to_non_nullable
as BackupMoney?,
  ));
}
/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupFlatCopyWith<$Res>? get flat {
    if (_self.flat == null) {
    return null;
  }

  return $BackupFlatCopyWith<$Res>(_self.flat!, (value) {
    return _then(_self.copyWith(flat: value));
  });
}/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupCleaningCopyWith<$Res>? get cleaning {
    if (_self.cleaning == null) {
    return null;
  }

  return $BackupCleaningCopyWith<$Res>(_self.cleaning!, (value) {
    return _then(_self.copyWith(cleaning: value));
  });
}/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupMoneyCopyWith<$Res>? get money {
    if (_self.money == null) {
    return null;
  }

  return $BackupMoneyCopyWith<$Res>(_self.money!, (value) {
    return _then(_self.copyWith(money: value));
  });
}
}


/// Adds pattern-matching-related methods to [FlatBackup].
extension FlatBackupPatterns on FlatBackup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlatBackup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlatBackup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlatBackup value)  $default,){
final _that = this;
switch (_that) {
case _FlatBackup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlatBackup value)?  $default,){
final _that = this;
switch (_that) {
case _FlatBackup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String format,  int version,  List<BackupMember> members, @JsonKey(name: 'exported_at')  DateTime? exportedAt,  BackupFlat? flat,  List<BackupTodo>? todos,  BackupCleaning? cleaning,  BackupMoney? money)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlatBackup() when $default != null:
return $default(_that.format,_that.version,_that.members,_that.exportedAt,_that.flat,_that.todos,_that.cleaning,_that.money);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String format,  int version,  List<BackupMember> members, @JsonKey(name: 'exported_at')  DateTime? exportedAt,  BackupFlat? flat,  List<BackupTodo>? todos,  BackupCleaning? cleaning,  BackupMoney? money)  $default,) {final _that = this;
switch (_that) {
case _FlatBackup():
return $default(_that.format,_that.version,_that.members,_that.exportedAt,_that.flat,_that.todos,_that.cleaning,_that.money);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String format,  int version,  List<BackupMember> members, @JsonKey(name: 'exported_at')  DateTime? exportedAt,  BackupFlat? flat,  List<BackupTodo>? todos,  BackupCleaning? cleaning,  BackupMoney? money)?  $default,) {final _that = this;
switch (_that) {
case _FlatBackup() when $default != null:
return $default(_that.format,_that.version,_that.members,_that.exportedAt,_that.flat,_that.todos,_that.cleaning,_that.money);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _FlatBackup implements FlatBackup {
  const _FlatBackup({required this.format, required this.version, required final  List<BackupMember> members, @JsonKey(name: 'exported_at') this.exportedAt, this.flat, final  List<BackupTodo>? todos, this.cleaning, this.money}): _members = members,_todos = todos;
  factory _FlatBackup.fromJson(Map<String, dynamic> json) => _$FlatBackupFromJson(json);

@override final  String format;
@override final  int version;
 final  List<BackupMember> _members;
@override List<BackupMember> get members {
  if (_members is EqualUnmodifiableListView) return _members;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_members);
}

@override@JsonKey(name: 'exported_at') final  DateTime? exportedAt;
@override final  BackupFlat? flat;
 final  List<BackupTodo>? _todos;
@override List<BackupTodo>? get todos {
  final value = _todos;
  if (value == null) return null;
  if (_todos is EqualUnmodifiableListView) return _todos;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  BackupCleaning? cleaning;
@override final  BackupMoney? money;

/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlatBackupCopyWith<_FlatBackup> get copyWith => __$FlatBackupCopyWithImpl<_FlatBackup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$FlatBackupToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlatBackup&&(identical(other.format, format) || other.format == format)&&(identical(other.version, version) || other.version == version)&&const DeepCollectionEquality().equals(other._members, _members)&&(identical(other.exportedAt, exportedAt) || other.exportedAt == exportedAt)&&(identical(other.flat, flat) || other.flat == flat)&&const DeepCollectionEquality().equals(other._todos, _todos)&&(identical(other.cleaning, cleaning) || other.cleaning == cleaning)&&(identical(other.money, money) || other.money == money));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,format,version,const DeepCollectionEquality().hash(_members),exportedAt,flat,const DeepCollectionEquality().hash(_todos),cleaning,money);

@override
String toString() {
  return 'FlatBackup(format: $format, version: $version, members: $members, exportedAt: $exportedAt, flat: $flat, todos: $todos, cleaning: $cleaning, money: $money)';
}


}

/// @nodoc
abstract mixin class _$FlatBackupCopyWith<$Res> implements $FlatBackupCopyWith<$Res> {
  factory _$FlatBackupCopyWith(_FlatBackup value, $Res Function(_FlatBackup) _then) = __$FlatBackupCopyWithImpl;
@override @useResult
$Res call({
 String format, int version, List<BackupMember> members,@JsonKey(name: 'exported_at') DateTime? exportedAt, BackupFlat? flat, List<BackupTodo>? todos, BackupCleaning? cleaning, BackupMoney? money
});


@override $BackupFlatCopyWith<$Res>? get flat;@override $BackupCleaningCopyWith<$Res>? get cleaning;@override $BackupMoneyCopyWith<$Res>? get money;

}
/// @nodoc
class __$FlatBackupCopyWithImpl<$Res>
    implements _$FlatBackupCopyWith<$Res> {
  __$FlatBackupCopyWithImpl(this._self, this._then);

  final _FlatBackup _self;
  final $Res Function(_FlatBackup) _then;

/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? format = null,Object? version = null,Object? members = null,Object? exportedAt = freezed,Object? flat = freezed,Object? todos = freezed,Object? cleaning = freezed,Object? money = freezed,}) {
  return _then(_FlatBackup(
format: null == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as int,members: null == members ? _self._members : members // ignore: cast_nullable_to_non_nullable
as List<BackupMember>,exportedAt: freezed == exportedAt ? _self.exportedAt : exportedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,flat: freezed == flat ? _self.flat : flat // ignore: cast_nullable_to_non_nullable
as BackupFlat?,todos: freezed == todos ? _self._todos : todos // ignore: cast_nullable_to_non_nullable
as List<BackupTodo>?,cleaning: freezed == cleaning ? _self.cleaning : cleaning // ignore: cast_nullable_to_non_nullable
as BackupCleaning?,money: freezed == money ? _self.money : money // ignore: cast_nullable_to_non_nullable
as BackupMoney?,
  ));
}

/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupFlatCopyWith<$Res>? get flat {
    if (_self.flat == null) {
    return null;
  }

  return $BackupFlatCopyWith<$Res>(_self.flat!, (value) {
    return _then(_self.copyWith(flat: value));
  });
}/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupCleaningCopyWith<$Res>? get cleaning {
    if (_self.cleaning == null) {
    return null;
  }

  return $BackupCleaningCopyWith<$Res>(_self.cleaning!, (value) {
    return _then(_self.copyWith(cleaning: value));
  });
}/// Create a copy of FlatBackup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BackupMoneyCopyWith<$Res>? get money {
    if (_self.money == null) {
    return null;
  }

  return $BackupMoneyCopyWith<$Res>(_self.money!, (value) {
    return _then(_self.copyWith(money: value));
  });
}
}

// dart format on
