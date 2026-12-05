// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_edit_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileEditState {

 UserProfile get profile; ProfileDraft get saved; ProfileDraft get draft; List<StyleTag> get tags; bool get submitted; bool get saving; AppFailure? get failure;
/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileEditStateCopyWith<ProfileEditState> get copyWith => _$ProfileEditStateCopyWithImpl<ProfileEditState>(this as ProfileEditState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileEditState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileEditState&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.saved, _this.saved) || other.saved == _this.saved)&&(identical(other.draft, _this.draft) || other.draft == _this.draft)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.submitted, _this.submitted) || other.submitted == _this.submitted)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ProfileEditState;
  return Object.hash(runtimeType,_this.profile,_this.saved,_this.draft,const DeepCollectionEquality().hash(_this.tags),_this.submitted,_this.saving,_this.failure);
}

@override
String toString() {
  final _this = this as ProfileEditState;
  return 'ProfileEditState(profile: ${_this.profile}, saved: ${_this.saved}, draft: ${_this.draft}, tags: ${_this.tags}, submitted: ${_this.submitted}, saving: ${_this.saving}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ProfileEditStateCopyWith<$Res>  {
  factory $ProfileEditStateCopyWith(ProfileEditState value, $Res Function(ProfileEditState) _then) = _$ProfileEditStateCopyWithImpl;
@useResult
$Res call({
 UserProfile profile, ProfileDraft saved, ProfileDraft draft, List<StyleTag> tags, bool submitted, bool saving, AppFailure? failure
});


$UserProfileCopyWith<$Res> get profile;$ProfileDraftCopyWith<$Res> get saved;$ProfileDraftCopyWith<$Res> get draft;$AppFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ProfileEditStateCopyWithImpl<$Res>
    implements $ProfileEditStateCopyWith<$Res> {
  _$ProfileEditStateCopyWithImpl(this._self, this._then);

  final ProfileEditState _self;
  final $Res Function(ProfileEditState) _then;

/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profile = null,Object? saved = null,Object? draft = null,Object? tags = null,Object? submitted = null,Object? saving = null,Object? failure = freezed,}) {
  return _then(ProfileEditState(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserProfile,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as ProfileDraft,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ProfileDraft,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<StyleTag>,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get profile {
  
  return $UserProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileDraftCopyWith<$Res> get saved {
  
  return $ProfileDraftCopyWith<$Res>(_self.saved, (value) {
    return _then(_self.copyWith(saved: value));
  });
}/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileDraftCopyWith<$Res> get draft {
  
  return $ProfileDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProfileEditState].
extension ProfileEditStatePatterns on ProfileEditState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileEditState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileEditState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileEditState value)  $default,){
final _that = this;
switch (_that) {
case _ProfileEditState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileEditState value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileEditState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UserProfile profile,  ProfileDraft saved,  ProfileDraft draft,  List<StyleTag> tags,  bool submitted,  bool saving,  AppFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileEditState() when $default != null:
return $default(_that.profile,_that.saved,_that.draft,_that.tags,_that.submitted,_that.saving,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UserProfile profile,  ProfileDraft saved,  ProfileDraft draft,  List<StyleTag> tags,  bool submitted,  bool saving,  AppFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ProfileEditState():
return $default(_that.profile,_that.saved,_that.draft,_that.tags,_that.submitted,_that.saving,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UserProfile profile,  ProfileDraft saved,  ProfileDraft draft,  List<StyleTag> tags,  bool submitted,  bool saving,  AppFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ProfileEditState() when $default != null:
return $default(_that.profile,_that.saved,_that.draft,_that.tags,_that.submitted,_that.saving,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileEditState extends ProfileEditState {
  const _ProfileEditState({required this.profile, required this.saved, required this.draft,  List<StyleTag> tags = const <StyleTag>[], this.submitted = false, this.saving = false, this.failure}): _tags = tags,super._();
  

@override final  UserProfile profile;
@override final  ProfileDraft saved;
@override final  ProfileDraft draft;
 final  List<StyleTag> _tags;
@override@JsonKey() List<StyleTag> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override@JsonKey() final  bool submitted;
@override@JsonKey() final  bool saving;
@override final  AppFailure? failure;

/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileEditStateCopyWith<_ProfileEditState> get copyWith => __$ProfileEditStateCopyWithImpl<_ProfileEditState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileEditState&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.saved, saved) || other.saved == saved)&&(identical(other.draft, draft) || other.draft == draft)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.submitted, submitted) || other.submitted == submitted)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profile,saved,draft,const DeepCollectionEquality().hash(_tags),submitted,saving,failure);
}

@override
String toString() {
    return 'ProfileEditState(profile: $profile, saved: $saved, draft: $draft, tags: $tags, submitted: $submitted, saving: $saving, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ProfileEditStateCopyWith<$Res> implements $ProfileEditStateCopyWith<$Res> {
  factory _$ProfileEditStateCopyWith(_ProfileEditState value, $Res Function(_ProfileEditState) _then) = __$ProfileEditStateCopyWithImpl;
@override @useResult
$Res call({
 UserProfile profile, ProfileDraft saved, ProfileDraft draft, List<StyleTag> tags, bool submitted, bool saving, AppFailure? failure
});


@override $UserProfileCopyWith<$Res> get profile;@override $ProfileDraftCopyWith<$Res> get saved;@override $ProfileDraftCopyWith<$Res> get draft;@override $AppFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ProfileEditStateCopyWithImpl<$Res>
    implements _$ProfileEditStateCopyWith<$Res> {
  __$ProfileEditStateCopyWithImpl(this._self, this._then);

  final _ProfileEditState _self;
  final $Res Function(_ProfileEditState) _then;

/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profile = null,Object? saved = null,Object? draft = null,Object? tags = null,Object? submitted = null,Object? saving = null,Object? failure = freezed,}) {
  return _then(_ProfileEditState(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserProfile,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as ProfileDraft,draft: null == draft ? _self.draft : draft // ignore: cast_nullable_to_non_nullable
as ProfileDraft,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<StyleTag>,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get profile {
  
  return $UserProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileDraftCopyWith<$Res> get saved {
  
  return $ProfileDraftCopyWith<$Res>(_self.saved, (value) {
    return _then(_self.copyWith(saved: value));
  });
}/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProfileDraftCopyWith<$Res> get draft {
  
  return $ProfileDraftCopyWith<$Res>(_self.draft, (value) {
    return _then(_self.copyWith(draft: value));
  });
}/// Create a copy of ProfileEditState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
