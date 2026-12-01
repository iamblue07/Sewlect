// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auth_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuthMessage {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthMessage()';
}


}

/// @nodoc
class $AuthMessageCopyWith<$Res>  {
$AuthMessageCopyWith(AuthMessage _, $Res Function(AuthMessage) __);
}


/// Adds pattern-matching-related methods to [AuthMessage].
extension AuthMessagePatterns on AuthMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( AuthEmailMessage value)?  email,TResult Function( AuthPasswordMessage value)?  password,TResult Function( AuthEmailTakenMessage value)?  emailTaken,TResult Function( AuthWrongCredentialsMessage value)?  wrongCredentials,TResult Function( AuthTooManyAttemptsMessage value)?  tooManyAttempts,TResult Function( AuthCheckDetailsMessage value)?  checkDetails,TResult Function( AuthServerMessage value)?  server,required TResult orElse(),}){
final _that = this;
switch (_that) {
case AuthEmailMessage() when email != null:
return email(_that);case AuthPasswordMessage() when password != null:
return password(_that);case AuthEmailTakenMessage() when emailTaken != null:
return emailTaken(_that);case AuthWrongCredentialsMessage() when wrongCredentials != null:
return wrongCredentials(_that);case AuthTooManyAttemptsMessage() when tooManyAttempts != null:
return tooManyAttempts(_that);case AuthCheckDetailsMessage() when checkDetails != null:
return checkDetails(_that);case AuthServerMessage() when server != null:
return server(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( AuthEmailMessage value)  email,required TResult Function( AuthPasswordMessage value)  password,required TResult Function( AuthEmailTakenMessage value)  emailTaken,required TResult Function( AuthWrongCredentialsMessage value)  wrongCredentials,required TResult Function( AuthTooManyAttemptsMessage value)  tooManyAttempts,required TResult Function( AuthCheckDetailsMessage value)  checkDetails,required TResult Function( AuthServerMessage value)  server,}){
final _that = this;
switch (_that) {
case AuthEmailMessage():
return email(_that);case AuthPasswordMessage():
return password(_that);case AuthEmailTakenMessage():
return emailTaken(_that);case AuthWrongCredentialsMessage():
return wrongCredentials(_that);case AuthTooManyAttemptsMessage():
return tooManyAttempts(_that);case AuthCheckDetailsMessage():
return checkDetails(_that);case AuthServerMessage():
return server(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( AuthEmailMessage value)?  email,TResult? Function( AuthPasswordMessage value)?  password,TResult? Function( AuthEmailTakenMessage value)?  emailTaken,TResult? Function( AuthWrongCredentialsMessage value)?  wrongCredentials,TResult? Function( AuthTooManyAttemptsMessage value)?  tooManyAttempts,TResult? Function( AuthCheckDetailsMessage value)?  checkDetails,TResult? Function( AuthServerMessage value)?  server,}){
final _that = this;
switch (_that) {
case AuthEmailMessage() when email != null:
return email(_that);case AuthPasswordMessage() when password != null:
return password(_that);case AuthEmailTakenMessage() when emailTaken != null:
return emailTaken(_that);case AuthWrongCredentialsMessage() when wrongCredentials != null:
return wrongCredentials(_that);case AuthTooManyAttemptsMessage() when tooManyAttempts != null:
return tooManyAttempts(_that);case AuthCheckDetailsMessage() when checkDetails != null:
return checkDetails(_that);case AuthServerMessage() when server != null:
return server(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( EmailIssue issue)?  email,TResult Function( PasswordIssue issue)?  password,TResult Function()?  emailTaken,TResult Function()?  wrongCredentials,TResult Function()?  tooManyAttempts,TResult Function()?  checkDetails,TResult Function( String text)?  server,required TResult orElse(),}) {final _that = this;
switch (_that) {
case AuthEmailMessage() when email != null:
return email(_that.issue);case AuthPasswordMessage() when password != null:
return password(_that.issue);case AuthEmailTakenMessage() when emailTaken != null:
return emailTaken();case AuthWrongCredentialsMessage() when wrongCredentials != null:
return wrongCredentials();case AuthTooManyAttemptsMessage() when tooManyAttempts != null:
return tooManyAttempts();case AuthCheckDetailsMessage() when checkDetails != null:
return checkDetails();case AuthServerMessage() when server != null:
return server(_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( EmailIssue issue)  email,required TResult Function( PasswordIssue issue)  password,required TResult Function()  emailTaken,required TResult Function()  wrongCredentials,required TResult Function()  tooManyAttempts,required TResult Function()  checkDetails,required TResult Function( String text)  server,}) {final _that = this;
switch (_that) {
case AuthEmailMessage():
return email(_that.issue);case AuthPasswordMessage():
return password(_that.issue);case AuthEmailTakenMessage():
return emailTaken();case AuthWrongCredentialsMessage():
return wrongCredentials();case AuthTooManyAttemptsMessage():
return tooManyAttempts();case AuthCheckDetailsMessage():
return checkDetails();case AuthServerMessage():
return server(_that.text);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( EmailIssue issue)?  email,TResult? Function( PasswordIssue issue)?  password,TResult? Function()?  emailTaken,TResult? Function()?  wrongCredentials,TResult? Function()?  tooManyAttempts,TResult? Function()?  checkDetails,TResult? Function( String text)?  server,}) {final _that = this;
switch (_that) {
case AuthEmailMessage() when email != null:
return email(_that.issue);case AuthPasswordMessage() when password != null:
return password(_that.issue);case AuthEmailTakenMessage() when emailTaken != null:
return emailTaken();case AuthWrongCredentialsMessage() when wrongCredentials != null:
return wrongCredentials();case AuthTooManyAttemptsMessage() when tooManyAttempts != null:
return tooManyAttempts();case AuthCheckDetailsMessage() when checkDetails != null:
return checkDetails();case AuthServerMessage() when server != null:
return server(_that.text);case _:
  return null;

}
}

}

/// @nodoc


class AuthEmailMessage implements AuthMessage {
  const AuthEmailMessage(this.issue);
  

 final  EmailIssue issue;

/// Create a copy of AuthMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthEmailMessageCopyWith<AuthEmailMessage> get copyWith => _$AuthEmailMessageCopyWithImpl<AuthEmailMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEmailMessage&&(identical(other.issue, issue) || other.issue == issue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issue);
}

@override
String toString() {
    return 'AuthMessage.email(issue: $issue)';
}


}

/// @nodoc
abstract mixin class $AuthEmailMessageCopyWith<$Res> implements $AuthMessageCopyWith<$Res> {
  factory $AuthEmailMessageCopyWith(AuthEmailMessage value, $Res Function(AuthEmailMessage) _then) = _$AuthEmailMessageCopyWithImpl;
@useResult
$Res call({
 EmailIssue issue
});




}
/// @nodoc
class _$AuthEmailMessageCopyWithImpl<$Res>
    implements $AuthEmailMessageCopyWith<$Res> {
  _$AuthEmailMessageCopyWithImpl(this._self, this._then);

  final AuthEmailMessage _self;
  final $Res Function(AuthEmailMessage) _then;

/// Create a copy of AuthMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,}) {
  return _then(AuthEmailMessage(
null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as EmailIssue,
  ));
}


}

/// @nodoc


class AuthPasswordMessage implements AuthMessage {
  const AuthPasswordMessage(this.issue);
  

 final  PasswordIssue issue;

/// Create a copy of AuthMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthPasswordMessageCopyWith<AuthPasswordMessage> get copyWith => _$AuthPasswordMessageCopyWithImpl<AuthPasswordMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthPasswordMessage&&(identical(other.issue, issue) || other.issue == issue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issue);
}

@override
String toString() {
    return 'AuthMessage.password(issue: $issue)';
}


}

/// @nodoc
abstract mixin class $AuthPasswordMessageCopyWith<$Res> implements $AuthMessageCopyWith<$Res> {
  factory $AuthPasswordMessageCopyWith(AuthPasswordMessage value, $Res Function(AuthPasswordMessage) _then) = _$AuthPasswordMessageCopyWithImpl;
@useResult
$Res call({
 PasswordIssue issue
});




}
/// @nodoc
class _$AuthPasswordMessageCopyWithImpl<$Res>
    implements $AuthPasswordMessageCopyWith<$Res> {
  _$AuthPasswordMessageCopyWithImpl(this._self, this._then);

  final AuthPasswordMessage _self;
  final $Res Function(AuthPasswordMessage) _then;

/// Create a copy of AuthMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,}) {
  return _then(AuthPasswordMessage(
null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as PasswordIssue,
  ));
}


}

/// @nodoc


class AuthEmailTakenMessage implements AuthMessage {
  const AuthEmailTakenMessage();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthEmailTakenMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthMessage.emailTaken()';
}


}




/// @nodoc


class AuthWrongCredentialsMessage implements AuthMessage {
  const AuthWrongCredentialsMessage();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthWrongCredentialsMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthMessage.wrongCredentials()';
}


}




/// @nodoc


class AuthTooManyAttemptsMessage implements AuthMessage {
  const AuthTooManyAttemptsMessage();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthTooManyAttemptsMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthMessage.tooManyAttempts()';
}


}




/// @nodoc


class AuthCheckDetailsMessage implements AuthMessage {
  const AuthCheckDetailsMessage();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthCheckDetailsMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'AuthMessage.checkDetails()';
}


}




/// @nodoc


class AuthServerMessage implements AuthMessage {
  const AuthServerMessage(this.text);
  

 final  String text;

/// Create a copy of AuthMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuthServerMessageCopyWith<AuthServerMessage> get copyWith => _$AuthServerMessageCopyWithImpl<AuthServerMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuthServerMessage&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'AuthMessage.server(text: $text)';
}


}

/// @nodoc
abstract mixin class $AuthServerMessageCopyWith<$Res> implements $AuthMessageCopyWith<$Res> {
  factory $AuthServerMessageCopyWith(AuthServerMessage value, $Res Function(AuthServerMessage) _then) = _$AuthServerMessageCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$AuthServerMessageCopyWithImpl<$Res>
    implements $AuthServerMessageCopyWith<$Res> {
  _$AuthServerMessageCopyWithImpl(this._self, this._then);

  final AuthServerMessage _self;
  final $Res Function(AuthServerMessage) _then;

/// Create a copy of AuthMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(AuthServerMessage(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
