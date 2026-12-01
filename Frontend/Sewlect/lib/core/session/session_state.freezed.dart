// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'session_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SessionState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionState()';
}


}

/// @nodoc
class $SessionStateCopyWith<$Res>  {
$SessionStateCopyWith(SessionState _, $Res Function(SessionState) __);
}


/// Adds pattern-matching-related methods to [SessionState].
extension SessionStatePatterns on SessionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SessionUnknown value)?  unknown,TResult Function( SessionSignedIn value)?  signedIn,TResult Function( SessionSignedOut value)?  signedOut,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown(_that);case SessionSignedIn() when signedIn != null:
return signedIn(_that);case SessionSignedOut() when signedOut != null:
return signedOut(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SessionUnknown value)  unknown,required TResult Function( SessionSignedIn value)  signedIn,required TResult Function( SessionSignedOut value)  signedOut,}){
final _that = this;
switch (_that) {
case SessionUnknown():
return unknown(_that);case SessionSignedIn():
return signedIn(_that);case SessionSignedOut():
return signedOut(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SessionUnknown value)?  unknown,TResult? Function( SessionSignedIn value)?  signedIn,TResult? Function( SessionSignedOut value)?  signedOut,}){
final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown(_that);case SessionSignedIn() when signedIn != null:
return signedIn(_that);case SessionSignedOut() when signedOut != null:
return signedOut(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  unknown,TResult Function()?  signedIn,TResult Function( SignedOutReason reason)?  signedOut,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown();case SessionSignedIn() when signedIn != null:
return signedIn();case SessionSignedOut() when signedOut != null:
return signedOut(_that.reason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  unknown,required TResult Function()  signedIn,required TResult Function( SignedOutReason reason)  signedOut,}) {final _that = this;
switch (_that) {
case SessionUnknown():
return unknown();case SessionSignedIn():
return signedIn();case SessionSignedOut():
return signedOut(_that.reason);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  unknown,TResult? Function()?  signedIn,TResult? Function( SignedOutReason reason)?  signedOut,}) {final _that = this;
switch (_that) {
case SessionUnknown() when unknown != null:
return unknown();case SessionSignedIn() when signedIn != null:
return signedIn();case SessionSignedOut() when signedOut != null:
return signedOut(_that.reason);case _:
  return null;

}
}

}

/// @nodoc


class SessionUnknown implements SessionState {
  const SessionUnknown();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionUnknown);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionState.unknown()';
}


}




/// @nodoc


class SessionSignedIn implements SessionState {
  const SessionSignedIn();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSignedIn);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SessionState.signedIn()';
}


}




/// @nodoc


class SessionSignedOut implements SessionState {
  const SessionSignedOut({required this.reason});
  

 final  SignedOutReason reason;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SessionSignedOutCopyWith<SessionSignedOut> get copyWith => _$SessionSignedOutCopyWithImpl<SessionSignedOut>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SessionSignedOut&&(identical(other.reason, reason) || other.reason == reason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reason);
}

@override
String toString() {
    return 'SessionState.signedOut(reason: $reason)';
}


}

/// @nodoc
abstract mixin class $SessionSignedOutCopyWith<$Res> implements $SessionStateCopyWith<$Res> {
  factory $SessionSignedOutCopyWith(SessionSignedOut value, $Res Function(SessionSignedOut) _then) = _$SessionSignedOutCopyWithImpl;
@useResult
$Res call({
 SignedOutReason reason
});




}
/// @nodoc
class _$SessionSignedOutCopyWithImpl<$Res>
    implements $SessionSignedOutCopyWith<$Res> {
  _$SessionSignedOutCopyWithImpl(this._self, this._then);

  final SessionSignedOut _self;
  final $Res Function(SessionSignedOut) _then;

/// Create a copy of SessionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reason = null,}) {
  return _then(SessionSignedOut(
reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as SignedOutReason,
  ));
}


}

// dart format on
