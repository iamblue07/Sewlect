// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserProfile {

 List<StyleTag> get styleTags; String? get displayName; DateTime? get birthDate; Sex? get sex; double? get heightCm; double? get weightKg; double? get footLengthCm; double? get averageBudgetPerOutfit; String? get currency;/// Whether the feed's starting pieces follow the current season. On unless
/// the person turned it off, and for a server that doesn't say.
 bool get matchCurrentSeason;
/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserProfileCopyWith<UserProfile> get copyWith => _$UserProfileCopyWithImpl<UserProfile>(this as UserProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as UserProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserProfile&&const DeepCollectionEquality().equals(other.styleTags, _this.styleTags)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.sex, _this.sex) || other.sex == _this.sex)&&(identical(other.heightCm, _this.heightCm) || other.heightCm == _this.heightCm)&&(identical(other.weightKg, _this.weightKg) || other.weightKg == _this.weightKg)&&(identical(other.footLengthCm, _this.footLengthCm) || other.footLengthCm == _this.footLengthCm)&&(identical(other.averageBudgetPerOutfit, _this.averageBudgetPerOutfit) || other.averageBudgetPerOutfit == _this.averageBudgetPerOutfit)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.matchCurrentSeason, _this.matchCurrentSeason) || other.matchCurrentSeason == _this.matchCurrentSeason));
}


@override
int get hashCode {
  final _this = this as UserProfile;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.styleTags),_this.displayName,_this.birthDate,_this.sex,_this.heightCm,_this.weightKg,_this.footLengthCm,_this.averageBudgetPerOutfit,_this.currency,_this.matchCurrentSeason);
}

@override
String toString() {
  final _this = this as UserProfile;
  return 'UserProfile(styleTags: ${_this.styleTags}, displayName: ${_this.displayName}, birthDate: ${_this.birthDate}, sex: ${_this.sex}, heightCm: ${_this.heightCm}, weightKg: ${_this.weightKg}, footLengthCm: ${_this.footLengthCm}, averageBudgetPerOutfit: ${_this.averageBudgetPerOutfit}, currency: ${_this.currency}, matchCurrentSeason: ${_this.matchCurrentSeason})';
}


}

/// @nodoc
abstract mixin class $UserProfileCopyWith<$Res>  {
  factory $UserProfileCopyWith(UserProfile value, $Res Function(UserProfile) _then) = _$UserProfileCopyWithImpl;
@useResult
$Res call({
 List<StyleTag> styleTags, String? displayName, DateTime? birthDate, Sex? sex, double? heightCm, double? weightKg, double? footLengthCm, double? averageBudgetPerOutfit, String? currency, bool matchCurrentSeason
});




}
/// @nodoc
class _$UserProfileCopyWithImpl<$Res>
    implements $UserProfileCopyWith<$Res> {
  _$UserProfileCopyWithImpl(this._self, this._then);

  final UserProfile _self;
  final $Res Function(UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? styleTags = null,Object? displayName = freezed,Object? birthDate = freezed,Object? sex = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? footLengthCm = freezed,Object? averageBudgetPerOutfit = freezed,Object? currency = freezed,Object? matchCurrentSeason = null,}) {
  return _then(UserProfile(
styleTags: null == styleTags ? _self.styleTags : styleTags // ignore: cast_nullable_to_non_nullable
as List<StyleTag>,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,footLengthCm: freezed == footLengthCm ? _self.footLengthCm : footLengthCm // ignore: cast_nullable_to_non_nullable
as double?,averageBudgetPerOutfit: freezed == averageBudgetPerOutfit ? _self.averageBudgetPerOutfit : averageBudgetPerOutfit // ignore: cast_nullable_to_non_nullable
as double?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,matchCurrentSeason: null == matchCurrentSeason ? _self.matchCurrentSeason : matchCurrentSeason // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [UserProfile].
extension UserProfilePatterns on UserProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserProfile value)  $default,){
final _that = this;
switch (_that) {
case _UserProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserProfile value)?  $default,){
final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<StyleTag> styleTags,  String? displayName,  DateTime? birthDate,  Sex? sex,  double? heightCm,  double? weightKg,  double? footLengthCm,  double? averageBudgetPerOutfit,  String? currency,  bool matchCurrentSeason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.styleTags,_that.displayName,_that.birthDate,_that.sex,_that.heightCm,_that.weightKg,_that.footLengthCm,_that.averageBudgetPerOutfit,_that.currency,_that.matchCurrentSeason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<StyleTag> styleTags,  String? displayName,  DateTime? birthDate,  Sex? sex,  double? heightCm,  double? weightKg,  double? footLengthCm,  double? averageBudgetPerOutfit,  String? currency,  bool matchCurrentSeason)  $default,) {final _that = this;
switch (_that) {
case _UserProfile():
return $default(_that.styleTags,_that.displayName,_that.birthDate,_that.sex,_that.heightCm,_that.weightKg,_that.footLengthCm,_that.averageBudgetPerOutfit,_that.currency,_that.matchCurrentSeason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<StyleTag> styleTags,  String? displayName,  DateTime? birthDate,  Sex? sex,  double? heightCm,  double? weightKg,  double? footLengthCm,  double? averageBudgetPerOutfit,  String? currency,  bool matchCurrentSeason)?  $default,) {final _that = this;
switch (_that) {
case _UserProfile() when $default != null:
return $default(_that.styleTags,_that.displayName,_that.birthDate,_that.sex,_that.heightCm,_that.weightKg,_that.footLengthCm,_that.averageBudgetPerOutfit,_that.currency,_that.matchCurrentSeason);case _:
  return null;

}
}

}

/// @nodoc


class _UserProfile implements UserProfile {
  const _UserProfile({required  List<StyleTag> styleTags, this.displayName, this.birthDate, this.sex, this.heightCm, this.weightKg, this.footLengthCm, this.averageBudgetPerOutfit, this.currency, this.matchCurrentSeason = true}): _styleTags = styleTags;
  

 final  List<StyleTag> _styleTags;
@override List<StyleTag> get styleTags {
  if (_styleTags is EqualUnmodifiableListView) return _styleTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_styleTags);
}

@override final  String? displayName;
@override final  DateTime? birthDate;
@override final  Sex? sex;
@override final  double? heightCm;
@override final  double? weightKg;
@override final  double? footLengthCm;
@override final  double? averageBudgetPerOutfit;
@override final  String? currency;
/// Whether the feed's starting pieces follow the current season. On unless
/// the person turned it off, and for a server that doesn't say.
@override@JsonKey() final  bool matchCurrentSeason;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserProfileCopyWith<_UserProfile> get copyWith => __$UserProfileCopyWithImpl<_UserProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserProfile&&const DeepCollectionEquality().equals(other.styleTags, _styleTags)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.sex, sex) || other.sex == sex)&&(identical(other.heightCm, heightCm) || other.heightCm == heightCm)&&(identical(other.weightKg, weightKg) || other.weightKg == weightKg)&&(identical(other.footLengthCm, footLengthCm) || other.footLengthCm == footLengthCm)&&(identical(other.averageBudgetPerOutfit, averageBudgetPerOutfit) || other.averageBudgetPerOutfit == averageBudgetPerOutfit)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.matchCurrentSeason, matchCurrentSeason) || other.matchCurrentSeason == matchCurrentSeason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_styleTags),displayName,birthDate,sex,heightCm,weightKg,footLengthCm,averageBudgetPerOutfit,currency,matchCurrentSeason);
}

@override
String toString() {
    return 'UserProfile(styleTags: $styleTags, displayName: $displayName, birthDate: $birthDate, sex: $sex, heightCm: $heightCm, weightKg: $weightKg, footLengthCm: $footLengthCm, averageBudgetPerOutfit: $averageBudgetPerOutfit, currency: $currency, matchCurrentSeason: $matchCurrentSeason)';
}


}

/// @nodoc
abstract mixin class _$UserProfileCopyWith<$Res> implements $UserProfileCopyWith<$Res> {
  factory _$UserProfileCopyWith(_UserProfile value, $Res Function(_UserProfile) _then) = __$UserProfileCopyWithImpl;
@override @useResult
$Res call({
 List<StyleTag> styleTags, String? displayName, DateTime? birthDate, Sex? sex, double? heightCm, double? weightKg, double? footLengthCm, double? averageBudgetPerOutfit, String? currency, bool matchCurrentSeason
});




}
/// @nodoc
class __$UserProfileCopyWithImpl<$Res>
    implements _$UserProfileCopyWith<$Res> {
  __$UserProfileCopyWithImpl(this._self, this._then);

  final _UserProfile _self;
  final $Res Function(_UserProfile) _then;

/// Create a copy of UserProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? styleTags = null,Object? displayName = freezed,Object? birthDate = freezed,Object? sex = freezed,Object? heightCm = freezed,Object? weightKg = freezed,Object? footLengthCm = freezed,Object? averageBudgetPerOutfit = freezed,Object? currency = freezed,Object? matchCurrentSeason = null,}) {
  return _then(_UserProfile(
styleTags: null == styleTags ? _self._styleTags : styleTags // ignore: cast_nullable_to_non_nullable
as List<StyleTag>,displayName: freezed == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String?,birthDate: freezed == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as DateTime?,sex: freezed == sex ? _self.sex : sex // ignore: cast_nullable_to_non_nullable
as Sex?,heightCm: freezed == heightCm ? _self.heightCm : heightCm // ignore: cast_nullable_to_non_nullable
as double?,weightKg: freezed == weightKg ? _self.weightKg : weightKg // ignore: cast_nullable_to_non_nullable
as double?,footLengthCm: freezed == footLengthCm ? _self.footLengthCm : footLengthCm // ignore: cast_nullable_to_non_nullable
as double?,averageBudgetPerOutfit: freezed == averageBudgetPerOutfit ? _self.averageBudgetPerOutfit : averageBudgetPerOutfit // ignore: cast_nullable_to_non_nullable
as double?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,matchCurrentSeason: null == matchCurrentSeason ? _self.matchCurrentSeason : matchCurrentSeason // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
