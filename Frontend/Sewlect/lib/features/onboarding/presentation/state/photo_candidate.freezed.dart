// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'photo_candidate.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PhotoCandidate {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PhotoCandidate);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PhotoCandidate()';
}


}

/// @nodoc
class $PhotoCandidateCopyWith<$Res>  {
$PhotoCandidateCopyWith(PhotoCandidate _, $Res Function(PhotoCandidate) __);
}


/// Adds pattern-matching-related methods to [PhotoCandidate].
extension PhotoCandidatePatterns on PhotoCandidate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OwnPhotoCandidate value)?  own,TResult Function( ModelPhotoCandidate value)?  model,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OwnPhotoCandidate() when own != null:
return own(_that);case ModelPhotoCandidate() when model != null:
return model(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OwnPhotoCandidate value)  own,required TResult Function( ModelPhotoCandidate value)  model,}){
final _that = this;
switch (_that) {
case OwnPhotoCandidate():
return own(_that);case ModelPhotoCandidate():
return model(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OwnPhotoCandidate value)?  own,TResult? Function( ModelPhotoCandidate value)?  model,}){
final _that = this;
switch (_that) {
case OwnPhotoCandidate() when own != null:
return own(_that);case ModelPhotoCandidate() when model != null:
return model(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( Uint8List bytes)?  own,TResult Function( DefaultModel model)?  model,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OwnPhotoCandidate() when own != null:
return own(_that.bytes);case ModelPhotoCandidate() when model != null:
return model(_that.model);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( Uint8List bytes)  own,required TResult Function( DefaultModel model)  model,}) {final _that = this;
switch (_that) {
case OwnPhotoCandidate():
return own(_that.bytes);case ModelPhotoCandidate():
return model(_that.model);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( Uint8List bytes)?  own,TResult? Function( DefaultModel model)?  model,}) {final _that = this;
switch (_that) {
case OwnPhotoCandidate() when own != null:
return own(_that.bytes);case ModelPhotoCandidate() when model != null:
return model(_that.model);case _:
  return null;

}
}

}

/// @nodoc


class OwnPhotoCandidate implements PhotoCandidate {
  const OwnPhotoCandidate(this.bytes);
  

 final  Uint8List bytes;

/// Create a copy of PhotoCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OwnPhotoCandidateCopyWith<OwnPhotoCandidate> get copyWith => _$OwnPhotoCandidateCopyWithImpl<OwnPhotoCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OwnPhotoCandidate&&const DeepCollectionEquality().equals(other.bytes, bytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(bytes));
}

@override
String toString() {
    return 'PhotoCandidate.own(bytes: $bytes)';
}


}

/// @nodoc
abstract mixin class $OwnPhotoCandidateCopyWith<$Res> implements $PhotoCandidateCopyWith<$Res> {
  factory $OwnPhotoCandidateCopyWith(OwnPhotoCandidate value, $Res Function(OwnPhotoCandidate) _then) = _$OwnPhotoCandidateCopyWithImpl;
@useResult
$Res call({
 Uint8List bytes
});




}
/// @nodoc
class _$OwnPhotoCandidateCopyWithImpl<$Res>
    implements $OwnPhotoCandidateCopyWith<$Res> {
  _$OwnPhotoCandidateCopyWithImpl(this._self, this._then);

  final OwnPhotoCandidate _self;
  final $Res Function(OwnPhotoCandidate) _then;

/// Create a copy of PhotoCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bytes = null,}) {
  return _then(OwnPhotoCandidate(
null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,
  ));
}


}

/// @nodoc


class ModelPhotoCandidate implements PhotoCandidate {
  const ModelPhotoCandidate(this.model);
  

 final  DefaultModel model;

/// Create a copy of PhotoCandidate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelPhotoCandidateCopyWith<ModelPhotoCandidate> get copyWith => _$ModelPhotoCandidateCopyWithImpl<ModelPhotoCandidate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelPhotoCandidate&&(identical(other.model, model) || other.model == model));
}


@override
int get hashCode {
    return Object.hash(runtimeType,model);
}

@override
String toString() {
    return 'PhotoCandidate.model(model: $model)';
}


}

/// @nodoc
abstract mixin class $ModelPhotoCandidateCopyWith<$Res> implements $PhotoCandidateCopyWith<$Res> {
  factory $ModelPhotoCandidateCopyWith(ModelPhotoCandidate value, $Res Function(ModelPhotoCandidate) _then) = _$ModelPhotoCandidateCopyWithImpl;
@useResult
$Res call({
 DefaultModel model
});


$DefaultModelCopyWith<$Res> get model;

}
/// @nodoc
class _$ModelPhotoCandidateCopyWithImpl<$Res>
    implements $ModelPhotoCandidateCopyWith<$Res> {
  _$ModelPhotoCandidateCopyWithImpl(this._self, this._then);

  final ModelPhotoCandidate _self;
  final $Res Function(ModelPhotoCandidate) _then;

/// Create a copy of PhotoCandidate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? model = null,}) {
  return _then(ModelPhotoCandidate(
null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as DefaultModel,
  ));
}

/// Create a copy of PhotoCandidate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DefaultModelCopyWith<$Res> get model {
  
  return $DefaultModelCopyWith<$Res>(_self.model, (value) {
    return _then(_self.copyWith(model: value));
  });
}
}

// dart format on
