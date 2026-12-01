// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'onboarding_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OnboardingMessage {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingMessage()';
}


}

/// @nodoc
class $OnboardingMessageCopyWith<$Res>  {
$OnboardingMessageCopyWith(OnboardingMessage _, $Res Function(OnboardingMessage) __);
}


/// Adds pattern-matching-related methods to [OnboardingMessage].
extension OnboardingMessagePatterns on OnboardingMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( OnboardingDisplayNameMessage value)?  displayName,TResult Function( OnboardingBirthDateMessage value)?  birthDate,TResult Function( OnboardingMeasurementMessage value)?  measurement,TResult Function( OnboardingStylesRequiredMessage value)?  stylesRequired,TResult Function( OnboardingCheckDetailsMessage value)?  checkDetails,TResult Function( OnboardingServerMessage value)?  server,required TResult orElse(),}){
final _that = this;
switch (_that) {
case OnboardingDisplayNameMessage() when displayName != null:
return displayName(_that);case OnboardingBirthDateMessage() when birthDate != null:
return birthDate(_that);case OnboardingMeasurementMessage() when measurement != null:
return measurement(_that);case OnboardingStylesRequiredMessage() when stylesRequired != null:
return stylesRequired(_that);case OnboardingCheckDetailsMessage() when checkDetails != null:
return checkDetails(_that);case OnboardingServerMessage() when server != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( OnboardingDisplayNameMessage value)  displayName,required TResult Function( OnboardingBirthDateMessage value)  birthDate,required TResult Function( OnboardingMeasurementMessage value)  measurement,required TResult Function( OnboardingStylesRequiredMessage value)  stylesRequired,required TResult Function( OnboardingCheckDetailsMessage value)  checkDetails,required TResult Function( OnboardingServerMessage value)  server,}){
final _that = this;
switch (_that) {
case OnboardingDisplayNameMessage():
return displayName(_that);case OnboardingBirthDateMessage():
return birthDate(_that);case OnboardingMeasurementMessage():
return measurement(_that);case OnboardingStylesRequiredMessage():
return stylesRequired(_that);case OnboardingCheckDetailsMessage():
return checkDetails(_that);case OnboardingServerMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( OnboardingDisplayNameMessage value)?  displayName,TResult? Function( OnboardingBirthDateMessage value)?  birthDate,TResult? Function( OnboardingMeasurementMessage value)?  measurement,TResult? Function( OnboardingStylesRequiredMessage value)?  stylesRequired,TResult? Function( OnboardingCheckDetailsMessage value)?  checkDetails,TResult? Function( OnboardingServerMessage value)?  server,}){
final _that = this;
switch (_that) {
case OnboardingDisplayNameMessage() when displayName != null:
return displayName(_that);case OnboardingBirthDateMessage() when birthDate != null:
return birthDate(_that);case OnboardingMeasurementMessage() when measurement != null:
return measurement(_that);case OnboardingStylesRequiredMessage() when stylesRequired != null:
return stylesRequired(_that);case OnboardingCheckDetailsMessage() when checkDetails != null:
return checkDetails(_that);case OnboardingServerMessage() when server != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( DisplayNameIssue issue)?  displayName,TResult Function( BirthDateIssue issue)?  birthDate,TResult Function( MeasurementIssue issue,  MeasurementKind kind)?  measurement,TResult Function()?  stylesRequired,TResult Function()?  checkDetails,TResult Function( String text)?  server,required TResult orElse(),}) {final _that = this;
switch (_that) {
case OnboardingDisplayNameMessage() when displayName != null:
return displayName(_that.issue);case OnboardingBirthDateMessage() when birthDate != null:
return birthDate(_that.issue);case OnboardingMeasurementMessage() when measurement != null:
return measurement(_that.issue,_that.kind);case OnboardingStylesRequiredMessage() when stylesRequired != null:
return stylesRequired();case OnboardingCheckDetailsMessage() when checkDetails != null:
return checkDetails();case OnboardingServerMessage() when server != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( DisplayNameIssue issue)  displayName,required TResult Function( BirthDateIssue issue)  birthDate,required TResult Function( MeasurementIssue issue,  MeasurementKind kind)  measurement,required TResult Function()  stylesRequired,required TResult Function()  checkDetails,required TResult Function( String text)  server,}) {final _that = this;
switch (_that) {
case OnboardingDisplayNameMessage():
return displayName(_that.issue);case OnboardingBirthDateMessage():
return birthDate(_that.issue);case OnboardingMeasurementMessage():
return measurement(_that.issue,_that.kind);case OnboardingStylesRequiredMessage():
return stylesRequired();case OnboardingCheckDetailsMessage():
return checkDetails();case OnboardingServerMessage():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( DisplayNameIssue issue)?  displayName,TResult? Function( BirthDateIssue issue)?  birthDate,TResult? Function( MeasurementIssue issue,  MeasurementKind kind)?  measurement,TResult? Function()?  stylesRequired,TResult? Function()?  checkDetails,TResult? Function( String text)?  server,}) {final _that = this;
switch (_that) {
case OnboardingDisplayNameMessage() when displayName != null:
return displayName(_that.issue);case OnboardingBirthDateMessage() when birthDate != null:
return birthDate(_that.issue);case OnboardingMeasurementMessage() when measurement != null:
return measurement(_that.issue,_that.kind);case OnboardingStylesRequiredMessage() when stylesRequired != null:
return stylesRequired();case OnboardingCheckDetailsMessage() when checkDetails != null:
return checkDetails();case OnboardingServerMessage() when server != null:
return server(_that.text);case _:
  return null;

}
}

}

/// @nodoc


class OnboardingDisplayNameMessage implements OnboardingMessage {
  const OnboardingDisplayNameMessage(this.issue);
  

 final  DisplayNameIssue issue;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingDisplayNameMessageCopyWith<OnboardingDisplayNameMessage> get copyWith => _$OnboardingDisplayNameMessageCopyWithImpl<OnboardingDisplayNameMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingDisplayNameMessage&&(identical(other.issue, issue) || other.issue == issue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issue);
}

@override
String toString() {
    return 'OnboardingMessage.displayName(issue: $issue)';
}


}

/// @nodoc
abstract mixin class $OnboardingDisplayNameMessageCopyWith<$Res> implements $OnboardingMessageCopyWith<$Res> {
  factory $OnboardingDisplayNameMessageCopyWith(OnboardingDisplayNameMessage value, $Res Function(OnboardingDisplayNameMessage) _then) = _$OnboardingDisplayNameMessageCopyWithImpl;
@useResult
$Res call({
 DisplayNameIssue issue
});




}
/// @nodoc
class _$OnboardingDisplayNameMessageCopyWithImpl<$Res>
    implements $OnboardingDisplayNameMessageCopyWith<$Res> {
  _$OnboardingDisplayNameMessageCopyWithImpl(this._self, this._then);

  final OnboardingDisplayNameMessage _self;
  final $Res Function(OnboardingDisplayNameMessage) _then;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,}) {
  return _then(OnboardingDisplayNameMessage(
null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as DisplayNameIssue,
  ));
}


}

/// @nodoc


class OnboardingBirthDateMessage implements OnboardingMessage {
  const OnboardingBirthDateMessage(this.issue);
  

 final  BirthDateIssue issue;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingBirthDateMessageCopyWith<OnboardingBirthDateMessage> get copyWith => _$OnboardingBirthDateMessageCopyWithImpl<OnboardingBirthDateMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingBirthDateMessage&&(identical(other.issue, issue) || other.issue == issue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issue);
}

@override
String toString() {
    return 'OnboardingMessage.birthDate(issue: $issue)';
}


}

/// @nodoc
abstract mixin class $OnboardingBirthDateMessageCopyWith<$Res> implements $OnboardingMessageCopyWith<$Res> {
  factory $OnboardingBirthDateMessageCopyWith(OnboardingBirthDateMessage value, $Res Function(OnboardingBirthDateMessage) _then) = _$OnboardingBirthDateMessageCopyWithImpl;
@useResult
$Res call({
 BirthDateIssue issue
});




}
/// @nodoc
class _$OnboardingBirthDateMessageCopyWithImpl<$Res>
    implements $OnboardingBirthDateMessageCopyWith<$Res> {
  _$OnboardingBirthDateMessageCopyWithImpl(this._self, this._then);

  final OnboardingBirthDateMessage _self;
  final $Res Function(OnboardingBirthDateMessage) _then;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,}) {
  return _then(OnboardingBirthDateMessage(
null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as BirthDateIssue,
  ));
}


}

/// @nodoc


class OnboardingMeasurementMessage implements OnboardingMessage {
  const OnboardingMeasurementMessage(this.issue, this.kind);
  

 final  MeasurementIssue issue;
 final  MeasurementKind kind;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingMeasurementMessageCopyWith<OnboardingMeasurementMessage> get copyWith => _$OnboardingMeasurementMessageCopyWithImpl<OnboardingMeasurementMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingMeasurementMessage&&(identical(other.issue, issue) || other.issue == issue)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,issue,kind);
}

@override
String toString() {
    return 'OnboardingMessage.measurement(issue: $issue, kind: $kind)';
}


}

/// @nodoc
abstract mixin class $OnboardingMeasurementMessageCopyWith<$Res> implements $OnboardingMessageCopyWith<$Res> {
  factory $OnboardingMeasurementMessageCopyWith(OnboardingMeasurementMessage value, $Res Function(OnboardingMeasurementMessage) _then) = _$OnboardingMeasurementMessageCopyWithImpl;
@useResult
$Res call({
 MeasurementIssue issue, MeasurementKind kind
});




}
/// @nodoc
class _$OnboardingMeasurementMessageCopyWithImpl<$Res>
    implements $OnboardingMeasurementMessageCopyWith<$Res> {
  _$OnboardingMeasurementMessageCopyWithImpl(this._self, this._then);

  final OnboardingMeasurementMessage _self;
  final $Res Function(OnboardingMeasurementMessage) _then;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? issue = null,Object? kind = null,}) {
  return _then(OnboardingMeasurementMessage(
null == issue ? _self.issue : issue // ignore: cast_nullable_to_non_nullable
as MeasurementIssue,null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as MeasurementKind,
  ));
}


}

/// @nodoc


class OnboardingStylesRequiredMessage implements OnboardingMessage {
  const OnboardingStylesRequiredMessage();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingStylesRequiredMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingMessage.stylesRequired()';
}


}




/// @nodoc


class OnboardingCheckDetailsMessage implements OnboardingMessage {
  const OnboardingCheckDetailsMessage();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingCheckDetailsMessage);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'OnboardingMessage.checkDetails()';
}


}




/// @nodoc


class OnboardingServerMessage implements OnboardingMessage {
  const OnboardingServerMessage(this.text);
  

 final  String text;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OnboardingServerMessageCopyWith<OnboardingServerMessage> get copyWith => _$OnboardingServerMessageCopyWithImpl<OnboardingServerMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is OnboardingServerMessage&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'OnboardingMessage.server(text: $text)';
}


}

/// @nodoc
abstract mixin class $OnboardingServerMessageCopyWith<$Res> implements $OnboardingMessageCopyWith<$Res> {
  factory $OnboardingServerMessageCopyWith(OnboardingServerMessage value, $Res Function(OnboardingServerMessage) _then) = _$OnboardingServerMessageCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$OnboardingServerMessageCopyWithImpl<$Res>
    implements $OnboardingServerMessageCopyWith<$Res> {
  _$OnboardingServerMessageCopyWithImpl(this._self, this._then);

  final OnboardingServerMessage _self;
  final $Res Function(OnboardingServerMessage) _then;

/// Create a copy of OnboardingMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(OnboardingServerMessage(
null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
