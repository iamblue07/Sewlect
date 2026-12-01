// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_step_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileStepState {

 ProfileDetailsState get details; Sex? get savedSex; Sex? get choice; Uint8List? get ownPhoto; List<DefaultModel> get models; PhotoCandidate? get candidate; bool get photoUploaded; bool get preparingPhoto; bool get saving;
/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileStepStateCopyWith<ProfileStepState> get copyWith => _$ProfileStepStateCopyWithImpl<ProfileStepState>(this as ProfileStepState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileStepState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileStepState&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.savedSex, _this.savedSex) || other.savedSex == _this.savedSex)&&(identical(other.choice, _this.choice) || other.choice == _this.choice)&&const DeepCollectionEquality().equals(other.ownPhoto, _this.ownPhoto)&&const DeepCollectionEquality().equals(other.models, _this.models)&&(identical(other.candidate, _this.candidate) || other.candidate == _this.candidate)&&(identical(other.photoUploaded, _this.photoUploaded) || other.photoUploaded == _this.photoUploaded)&&(identical(other.preparingPhoto, _this.preparingPhoto) || other.preparingPhoto == _this.preparingPhoto)&&(identical(other.saving, _this.saving) || other.saving == _this.saving));
}


@override
int get hashCode {
  final _this = this as ProfileStepState;
  return Object.hash(runtimeType,_this.details,_this.savedSex,_this.choice,const DeepCollectionEquality().hash(_this.ownPhoto),const DeepCollectionEquality().hash(_this.models),_this.candidate,_this.photoUploaded,_this.preparingPhoto,_this.saving);
}

@override
String toString() {
  final _this = this as ProfileStepState;
  return 'ProfileStepState(details: ${_this.details}, savedSex: ${_this.savedSex}, choice: ${_this.choice}, ownPhoto: ${_this.ownPhoto}, models: ${_this.models}, candidate: ${_this.candidate}, photoUploaded: ${_this.photoUploaded}, preparingPhoto: ${_this.preparingPhoto}, saving: ${_this.saving})';
}


}

/// @nodoc
abstract mixin class $ProfileStepStateCopyWith<$Res>  {
  factory $ProfileStepStateCopyWith(ProfileStepState value, $Res Function(ProfileStepState) _then) = _$ProfileStepStateCopyWithImpl;
@useResult
$Res call({
 ProfileDetailsState details, Sex? savedSex, Sex? choice, Uint8List? ownPhoto, List<DefaultModel> models, PhotoCandidate? candidate, bool photoUploaded, bool preparingPhoto, bool saving
});


$ProfileDetailsStateCopyWith<$Res> get details;$PhotoCandidateCopyWith<$Res>? get candidate;

}
/// @nodoc
class _$ProfileStepStateCopyWithImpl<$Res>
    implements $ProfileStepStateCopyWith<$Res> {
  _$ProfileStepStateCopyWithImpl(this._self, this._then);

  final ProfileStepState _self;
  final $Res Function(ProfileStepState) _then;

/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? details = null,Object? savedSex = freezed,Object? choice = freezed,Object? ownPhoto = freezed,Object? models = null,Object? candidate = freezed,Object? photoUploaded = null,Object? preparingPhoto = null,Object? saving = null,}) {
  return _then(ProfileStepState(
details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as ProfileDetailsState,savedSex: freezed == savedSex ? _self.savedSex : savedSex // ignore: cast_nullable_to_non_nullable
as Sex?,choice: freezed == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as Sex?,ownPhoto: freezed == ownPhoto ? _self.ownPhoto : ownPhoto // ignore: cast_nullable_to_non_nullable
as Uint8List?,models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as List<DefaultModel>,candidate: freezed == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as PhotoCandidate?,photoUploaded: null == photoUploaded ? _self.photoUploaded : photoUploaded // ignore: cast_nullable_to_non_nullable
as bool,preparingPhoto: null == preparingPhoto ? _self.preparingPhoto : preparingPhoto // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileDetailsStateCopyWith<$Res> get details {
  
  return $ProfileDetailsStateCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoCandidateCopyWith<$Res>? get candidate {
    if (_self.candidate == null) {
    return null;
  }

  return $PhotoCandidateCopyWith<$Res>(_self.candidate!, (value) {
    return _then(_self.copyWith(candidate: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfileStepState].
extension ProfileStepStatePatterns on ProfileStepState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileStepState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileStepState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileStepState value)  $default,){
final _that = this;
switch (_that) {
case _ProfileStepState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileStepState value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileStepState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProfileDetailsState details,  Sex? savedSex,  Sex? choice,  Uint8List? ownPhoto,  List<DefaultModel> models,  PhotoCandidate? candidate,  bool photoUploaded,  bool preparingPhoto,  bool saving)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileStepState() when $default != null:
return $default(_that.details,_that.savedSex,_that.choice,_that.ownPhoto,_that.models,_that.candidate,_that.photoUploaded,_that.preparingPhoto,_that.saving);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProfileDetailsState details,  Sex? savedSex,  Sex? choice,  Uint8List? ownPhoto,  List<DefaultModel> models,  PhotoCandidate? candidate,  bool photoUploaded,  bool preparingPhoto,  bool saving)  $default,) {final _that = this;
switch (_that) {
case _ProfileStepState():
return $default(_that.details,_that.savedSex,_that.choice,_that.ownPhoto,_that.models,_that.candidate,_that.photoUploaded,_that.preparingPhoto,_that.saving);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProfileDetailsState details,  Sex? savedSex,  Sex? choice,  Uint8List? ownPhoto,  List<DefaultModel> models,  PhotoCandidate? candidate,  bool photoUploaded,  bool preparingPhoto,  bool saving)?  $default,) {final _that = this;
switch (_that) {
case _ProfileStepState() when $default != null:
return $default(_that.details,_that.savedSex,_that.choice,_that.ownPhoto,_that.models,_that.candidate,_that.photoUploaded,_that.preparingPhoto,_that.saving);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileStepState extends ProfileStepState {
  const _ProfileStepState({this.details = const ProfileDetailsState(), this.savedSex, this.choice, this.ownPhoto,  List<DefaultModel> models = const <DefaultModel>[], this.candidate, this.photoUploaded = false, this.preparingPhoto = false, this.saving = false}): _models = models,super._();
  

@override@JsonKey() final  ProfileDetailsState details;
@override final  Sex? savedSex;
@override final  Sex? choice;
@override final  Uint8List? ownPhoto;
 final  List<DefaultModel> _models;
@override@JsonKey() List<DefaultModel> get models {
  if (_models is EqualUnmodifiableListView) return _models;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_models);
}

@override final  PhotoCandidate? candidate;
@override@JsonKey() final  bool photoUploaded;
@override@JsonKey() final  bool preparingPhoto;
@override@JsonKey() final  bool saving;

/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileStepStateCopyWith<_ProfileStepState> get copyWith => __$ProfileStepStateCopyWithImpl<_ProfileStepState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileStepState&&(identical(other.details, details) || other.details == details)&&(identical(other.savedSex, savedSex) || other.savedSex == savedSex)&&(identical(other.choice, choice) || other.choice == choice)&&const DeepCollectionEquality().equals(other.ownPhoto, ownPhoto)&&const DeepCollectionEquality().equals(other.models, _models)&&(identical(other.candidate, candidate) || other.candidate == candidate)&&(identical(other.photoUploaded, photoUploaded) || other.photoUploaded == photoUploaded)&&(identical(other.preparingPhoto, preparingPhoto) || other.preparingPhoto == preparingPhoto)&&(identical(other.saving, saving) || other.saving == saving));
}


@override
int get hashCode {
    return Object.hash(runtimeType,details,savedSex,choice,const DeepCollectionEquality().hash(ownPhoto),const DeepCollectionEquality().hash(_models),candidate,photoUploaded,preparingPhoto,saving);
}

@override
String toString() {
    return 'ProfileStepState(details: $details, savedSex: $savedSex, choice: $choice, ownPhoto: $ownPhoto, models: $models, candidate: $candidate, photoUploaded: $photoUploaded, preparingPhoto: $preparingPhoto, saving: $saving)';
}


}

/// @nodoc
abstract mixin class _$ProfileStepStateCopyWith<$Res> implements $ProfileStepStateCopyWith<$Res> {
  factory _$ProfileStepStateCopyWith(_ProfileStepState value, $Res Function(_ProfileStepState) _then) = __$ProfileStepStateCopyWithImpl;
@override @useResult
$Res call({
 ProfileDetailsState details, Sex? savedSex, Sex? choice, Uint8List? ownPhoto, List<DefaultModel> models, PhotoCandidate? candidate, bool photoUploaded, bool preparingPhoto, bool saving
});


@override $ProfileDetailsStateCopyWith<$Res> get details;@override $PhotoCandidateCopyWith<$Res>? get candidate;

}
/// @nodoc
class __$ProfileStepStateCopyWithImpl<$Res>
    implements _$ProfileStepStateCopyWith<$Res> {
  __$ProfileStepStateCopyWithImpl(this._self, this._then);

  final _ProfileStepState _self;
  final $Res Function(_ProfileStepState) _then;

/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? details = null,Object? savedSex = freezed,Object? choice = freezed,Object? ownPhoto = freezed,Object? models = null,Object? candidate = freezed,Object? photoUploaded = null,Object? preparingPhoto = null,Object? saving = null,}) {
  return _then(_ProfileStepState(
details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as ProfileDetailsState,savedSex: freezed == savedSex ? _self.savedSex : savedSex // ignore: cast_nullable_to_non_nullable
as Sex?,choice: freezed == choice ? _self.choice : choice // ignore: cast_nullable_to_non_nullable
as Sex?,ownPhoto: freezed == ownPhoto ? _self.ownPhoto : ownPhoto // ignore: cast_nullable_to_non_nullable
as Uint8List?,models: null == models ? _self._models : models // ignore: cast_nullable_to_non_nullable
as List<DefaultModel>,candidate: freezed == candidate ? _self.candidate : candidate // ignore: cast_nullable_to_non_nullable
as PhotoCandidate?,photoUploaded: null == photoUploaded ? _self.photoUploaded : photoUploaded // ignore: cast_nullable_to_non_nullable
as bool,preparingPhoto: null == preparingPhoto ? _self.preparingPhoto : preparingPhoto // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileDetailsStateCopyWith<$Res> get details {
  
  return $ProfileDetailsStateCopyWith<$Res>(_self.details, (value) {
    return _then(_self.copyWith(details: value));
  });
}/// Create a copy of ProfileStepState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PhotoCandidateCopyWith<$Res>? get candidate {
    if (_self.candidate == null) {
    return null;
  }

  return $PhotoCandidateCopyWith<$Res>(_self.candidate!, (value) {
    return _then(_self.copyWith(candidate: value));
  });
}
}

// dart format on
