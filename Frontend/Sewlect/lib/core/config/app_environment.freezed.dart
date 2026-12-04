// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_environment.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AppEnvironment {

 String get name; Uri get apiOrigin; Uri get shareBaseUrl;
/// Create a copy of AppEnvironment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppEnvironmentCopyWith<AppEnvironment> get copyWith => _$AppEnvironmentCopyWithImpl<AppEnvironment>(this as AppEnvironment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AppEnvironment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppEnvironment&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.apiOrigin, _this.apiOrigin) || other.apiOrigin == _this.apiOrigin)&&(identical(other.shareBaseUrl, _this.shareBaseUrl) || other.shareBaseUrl == _this.shareBaseUrl));
}


@override
int get hashCode {
  final _this = this as AppEnvironment;
  return Object.hash(runtimeType,_this.name,_this.apiOrigin,_this.shareBaseUrl);
}

@override
String toString() {
  final _this = this as AppEnvironment;
  return 'AppEnvironment(name: ${_this.name}, apiOrigin: ${_this.apiOrigin}, shareBaseUrl: ${_this.shareBaseUrl})';
}


}

/// @nodoc
abstract mixin class $AppEnvironmentCopyWith<$Res>  {
  factory $AppEnvironmentCopyWith(AppEnvironment value, $Res Function(AppEnvironment) _then) = _$AppEnvironmentCopyWithImpl;
@useResult
$Res call({
 String name, Uri apiOrigin, Uri shareBaseUrl
});




}
/// @nodoc
class _$AppEnvironmentCopyWithImpl<$Res>
    implements $AppEnvironmentCopyWith<$Res> {
  _$AppEnvironmentCopyWithImpl(this._self, this._then);

  final AppEnvironment _self;
  final $Res Function(AppEnvironment) _then;

/// Create a copy of AppEnvironment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? apiOrigin = null,Object? shareBaseUrl = null,}) {
  return _then(AppEnvironment(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,apiOrigin: null == apiOrigin ? _self.apiOrigin : apiOrigin // ignore: cast_nullable_to_non_nullable
as Uri,shareBaseUrl: null == shareBaseUrl ? _self.shareBaseUrl : shareBaseUrl // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}

}


/// Adds pattern-matching-related methods to [AppEnvironment].
extension AppEnvironmentPatterns on AppEnvironment {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppEnvironment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppEnvironment() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppEnvironment value)  $default,){
final _that = this;
switch (_that) {
case _AppEnvironment():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppEnvironment value)?  $default,){
final _that = this;
switch (_that) {
case _AppEnvironment() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  Uri apiOrigin,  Uri shareBaseUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppEnvironment() when $default != null:
return $default(_that.name,_that.apiOrigin,_that.shareBaseUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  Uri apiOrigin,  Uri shareBaseUrl)  $default,) {final _that = this;
switch (_that) {
case _AppEnvironment():
return $default(_that.name,_that.apiOrigin,_that.shareBaseUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  Uri apiOrigin,  Uri shareBaseUrl)?  $default,) {final _that = this;
switch (_that) {
case _AppEnvironment() when $default != null:
return $default(_that.name,_that.apiOrigin,_that.shareBaseUrl);case _:
  return null;

}
}

}

/// @nodoc


class _AppEnvironment extends AppEnvironment {
  const _AppEnvironment({required this.name, required this.apiOrigin, required this.shareBaseUrl}): super._();
  

@override final  String name;
@override final  Uri apiOrigin;
@override final  Uri shareBaseUrl;

/// Create a copy of AppEnvironment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppEnvironmentCopyWith<_AppEnvironment> get copyWith => __$AppEnvironmentCopyWithImpl<_AppEnvironment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppEnvironment&&(identical(other.name, name) || other.name == name)&&(identical(other.apiOrigin, apiOrigin) || other.apiOrigin == apiOrigin)&&(identical(other.shareBaseUrl, shareBaseUrl) || other.shareBaseUrl == shareBaseUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,apiOrigin,shareBaseUrl);
}

@override
String toString() {
    return 'AppEnvironment(name: $name, apiOrigin: $apiOrigin, shareBaseUrl: $shareBaseUrl)';
}


}

/// @nodoc
abstract mixin class _$AppEnvironmentCopyWith<$Res> implements $AppEnvironmentCopyWith<$Res> {
  factory _$AppEnvironmentCopyWith(_AppEnvironment value, $Res Function(_AppEnvironment) _then) = __$AppEnvironmentCopyWithImpl;
@override @useResult
$Res call({
 String name, Uri apiOrigin, Uri shareBaseUrl
});




}
/// @nodoc
class __$AppEnvironmentCopyWithImpl<$Res>
    implements _$AppEnvironmentCopyWith<$Res> {
  __$AppEnvironmentCopyWithImpl(this._self, this._then);

  final _AppEnvironment _self;
  final $Res Function(_AppEnvironment) _then;

/// Create a copy of AppEnvironment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? apiOrigin = null,Object? shareBaseUrl = null,}) {
  return _then(_AppEnvironment(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,apiOrigin: null == apiOrigin ? _self.apiOrigin : apiOrigin // ignore: cast_nullable_to_non_nullable
as Uri,shareBaseUrl: null == shareBaseUrl ? _self.shareBaseUrl : shareBaseUrl // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}


}

// dart format on
