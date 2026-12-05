// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_draft.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileDraft {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileDraft);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ProfileDraft()';
}


}

/// @nodoc
class $ProfileDraftCopyWith<$Res>  {
$ProfileDraftCopyWith(ProfileDraft _, $Res Function(ProfileDraft) __);
}


/// Adds pattern-matching-related methods to [ProfileDraft].
extension ProfileDraftPatterns on ProfileDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( DetailsDraft value)?  details,TResult Function( MeasurementsDraft value)?  measurements,TResult Function( BudgetDraft value)?  budget,TResult Function( StylesDraft value)?  styles,required TResult orElse(),}){
final _that = this;
switch (_that) {
case DetailsDraft() when details != null:
return details(_that);case MeasurementsDraft() when measurements != null:
return measurements(_that);case BudgetDraft() when budget != null:
return budget(_that);case StylesDraft() when styles != null:
return styles(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( DetailsDraft value)  details,required TResult Function( MeasurementsDraft value)  measurements,required TResult Function( BudgetDraft value)  budget,required TResult Function( StylesDraft value)  styles,}){
final _that = this;
switch (_that) {
case DetailsDraft():
return details(_that);case MeasurementsDraft():
return measurements(_that);case BudgetDraft():
return budget(_that);case StylesDraft():
return styles(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( DetailsDraft value)?  details,TResult? Function( MeasurementsDraft value)?  measurements,TResult? Function( BudgetDraft value)?  budget,TResult? Function( StylesDraft value)?  styles,}){
final _that = this;
switch (_that) {
case DetailsDraft() when details != null:
return details(_that);case MeasurementsDraft() when measurements != null:
return measurements(_that);case BudgetDraft() when budget != null:
return budget(_that);case StylesDraft() when styles != null:
return styles(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String name,  String birthDate)?  details,TResult Function( String height,  String weight,  String footLength)?  measurements,TResult Function( int index)?  budget,TResult Function( Set<String> picked)?  styles,required TResult orElse(),}) {final _that = this;
switch (_that) {
case DetailsDraft() when details != null:
return details(_that.name,_that.birthDate);case MeasurementsDraft() when measurements != null:
return measurements(_that.height,_that.weight,_that.footLength);case BudgetDraft() when budget != null:
return budget(_that.index);case StylesDraft() when styles != null:
return styles(_that.picked);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String name,  String birthDate)  details,required TResult Function( String height,  String weight,  String footLength)  measurements,required TResult Function( int index)  budget,required TResult Function( Set<String> picked)  styles,}) {final _that = this;
switch (_that) {
case DetailsDraft():
return details(_that.name,_that.birthDate);case MeasurementsDraft():
return measurements(_that.height,_that.weight,_that.footLength);case BudgetDraft():
return budget(_that.index);case StylesDraft():
return styles(_that.picked);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String name,  String birthDate)?  details,TResult? Function( String height,  String weight,  String footLength)?  measurements,TResult? Function( int index)?  budget,TResult? Function( Set<String> picked)?  styles,}) {final _that = this;
switch (_that) {
case DetailsDraft() when details != null:
return details(_that.name,_that.birthDate);case MeasurementsDraft() when measurements != null:
return measurements(_that.height,_that.weight,_that.footLength);case BudgetDraft() when budget != null:
return budget(_that.index);case StylesDraft() when styles != null:
return styles(_that.picked);case _:
  return null;

}
}

}

/// @nodoc


class DetailsDraft extends ProfileDraft {
  const DetailsDraft({required this.name, required this.birthDate}): super._();
  

 final  String name;
 final  String birthDate;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DetailsDraftCopyWith<DetailsDraft> get copyWith => _$DetailsDraftCopyWithImpl<DetailsDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DetailsDraft&&(identical(other.name, name) || other.name == name)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,birthDate);
}

@override
String toString() {
    return 'ProfileDraft.details(name: $name, birthDate: $birthDate)';
}


}

/// @nodoc
abstract mixin class $DetailsDraftCopyWith<$Res> implements $ProfileDraftCopyWith<$Res> {
  factory $DetailsDraftCopyWith(DetailsDraft value, $Res Function(DetailsDraft) _then) = _$DetailsDraftCopyWithImpl;
@useResult
$Res call({
 String name, String birthDate
});




}
/// @nodoc
class _$DetailsDraftCopyWithImpl<$Res>
    implements $DetailsDraftCopyWith<$Res> {
  _$DetailsDraftCopyWithImpl(this._self, this._then);

  final DetailsDraft _self;
  final $Res Function(DetailsDraft) _then;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? name = null,Object? birthDate = null,}) {
  return _then(DetailsDraft(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class MeasurementsDraft extends ProfileDraft {
  const MeasurementsDraft({required this.height, required this.weight, required this.footLength}): super._();
  

 final  String height;
 final  String weight;
 final  String footLength;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MeasurementsDraftCopyWith<MeasurementsDraft> get copyWith => _$MeasurementsDraftCopyWithImpl<MeasurementsDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is MeasurementsDraft&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.footLength, footLength) || other.footLength == footLength));
}


@override
int get hashCode {
    return Object.hash(runtimeType,height,weight,footLength);
}

@override
String toString() {
    return 'ProfileDraft.measurements(height: $height, weight: $weight, footLength: $footLength)';
}


}

/// @nodoc
abstract mixin class $MeasurementsDraftCopyWith<$Res> implements $ProfileDraftCopyWith<$Res> {
  factory $MeasurementsDraftCopyWith(MeasurementsDraft value, $Res Function(MeasurementsDraft) _then) = _$MeasurementsDraftCopyWithImpl;
@useResult
$Res call({
 String height, String weight, String footLength
});




}
/// @nodoc
class _$MeasurementsDraftCopyWithImpl<$Res>
    implements $MeasurementsDraftCopyWith<$Res> {
  _$MeasurementsDraftCopyWithImpl(this._self, this._then);

  final MeasurementsDraft _self;
  final $Res Function(MeasurementsDraft) _then;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? height = null,Object? weight = null,Object? footLength = null,}) {
  return _then(MeasurementsDraft(
height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String,footLength: null == footLength ? _self.footLength : footLength // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class BudgetDraft extends ProfileDraft {
  const BudgetDraft({required this.index}): super._();
  

 final  int index;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetDraftCopyWith<BudgetDraft> get copyWith => _$BudgetDraftCopyWithImpl<BudgetDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetDraft&&(identical(other.index, index) || other.index == index));
}


@override
int get hashCode {
    return Object.hash(runtimeType,index);
}

@override
String toString() {
    return 'ProfileDraft.budget(index: $index)';
}


}

/// @nodoc
abstract mixin class $BudgetDraftCopyWith<$Res> implements $ProfileDraftCopyWith<$Res> {
  factory $BudgetDraftCopyWith(BudgetDraft value, $Res Function(BudgetDraft) _then) = _$BudgetDraftCopyWithImpl;
@useResult
$Res call({
 int index
});




}
/// @nodoc
class _$BudgetDraftCopyWithImpl<$Res>
    implements $BudgetDraftCopyWith<$Res> {
  _$BudgetDraftCopyWithImpl(this._self, this._then);

  final BudgetDraft _self;
  final $Res Function(BudgetDraft) _then;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? index = null,}) {
  return _then(BudgetDraft(
index: null == index ? _self.index : index // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class StylesDraft extends ProfileDraft {
  const StylesDraft({required  Set<String> picked}): _picked = picked,super._();
  

 final  Set<String> _picked;
 Set<String> get picked {
  if (_picked is EqualUnmodifiableSetView) return _picked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_picked);
}


/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylesDraftCopyWith<StylesDraft> get copyWith => _$StylesDraftCopyWithImpl<StylesDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is StylesDraft&&const DeepCollectionEquality().equals(other.picked, _picked));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_picked));
}

@override
String toString() {
    return 'ProfileDraft.styles(picked: $picked)';
}


}

/// @nodoc
abstract mixin class $StylesDraftCopyWith<$Res> implements $ProfileDraftCopyWith<$Res> {
  factory $StylesDraftCopyWith(StylesDraft value, $Res Function(StylesDraft) _then) = _$StylesDraftCopyWithImpl;
@useResult
$Res call({
 Set<String> picked
});




}
/// @nodoc
class _$StylesDraftCopyWithImpl<$Res>
    implements $StylesDraftCopyWith<$Res> {
  _$StylesDraftCopyWithImpl(this._self, this._then);

  final StylesDraft _self;
  final $Res Function(StylesDraft) _then;

/// Create a copy of ProfileDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? picked = null,}) {
  return _then(StylesDraft(
picked: null == picked ? _self._picked : picked // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
