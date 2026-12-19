// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_failure.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppFailure {

 String? get correlationId; String? get message;
/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppFailureCopyWith<AppFailure> get copyWith => _$AppFailureCopyWithImpl<AppFailure>(this as AppFailure, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppFailure;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppFailure&&(identical(other.correlationId, _this.correlationId) || other.correlationId == _this.correlationId)&&(identical(other.message, _this.message) || other.message == _this.message));
}


@override
int get hashCode {
  final _this = this as AppFailure;
  return Object.hash(runtimeType,_this.correlationId,_this.message);
}

@override
String toString() {
  final _this = this as AppFailure;
  return 'AppFailure(correlationId: ${_this.correlationId}, message: ${_this.message})';
}


}

/// @nodoc
abstract mixin class $AppFailureCopyWith<$Res>  {
  factory $AppFailureCopyWith(AppFailure value, $Res Function(AppFailure) _then) = _$AppFailureCopyWithImpl;
@useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$AppFailureCopyWithImpl<$Res>
    implements $AppFailureCopyWith<$Res> {
  _$AppFailureCopyWithImpl(this._self, this._then);

  final AppFailure _self;
  final $Res Function(AppFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(_self.copyWith(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [AppFailure].
extension AppFailurePatterns on AppFailure {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ValidationFailure value)?  validation,TResult Function( UnauthenticatedFailure value)?  unauthenticated,TResult Function( ForbiddenFailure value)?  forbidden,TResult Function( NotFoundFailure value)?  notFound,TResult Function( ConflictFailure value)?  conflict,TResult Function( ContentBlockedFailure value)?  contentBlocked,TResult Function( OutfitRuleViolationFailure value)?  outfitRuleViolation,TResult Function( RateLimitedFailure value)?  rateLimited,TResult Function( UpstreamFailure value)?  upstream,TResult Function( UnavailableFailure value)?  unavailable,TResult Function( NetworkFailure value)?  network,TResult Function( TimedOutFailure value)?  timedOut,TResult Function( UnexpectedFailure value)?  unexpected,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ValidationFailure() when validation != null:
return validation(_that);case UnauthenticatedFailure() when unauthenticated != null:
return unauthenticated(_that);case ForbiddenFailure() when forbidden != null:
return forbidden(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case ConflictFailure() when conflict != null:
return conflict(_that);case ContentBlockedFailure() when contentBlocked != null:
return contentBlocked(_that);case OutfitRuleViolationFailure() when outfitRuleViolation != null:
return outfitRuleViolation(_that);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case UpstreamFailure() when upstream != null:
return upstream(_that);case UnavailableFailure() when unavailable != null:
return unavailable(_that);case NetworkFailure() when network != null:
return network(_that);case TimedOutFailure() when timedOut != null:
return timedOut(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ValidationFailure value)  validation,required TResult Function( UnauthenticatedFailure value)  unauthenticated,required TResult Function( ForbiddenFailure value)  forbidden,required TResult Function( NotFoundFailure value)  notFound,required TResult Function( ConflictFailure value)  conflict,required TResult Function( ContentBlockedFailure value)  contentBlocked,required TResult Function( OutfitRuleViolationFailure value)  outfitRuleViolation,required TResult Function( RateLimitedFailure value)  rateLimited,required TResult Function( UpstreamFailure value)  upstream,required TResult Function( UnavailableFailure value)  unavailable,required TResult Function( NetworkFailure value)  network,required TResult Function( TimedOutFailure value)  timedOut,required TResult Function( UnexpectedFailure value)  unexpected,}){
final _that = this;
switch (_that) {
case ValidationFailure():
return validation(_that);case UnauthenticatedFailure():
return unauthenticated(_that);case ForbiddenFailure():
return forbidden(_that);case NotFoundFailure():
return notFound(_that);case ConflictFailure():
return conflict(_that);case ContentBlockedFailure():
return contentBlocked(_that);case OutfitRuleViolationFailure():
return outfitRuleViolation(_that);case RateLimitedFailure():
return rateLimited(_that);case UpstreamFailure():
return upstream(_that);case UnavailableFailure():
return unavailable(_that);case NetworkFailure():
return network(_that);case TimedOutFailure():
return timedOut(_that);case UnexpectedFailure():
return unexpected(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ValidationFailure value)?  validation,TResult? Function( UnauthenticatedFailure value)?  unauthenticated,TResult? Function( ForbiddenFailure value)?  forbidden,TResult? Function( NotFoundFailure value)?  notFound,TResult? Function( ConflictFailure value)?  conflict,TResult? Function( ContentBlockedFailure value)?  contentBlocked,TResult? Function( OutfitRuleViolationFailure value)?  outfitRuleViolation,TResult? Function( RateLimitedFailure value)?  rateLimited,TResult? Function( UpstreamFailure value)?  upstream,TResult? Function( UnavailableFailure value)?  unavailable,TResult? Function( NetworkFailure value)?  network,TResult? Function( TimedOutFailure value)?  timedOut,TResult? Function( UnexpectedFailure value)?  unexpected,}){
final _that = this;
switch (_that) {
case ValidationFailure() when validation != null:
return validation(_that);case UnauthenticatedFailure() when unauthenticated != null:
return unauthenticated(_that);case ForbiddenFailure() when forbidden != null:
return forbidden(_that);case NotFoundFailure() when notFound != null:
return notFound(_that);case ConflictFailure() when conflict != null:
return conflict(_that);case ContentBlockedFailure() when contentBlocked != null:
return contentBlocked(_that);case OutfitRuleViolationFailure() when outfitRuleViolation != null:
return outfitRuleViolation(_that);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that);case UpstreamFailure() when upstream != null:
return upstream(_that);case UnavailableFailure() when unavailable != null:
return unavailable(_that);case NetworkFailure() when network != null:
return network(_that);case TimedOutFailure() when timedOut != null:
return timedOut(_that);case UnexpectedFailure() when unexpected != null:
return unexpected(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( String? correlationId,  String? message,  Map<String, String> fieldErrors)?  validation,TResult Function( String? correlationId,  String? message)?  unauthenticated,TResult Function( String? correlationId,  String? message)?  forbidden,TResult Function( String? correlationId,  String? message)?  notFound,TResult Function( String? correlationId,  String? message)?  conflict,TResult Function( String? correlationId,  String? message)?  contentBlocked,TResult Function( String? correlationId,  String? message)?  outfitRuleViolation,TResult Function( String? correlationId,  String? message)?  rateLimited,TResult Function( String? correlationId,  String? message)?  upstream,TResult Function( String? correlationId,  String? message)?  unavailable,TResult Function( String? correlationId,  String? message)?  network,TResult Function( String? correlationId,  String? message)?  timedOut,TResult Function( String? correlationId,  String? message)?  unexpected,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ValidationFailure() when validation != null:
return validation(_that.correlationId,_that.message,_that.fieldErrors);case UnauthenticatedFailure() when unauthenticated != null:
return unauthenticated(_that.correlationId,_that.message);case ForbiddenFailure() when forbidden != null:
return forbidden(_that.correlationId,_that.message);case NotFoundFailure() when notFound != null:
return notFound(_that.correlationId,_that.message);case ConflictFailure() when conflict != null:
return conflict(_that.correlationId,_that.message);case ContentBlockedFailure() when contentBlocked != null:
return contentBlocked(_that.correlationId,_that.message);case OutfitRuleViolationFailure() when outfitRuleViolation != null:
return outfitRuleViolation(_that.correlationId,_that.message);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that.correlationId,_that.message);case UpstreamFailure() when upstream != null:
return upstream(_that.correlationId,_that.message);case UnavailableFailure() when unavailable != null:
return unavailable(_that.correlationId,_that.message);case NetworkFailure() when network != null:
return network(_that.correlationId,_that.message);case TimedOutFailure() when timedOut != null:
return timedOut(_that.correlationId,_that.message);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.correlationId,_that.message);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( String? correlationId,  String? message,  Map<String, String> fieldErrors)  validation,required TResult Function( String? correlationId,  String? message)  unauthenticated,required TResult Function( String? correlationId,  String? message)  forbidden,required TResult Function( String? correlationId,  String? message)  notFound,required TResult Function( String? correlationId,  String? message)  conflict,required TResult Function( String? correlationId,  String? message)  contentBlocked,required TResult Function( String? correlationId,  String? message)  outfitRuleViolation,required TResult Function( String? correlationId,  String? message)  rateLimited,required TResult Function( String? correlationId,  String? message)  upstream,required TResult Function( String? correlationId,  String? message)  unavailable,required TResult Function( String? correlationId,  String? message)  network,required TResult Function( String? correlationId,  String? message)  timedOut,required TResult Function( String? correlationId,  String? message)  unexpected,}) {final _that = this;
switch (_that) {
case ValidationFailure():
return validation(_that.correlationId,_that.message,_that.fieldErrors);case UnauthenticatedFailure():
return unauthenticated(_that.correlationId,_that.message);case ForbiddenFailure():
return forbidden(_that.correlationId,_that.message);case NotFoundFailure():
return notFound(_that.correlationId,_that.message);case ConflictFailure():
return conflict(_that.correlationId,_that.message);case ContentBlockedFailure():
return contentBlocked(_that.correlationId,_that.message);case OutfitRuleViolationFailure():
return outfitRuleViolation(_that.correlationId,_that.message);case RateLimitedFailure():
return rateLimited(_that.correlationId,_that.message);case UpstreamFailure():
return upstream(_that.correlationId,_that.message);case UnavailableFailure():
return unavailable(_that.correlationId,_that.message);case NetworkFailure():
return network(_that.correlationId,_that.message);case TimedOutFailure():
return timedOut(_that.correlationId,_that.message);case UnexpectedFailure():
return unexpected(_that.correlationId,_that.message);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( String? correlationId,  String? message,  Map<String, String> fieldErrors)?  validation,TResult? Function( String? correlationId,  String? message)?  unauthenticated,TResult? Function( String? correlationId,  String? message)?  forbidden,TResult? Function( String? correlationId,  String? message)?  notFound,TResult? Function( String? correlationId,  String? message)?  conflict,TResult? Function( String? correlationId,  String? message)?  contentBlocked,TResult? Function( String? correlationId,  String? message)?  outfitRuleViolation,TResult? Function( String? correlationId,  String? message)?  rateLimited,TResult? Function( String? correlationId,  String? message)?  upstream,TResult? Function( String? correlationId,  String? message)?  unavailable,TResult? Function( String? correlationId,  String? message)?  network,TResult? Function( String? correlationId,  String? message)?  timedOut,TResult? Function( String? correlationId,  String? message)?  unexpected,}) {final _that = this;
switch (_that) {
case ValidationFailure() when validation != null:
return validation(_that.correlationId,_that.message,_that.fieldErrors);case UnauthenticatedFailure() when unauthenticated != null:
return unauthenticated(_that.correlationId,_that.message);case ForbiddenFailure() when forbidden != null:
return forbidden(_that.correlationId,_that.message);case NotFoundFailure() when notFound != null:
return notFound(_that.correlationId,_that.message);case ConflictFailure() when conflict != null:
return conflict(_that.correlationId,_that.message);case ContentBlockedFailure() when contentBlocked != null:
return contentBlocked(_that.correlationId,_that.message);case OutfitRuleViolationFailure() when outfitRuleViolation != null:
return outfitRuleViolation(_that.correlationId,_that.message);case RateLimitedFailure() when rateLimited != null:
return rateLimited(_that.correlationId,_that.message);case UpstreamFailure() when upstream != null:
return upstream(_that.correlationId,_that.message);case UnavailableFailure() when unavailable != null:
return unavailable(_that.correlationId,_that.message);case NetworkFailure() when network != null:
return network(_that.correlationId,_that.message);case TimedOutFailure() when timedOut != null:
return timedOut(_that.correlationId,_that.message);case UnexpectedFailure() when unexpected != null:
return unexpected(_that.correlationId,_that.message);case _:
  return null;

}
}

}

/// @nodoc


class ValidationFailure implements AppFailure {
  const ValidationFailure({this.correlationId, this.message,  Map<String, String> fieldErrors = const <String, String>{}}): _fieldErrors = fieldErrors;
  

@override final  String? correlationId;
@override final  String? message;
 final  Map<String, String> _fieldErrors;
@JsonKey() Map<String, String> get fieldErrors {
  if (_fieldErrors is EqualUnmodifiableMapView) return _fieldErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_fieldErrors);
}


/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ValidationFailureCopyWith<ValidationFailure> get copyWith => _$ValidationFailureCopyWithImpl<ValidationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ValidationFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message)&&const DeepCollectionEquality().equals(other.fieldErrors, _fieldErrors));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message,const DeepCollectionEquality().hash(_fieldErrors));
}

@override
String toString() {
    return 'AppFailure.validation(correlationId: $correlationId, message: $message, fieldErrors: $fieldErrors)';
}


}

/// @nodoc
abstract mixin class $ValidationFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $ValidationFailureCopyWith(ValidationFailure value, $Res Function(ValidationFailure) _then) = _$ValidationFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message, Map<String, String> fieldErrors
});




}
/// @nodoc
class _$ValidationFailureCopyWithImpl<$Res>
    implements $ValidationFailureCopyWith<$Res> {
  _$ValidationFailureCopyWithImpl(this._self, this._then);

  final ValidationFailure _self;
  final $Res Function(ValidationFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,Object? fieldErrors = null,}) {
  return _then(ValidationFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,fieldErrors: null == fieldErrors ? _self._fieldErrors : fieldErrors // ignore: cast_nullable_to_non_nullable
as Map<String, String>,
  ));
}


}

/// @nodoc


class UnauthenticatedFailure implements AppFailure {
  const UnauthenticatedFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnauthenticatedFailureCopyWith<UnauthenticatedFailure> get copyWith => _$UnauthenticatedFailureCopyWithImpl<UnauthenticatedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnauthenticatedFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.unauthenticated(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $UnauthenticatedFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $UnauthenticatedFailureCopyWith(UnauthenticatedFailure value, $Res Function(UnauthenticatedFailure) _then) = _$UnauthenticatedFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$UnauthenticatedFailureCopyWithImpl<$Res>
    implements $UnauthenticatedFailureCopyWith<$Res> {
  _$UnauthenticatedFailureCopyWithImpl(this._self, this._then);

  final UnauthenticatedFailure _self;
  final $Res Function(UnauthenticatedFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(UnauthenticatedFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ForbiddenFailure implements AppFailure {
  const ForbiddenFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ForbiddenFailureCopyWith<ForbiddenFailure> get copyWith => _$ForbiddenFailureCopyWithImpl<ForbiddenFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ForbiddenFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.forbidden(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $ForbiddenFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $ForbiddenFailureCopyWith(ForbiddenFailure value, $Res Function(ForbiddenFailure) _then) = _$ForbiddenFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$ForbiddenFailureCopyWithImpl<$Res>
    implements $ForbiddenFailureCopyWith<$Res> {
  _$ForbiddenFailureCopyWithImpl(this._self, this._then);

  final ForbiddenFailure _self;
  final $Res Function(ForbiddenFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(ForbiddenFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class NotFoundFailure implements AppFailure {
  const NotFoundFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotFoundFailureCopyWith<NotFoundFailure> get copyWith => _$NotFoundFailureCopyWithImpl<NotFoundFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotFoundFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.notFound(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $NotFoundFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $NotFoundFailureCopyWith(NotFoundFailure value, $Res Function(NotFoundFailure) _then) = _$NotFoundFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$NotFoundFailureCopyWithImpl<$Res>
    implements $NotFoundFailureCopyWith<$Res> {
  _$NotFoundFailureCopyWithImpl(this._self, this._then);

  final NotFoundFailure _self;
  final $Res Function(NotFoundFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(NotFoundFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ConflictFailure implements AppFailure {
  const ConflictFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConflictFailureCopyWith<ConflictFailure> get copyWith => _$ConflictFailureCopyWithImpl<ConflictFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ConflictFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.conflict(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $ConflictFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $ConflictFailureCopyWith(ConflictFailure value, $Res Function(ConflictFailure) _then) = _$ConflictFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$ConflictFailureCopyWithImpl<$Res>
    implements $ConflictFailureCopyWith<$Res> {
  _$ConflictFailureCopyWithImpl(this._self, this._then);

  final ConflictFailure _self;
  final $Res Function(ConflictFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(ConflictFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ContentBlockedFailure implements AppFailure {
  const ContentBlockedFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ContentBlockedFailureCopyWith<ContentBlockedFailure> get copyWith => _$ContentBlockedFailureCopyWithImpl<ContentBlockedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ContentBlockedFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.contentBlocked(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $ContentBlockedFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $ContentBlockedFailureCopyWith(ContentBlockedFailure value, $Res Function(ContentBlockedFailure) _then) = _$ContentBlockedFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$ContentBlockedFailureCopyWithImpl<$Res>
    implements $ContentBlockedFailureCopyWith<$Res> {
  _$ContentBlockedFailureCopyWithImpl(this._self, this._then);

  final ContentBlockedFailure _self;
  final $Res Function(ContentBlockedFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(ContentBlockedFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class OutfitRuleViolationFailure implements AppFailure {
  const OutfitRuleViolationFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitRuleViolationFailureCopyWith<OutfitRuleViolationFailure> get copyWith => _$OutfitRuleViolationFailureCopyWithImpl<OutfitRuleViolationFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitRuleViolationFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.outfitRuleViolation(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $OutfitRuleViolationFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $OutfitRuleViolationFailureCopyWith(OutfitRuleViolationFailure value, $Res Function(OutfitRuleViolationFailure) _then) = _$OutfitRuleViolationFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$OutfitRuleViolationFailureCopyWithImpl<$Res>
    implements $OutfitRuleViolationFailureCopyWith<$Res> {
  _$OutfitRuleViolationFailureCopyWithImpl(this._self, this._then);

  final OutfitRuleViolationFailure _self;
  final $Res Function(OutfitRuleViolationFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(OutfitRuleViolationFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class RateLimitedFailure implements AppFailure {
  const RateLimitedFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RateLimitedFailureCopyWith<RateLimitedFailure> get copyWith => _$RateLimitedFailureCopyWithImpl<RateLimitedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RateLimitedFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.rateLimited(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $RateLimitedFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $RateLimitedFailureCopyWith(RateLimitedFailure value, $Res Function(RateLimitedFailure) _then) = _$RateLimitedFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$RateLimitedFailureCopyWithImpl<$Res>
    implements $RateLimitedFailureCopyWith<$Res> {
  _$RateLimitedFailureCopyWithImpl(this._self, this._then);

  final RateLimitedFailure _self;
  final $Res Function(RateLimitedFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(RateLimitedFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UpstreamFailure implements AppFailure {
  const UpstreamFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UpstreamFailureCopyWith<UpstreamFailure> get copyWith => _$UpstreamFailureCopyWithImpl<UpstreamFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UpstreamFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.upstream(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $UpstreamFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $UpstreamFailureCopyWith(UpstreamFailure value, $Res Function(UpstreamFailure) _then) = _$UpstreamFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$UpstreamFailureCopyWithImpl<$Res>
    implements $UpstreamFailureCopyWith<$Res> {
  _$UpstreamFailureCopyWithImpl(this._self, this._then);

  final UpstreamFailure _self;
  final $Res Function(UpstreamFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(UpstreamFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UnavailableFailure implements AppFailure {
  const UnavailableFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnavailableFailureCopyWith<UnavailableFailure> get copyWith => _$UnavailableFailureCopyWithImpl<UnavailableFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnavailableFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.unavailable(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $UnavailableFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $UnavailableFailureCopyWith(UnavailableFailure value, $Res Function(UnavailableFailure) _then) = _$UnavailableFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$UnavailableFailureCopyWithImpl<$Res>
    implements $UnavailableFailureCopyWith<$Res> {
  _$UnavailableFailureCopyWithImpl(this._self, this._then);

  final UnavailableFailure _self;
  final $Res Function(UnavailableFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(UnavailableFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class NetworkFailure implements AppFailure {
  const NetworkFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NetworkFailureCopyWith<NetworkFailure> get copyWith => _$NetworkFailureCopyWithImpl<NetworkFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NetworkFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.network(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $NetworkFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $NetworkFailureCopyWith(NetworkFailure value, $Res Function(NetworkFailure) _then) = _$NetworkFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$NetworkFailureCopyWithImpl<$Res>
    implements $NetworkFailureCopyWith<$Res> {
  _$NetworkFailureCopyWithImpl(this._self, this._then);

  final NetworkFailure _self;
  final $Res Function(NetworkFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(NetworkFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class TimedOutFailure implements AppFailure {
  const TimedOutFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TimedOutFailureCopyWith<TimedOutFailure> get copyWith => _$TimedOutFailureCopyWithImpl<TimedOutFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TimedOutFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.timedOut(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $TimedOutFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $TimedOutFailureCopyWith(TimedOutFailure value, $Res Function(TimedOutFailure) _then) = _$TimedOutFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$TimedOutFailureCopyWithImpl<$Res>
    implements $TimedOutFailureCopyWith<$Res> {
  _$TimedOutFailureCopyWithImpl(this._self, this._then);

  final TimedOutFailure _self;
  final $Res Function(TimedOutFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(TimedOutFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class UnexpectedFailure implements AppFailure {
  const UnexpectedFailure({this.correlationId, this.message});
  

@override final  String? correlationId;
@override final  String? message;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UnexpectedFailureCopyWith<UnexpectedFailure> get copyWith => _$UnexpectedFailureCopyWithImpl<UnexpectedFailure>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is UnexpectedFailure&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,correlationId,message);
}

@override
String toString() {
    return 'AppFailure.unexpected(correlationId: $correlationId, message: $message)';
}


}

/// @nodoc
abstract mixin class $UnexpectedFailureCopyWith<$Res> implements $AppFailureCopyWith<$Res> {
  factory $UnexpectedFailureCopyWith(UnexpectedFailure value, $Res Function(UnexpectedFailure) _then) = _$UnexpectedFailureCopyWithImpl;
@override @useResult
$Res call({
 String? correlationId, String? message
});




}
/// @nodoc
class _$UnexpectedFailureCopyWithImpl<$Res>
    implements $UnexpectedFailureCopyWith<$Res> {
  _$UnexpectedFailureCopyWithImpl(this._self, this._then);

  final UnexpectedFailure _self;
  final $Res Function(UnexpectedFailure) _then;

/// Create a copy of AppFailure
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? correlationId = freezed,Object? message = freezed,}) {
  return _then(UnexpectedFailure(
correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,message: freezed == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
