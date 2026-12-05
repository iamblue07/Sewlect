// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'password_change.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PasswordChange {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordChange);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PasswordChange()';
}


}

/// @nodoc
class $PasswordChangeCopyWith<$Res>  {
$PasswordChangeCopyWith(PasswordChange _, $Res Function(PasswordChange) __);
}


/// Adds pattern-matching-related methods to [PasswordChange].
extension PasswordChangePatterns on PasswordChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PasswordChangeAccepted value)?  accepted,TResult Function( PasswordChangeWrongPassword value)?  wrongPassword,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PasswordChangeAccepted() when accepted != null:
return accepted(_that);case PasswordChangeWrongPassword() when wrongPassword != null:
return wrongPassword(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PasswordChangeAccepted value)  accepted,required TResult Function( PasswordChangeWrongPassword value)  wrongPassword,}){
final _that = this;
switch (_that) {
case PasswordChangeAccepted():
return accepted(_that);case PasswordChangeWrongPassword():
return wrongPassword(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PasswordChangeAccepted value)?  accepted,TResult? Function( PasswordChangeWrongPassword value)?  wrongPassword,}){
final _that = this;
switch (_that) {
case PasswordChangeAccepted() when accepted != null:
return accepted(_that);case PasswordChangeWrongPassword() when wrongPassword != null:
return wrongPassword(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( TokenPair tokens)?  accepted,TResult Function()?  wrongPassword,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PasswordChangeAccepted() when accepted != null:
return accepted(_that.tokens);case PasswordChangeWrongPassword() when wrongPassword != null:
return wrongPassword();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( TokenPair tokens)  accepted,required TResult Function()  wrongPassword,}) {final _that = this;
switch (_that) {
case PasswordChangeAccepted():
return accepted(_that.tokens);case PasswordChangeWrongPassword():
return wrongPassword();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( TokenPair tokens)?  accepted,TResult? Function()?  wrongPassword,}) {final _that = this;
switch (_that) {
case PasswordChangeAccepted() when accepted != null:
return accepted(_that.tokens);case PasswordChangeWrongPassword() when wrongPassword != null:
return wrongPassword();case _:
  return null;

}
}

}

/// @nodoc


class PasswordChangeAccepted implements PasswordChange {
  const PasswordChangeAccepted(this.tokens);
  

 final  TokenPair tokens;

/// Create a copy of PasswordChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PasswordChangeAcceptedCopyWith<PasswordChangeAccepted> get copyWith => _$PasswordChangeAcceptedCopyWithImpl<PasswordChangeAccepted>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordChangeAccepted&&(identical(other.tokens, tokens) || other.tokens == tokens));
}


@override
int get hashCode {
    return Object.hash(runtimeType,tokens);
}

@override
String toString() {
    return 'PasswordChange.accepted(tokens: $tokens)';
}


}

/// @nodoc
abstract mixin class $PasswordChangeAcceptedCopyWith<$Res> implements $PasswordChangeCopyWith<$Res> {
  factory $PasswordChangeAcceptedCopyWith(PasswordChangeAccepted value, $Res Function(PasswordChangeAccepted) _then) = _$PasswordChangeAcceptedCopyWithImpl;
@useResult
$Res call({
 TokenPair tokens
});


$TokenPairCopyWith<$Res> get tokens;

}
/// @nodoc
class _$PasswordChangeAcceptedCopyWithImpl<$Res>
    implements $PasswordChangeAcceptedCopyWith<$Res> {
  _$PasswordChangeAcceptedCopyWithImpl(this._self, this._then);

  final PasswordChangeAccepted _self;
  final $Res Function(PasswordChangeAccepted) _then;

/// Create a copy of PasswordChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? tokens = null,}) {
  return _then(PasswordChangeAccepted(
null == tokens ? _self.tokens : tokens // ignore: cast_nullable_to_non_nullable
as TokenPair,
  ));
}

/// Create a copy of PasswordChange
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TokenPairCopyWith<$Res> get tokens {
  
  return $TokenPairCopyWith<$Res>(_self.tokens, (value) {
    return _then(_self.copyWith(tokens: value));
  });
}
}

/// @nodoc


class PasswordChangeWrongPassword implements PasswordChange {
  const PasswordChangeWrongPassword();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PasswordChangeWrongPassword);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PasswordChange.wrongPassword()';
}


}




// dart format on
