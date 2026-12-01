// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'style_step_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StyleStepState {

 List<StyleTag> get tags; Set<String> get picked; int get budgetIndex; bool get submitted; bool get submitting;
/// Create a copy of StyleStepState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StyleStepStateCopyWith<StyleStepState> get copyWith => _$StyleStepStateCopyWithImpl<StyleStepState>(this as StyleStepState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StyleStepState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StyleStepState&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.picked, _this.picked)&&(identical(other.budgetIndex, _this.budgetIndex) || other.budgetIndex == _this.budgetIndex)&&(identical(other.submitted, _this.submitted) || other.submitted == _this.submitted)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting));
}


@override
int get hashCode {
  final _this = this as StyleStepState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.picked),_this.budgetIndex,_this.submitted,_this.submitting);
}

@override
String toString() {
  final _this = this as StyleStepState;
  return 'StyleStepState(tags: ${_this.tags}, picked: ${_this.picked}, budgetIndex: ${_this.budgetIndex}, submitted: ${_this.submitted}, submitting: ${_this.submitting})';
}


}

/// @nodoc
abstract mixin class $StyleStepStateCopyWith<$Res>  {
  factory $StyleStepStateCopyWith(StyleStepState value, $Res Function(StyleStepState) _then) = _$StyleStepStateCopyWithImpl;
@useResult
$Res call({
 List<StyleTag> tags, Set<String> picked, int budgetIndex, bool submitted, bool submitting
});




}
/// @nodoc
class _$StyleStepStateCopyWithImpl<$Res>
    implements $StyleStepStateCopyWith<$Res> {
  _$StyleStepStateCopyWithImpl(this._self, this._then);

  final StyleStepState _self;
  final $Res Function(StyleStepState) _then;

/// Create a copy of StyleStepState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tags = null,Object? picked = null,Object? budgetIndex = null,Object? submitted = null,Object? submitting = null,}) {
  return _then(StyleStepState(
tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<StyleTag>,picked: null == picked ? _self.picked : picked // ignore: cast_nullable_to_non_nullable
as Set<String>,budgetIndex: null == budgetIndex ? _self.budgetIndex : budgetIndex // ignore: cast_nullable_to_non_nullable
as int,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StyleStepState].
extension StyleStepStatePatterns on StyleStepState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StyleStepState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StyleStepState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StyleStepState value)  $default,){
final _that = this;
switch (_that) {
case _StyleStepState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StyleStepState value)?  $default,){
final _that = this;
switch (_that) {
case _StyleStepState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<StyleTag> tags,  Set<String> picked,  int budgetIndex,  bool submitted,  bool submitting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StyleStepState() when $default != null:
return $default(_that.tags,_that.picked,_that.budgetIndex,_that.submitted,_that.submitting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<StyleTag> tags,  Set<String> picked,  int budgetIndex,  bool submitted,  bool submitting)  $default,) {final _that = this;
switch (_that) {
case _StyleStepState():
return $default(_that.tags,_that.picked,_that.budgetIndex,_that.submitted,_that.submitting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<StyleTag> tags,  Set<String> picked,  int budgetIndex,  bool submitted,  bool submitting)?  $default,) {final _that = this;
switch (_that) {
case _StyleStepState() when $default != null:
return $default(_that.tags,_that.picked,_that.budgetIndex,_that.submitted,_that.submitting);case _:
  return null;

}
}

}

/// @nodoc


class _StyleStepState extends StyleStepState {
  const _StyleStepState({required  List<StyleTag> tags,  Set<String> picked = const <String>{}, this.budgetIndex = BudgetScale.noLimitIndex, this.submitted = false, this.submitting = false}): _tags = tags,_picked = picked,super._();
  

 final  List<StyleTag> _tags;
@override List<StyleTag> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

 final  Set<String> _picked;
@override@JsonKey() Set<String> get picked {
  if (_picked is EqualUnmodifiableSetView) return _picked;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_picked);
}

@override@JsonKey() final  int budgetIndex;
@override@JsonKey() final  bool submitted;
@override@JsonKey() final  bool submitting;

/// Create a copy of StyleStepState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StyleStepStateCopyWith<_StyleStepState> get copyWith => __$StyleStepStateCopyWithImpl<_StyleStepState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StyleStepState&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.picked, _picked)&&(identical(other.budgetIndex, budgetIndex) || other.budgetIndex == budgetIndex)&&(identical(other.submitted, submitted) || other.submitted == submitted)&&(identical(other.submitting, submitting) || other.submitting == submitting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_picked),budgetIndex,submitted,submitting);
}

@override
String toString() {
    return 'StyleStepState(tags: $tags, picked: $picked, budgetIndex: $budgetIndex, submitted: $submitted, submitting: $submitting)';
}


}

/// @nodoc
abstract mixin class _$StyleStepStateCopyWith<$Res> implements $StyleStepStateCopyWith<$Res> {
  factory _$StyleStepStateCopyWith(_StyleStepState value, $Res Function(_StyleStepState) _then) = __$StyleStepStateCopyWithImpl;
@override @useResult
$Res call({
 List<StyleTag> tags, Set<String> picked, int budgetIndex, bool submitted, bool submitting
});




}
/// @nodoc
class __$StyleStepStateCopyWithImpl<$Res>
    implements _$StyleStepStateCopyWith<$Res> {
  __$StyleStepStateCopyWithImpl(this._self, this._then);

  final _StyleStepState _self;
  final $Res Function(_StyleStepState) _then;

/// Create a copy of StyleStepState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tags = null,Object? picked = null,Object? budgetIndex = null,Object? submitted = null,Object? submitting = null,}) {
  return _then(_StyleStepState(
tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<StyleTag>,picked: null == picked ? _self._picked : picked // ignore: cast_nullable_to_non_nullable
as Set<String>,budgetIndex: null == budgetIndex ? _self.budgetIndex : budgetIndex // ignore: cast_nullable_to_non_nullable
as int,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
