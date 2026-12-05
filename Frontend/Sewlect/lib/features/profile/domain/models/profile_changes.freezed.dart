// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_changes.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileChanges {

 String? get displayName; DateTime? get birthDate; Sex? get sex; double? get heightCm; double? get weightKg; double? get footLengthCm; double? get averageBudgetPerOutfit; String? get currency; Set<ClearableProfileField> get clear;
/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileChangesCopyWith<ProfileChanges> get copyWith => _$ProfileChangesCopyWithImpl<ProfileChanges>(this as ProfileChanges, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileChanges;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileChanges&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.footLengthCm, _this.footLengthCm) || other.footLengthCm == _this.footLengthCm)&&(identical(other.averageBudgetPerOutfit, _this.averageBudgetPerOutfit) || other.averageBudgetPerOutfit == _this.averageBudgetPerOutfit)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&const DeepCollectionEquality().equals(other.clear, _this.clear));
}


@override
int get hashCode {
  final _this = this as ProfileChanges;
  return Object.hash(runtimeType,_this.displayName,_this.birthDate,_this.sex,_this.heightCm,_this.weightKg,_this.footLengthCm,_this.averageBudgetPerOutfit,_this.currency,const DeepCollectionEquality().hash(_this.clear));
}

@override
String toString() {
  final _this = this as ProfileChanges;
  return 'ProfileChanges(displayName: ${_this.displayName}, birthDate: ${_this.birthDate}, sex: ${_this.sex}, heightCm: ${_this.heightCm}, weightKg: ${_this.weightKg}, footLengthCm: ${_this.footLengthCm}, averageBudgetPerOutfit: ${_this.averageBudgetPerOutfit}, currency: ${_this.currency}, clear: ${_this.clear})';
}


}

/// @nodoc
abstract mixin class $ProfileChangesCopyWith<$Res>  {
  factory $ProfileChangesCopyWith(ProfileChanges value, $Res Function(ProfileChanges) _then) = _$ProfileChangesCopyWithImpl;
@useResult
$Res call({
 String? displayName, DateTime? birthDate, Sex? sex, double? heightCm, double? weightKg, double? footLengthCm, double? averageBudgetPerOutfit, String? currency, Set<ClearableProfileField> clear
});




}
/// @nodoc
class _$ProfileChangesCopyWithImpl<$Res>
    implements $ProfileChangesCopyWith<$Res> {
  _$ProfileChangesCopyWithImpl(this._self, this._then);

  final ProfileChanges _self;
  final $Res Function(ProfileChanges) _then;

/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = freezed,Object? birthDate = freezed,Object? sex = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? footLengthCm = freezed,Object? averageBudgetPerOutfit = freezed,Object? currency = freezed,Object? clear = null,}) {
  return _then(ProfileChanges(
displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,footLengthCm: freezed == footLengthCm ? _self.footLengthCm : footLengthCm // ignore: cast_nullable_to_non_nullable
as double?,averageBudgetPerOutfit: freezed == averageBudgetPerOutfit ? _self.averageBudgetPerOutfit : averageBudgetPerOutfit // ignore: cast_nullable_to_non_nullable
as double?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,clear: null == clear ? _self.clear : clear // ignore: cast_nullable_to_non_nullable
as Set<ClearableProfileField>,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileChanges].
extension ProfileChangesPatterns on ProfileChanges {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileChanges value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileChanges value)  $default,){
final _that = this;
switch (_that) {
case _ProfileChanges():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileChanges value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? displayName,  DateTime? birthDate,  Sex? sex,  double? heightCm,  double? weightKg,  double? footLengthCm,  double? averageBudgetPerOutfit,  String? currency,  Set<ClearableProfileField> clear)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
return $default(_that.displayName,_that.birthDate,_that.sex,_that.heightCm,_that.weightKg,_that.footLengthCm,_that.averageBudgetPerOutfit,_that.currency,_that.clear);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? displayName,  DateTime? birthDate,  Sex? sex,  double? heightCm,  double? weightKg,  double? footLengthCm,  double? averageBudgetPerOutfit,  String? currency,  Set<ClearableProfileField> clear)  $default,) {final _that = this;
switch (_that) {
case _ProfileChanges():
return $default(_that.displayName,_that.birthDate,_that.sex,_that.heightCm,_that.weightKg,_that.footLengthCm,_that.averageBudgetPerOutfit,_that.currency,_that.clear);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? displayName,  DateTime? birthDate,  Sex? sex,  double? heightCm,  double? weightKg,  double? footLengthCm,  double? averageBudgetPerOutfit,  String? currency,  Set<ClearableProfileField> clear)?  $default,) {final _that = this;
switch (_that) {
case _ProfileChanges() when $default != null:
return $default(_that.displayName,_that.birthDate,_that.sex,_that.heightCm,_that.weightKg,_that.footLengthCm,_that.averageBudgetPerOutfit,_that.currency,_that.clear);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileChanges implements ProfileChanges {
  const _ProfileChanges({this.displayName, this.birthDate, this.sex, this.heightCm, this.weightKg, this.footLengthCm, this.averageBudgetPerOutfit, this.currency,  Set<ClearableProfileField> clear = const <ClearableProfileField>{}}): _clear = clear;
  

@override final  String? displayName;
@override final  DateTime? birthDate;
@override final  Sex? sex;
@override final  double? heightCm;
@override final  double? weightKg;
@override final  double? footLengthCm;
@override final  double? averageBudgetPerOutfit;
@override final  String? currency;
 final  Set<ClearableProfileField> _clear;
@override@JsonKey() Set<ClearableProfileField> get clear {
  if (_clear is EqualUnmodifiableSetView) return _clear;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_clear);
}


/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileChangesCopyWith<_ProfileChanges> get copyWith => __$ProfileChangesCopyWithImpl<_ProfileChanges>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileChanges&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.footLengthCm, footLengthCm) || other.footLengthCm == footLengthCm)&&(identical(other.averageBudgetPerOutfit, averageBudgetPerOutfit) || other.averageBudgetPerOutfit == averageBudgetPerOutfit)&&(identical(other.currency, currency) || other.currency == currency)&&const DeepCollectionEquality().equals(other.clear, _clear));
}


@override
int get hashCode {
    return Object.hash(runtimeType,displayName,birthDate,sex,heightCm,weightKg,footLengthCm,averageBudgetPerOutfit,currency,const DeepCollectionEquality().hash(_clear));
}

@override
String toString() {
    return 'ProfileChanges(displayName: $displayName, birthDate: $birthDate, sex: $sex, heightCm: $heightCm, weightKg: $weightKg, footLengthCm: $footLengthCm, averageBudgetPerOutfit: $averageBudgetPerOutfit, currency: $currency, clear: $clear)';
}


}

/// @nodoc
abstract mixin class _$ProfileChangesCopyWith<$Res> implements $ProfileChangesCopyWith<$Res> {
  factory _$ProfileChangesCopyWith(_ProfileChanges value, $Res Function(_ProfileChanges) _then) = __$ProfileChangesCopyWithImpl;
@override @useResult
$Res call({
 String? displayName, DateTime? birthDate, Sex? sex, double? heightCm, double? weightKg, double? footLengthCm, double? averageBudgetPerOutfit, String? currency, Set<ClearableProfileField> clear
});




}
/// @nodoc
class __$ProfileChangesCopyWithImpl<$Res>
    implements _$ProfileChangesCopyWith<$Res> {
  __$ProfileChangesCopyWithImpl(this._self, this._then);

  final _ProfileChanges _self;
  final $Res Function(_ProfileChanges) _then;

/// Create a copy of ProfileChanges
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = freezed,Object? birthDate = freezed,Object? sex = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? footLengthCm = freezed,Object? averageBudgetPerOutfit = freezed,Object? currency = freezed,Object? clear = null,}) {
  return _then(_ProfileChanges(
displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,footLengthCm: freezed == footLengthCm ? _self.footLengthCm : footLengthCm // ignore: cast_nullable_to_non_nullable
as double?,averageBudgetPerOutfit: freezed == averageBudgetPerOutfit ? _self.averageBudgetPerOutfit : averageBudgetPerOutfit // ignore: cast_nullable_to_non_nullable
as double?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,clear: null == clear ? _self._clear : clear // ignore: cast_nullable_to_non_nullable
as Set<ClearableProfileField>,
  ));
}


}

// dart format on
