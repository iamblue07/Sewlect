// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wear_fact.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WearFact {

 WearAttribute get attribute; List<String> get options; String? get value; WearSource? get source;/// The judge's confidence, 0 to 1. Only a judged value has one.
 double? get confidence;
/// Create a copy of WearFact
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WearFactCopyWith<WearFact> get copyWith => _$WearFactCopyWithImpl<WearFact>(this as WearFact, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WearFact;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WearFact&&(identical(other.attribute, _this.attribute) || other.attribute == _this.attribute)&&const DeepCollectionEquality().equals(other.options, _this.options)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence));
}


@override
int get hashCode {
  final _this = this as WearFact;
  return Object.hash(runtimeType,_this.attribute,const DeepCollectionEquality().hash(_this.options),_this.value,_this.source,_this.confidence);
}

@override
String toString() {
  final _this = this as WearFact;
  return 'WearFact(attribute: ${_this.attribute}, options: ${_this.options}, value: ${_this.value}, source: ${_this.source}, confidence: ${_this.confidence})';
}


}

/// @nodoc
abstract mixin class $WearFactCopyWith<$Res>  {
  factory $WearFactCopyWith(WearFact value, $Res Function(WearFact) _then) = _$WearFactCopyWithImpl;
@useResult
$Res call({
 WearAttribute attribute, List<String> options, String? value, WearSource? source, double? confidence
});




}
/// @nodoc
class _$WearFactCopyWithImpl<$Res>
    implements $WearFactCopyWith<$Res> {
  _$WearFactCopyWithImpl(this._self, this._then);

  final WearFact _self;
  final $Res Function(WearFact) _then;

/// Create a copy of WearFact
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attribute = null,Object? options = null,Object? value = freezed,Object? source = freezed,Object? confidence = freezed,}) {
  return _then(WearFact(
attribute: null == attribute ? _self.attribute : attribute // ignore: cast_nullable_to_non_nullable
as WearAttribute,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as WearSource?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [WearFact].
extension WearFactPatterns on WearFact {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WearFact value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WearFact() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WearFact value)  $default,){
final _that = this;
switch (_that) {
case _WearFact():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WearFact value)?  $default,){
final _that = this;
switch (_that) {
case _WearFact() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WearAttribute attribute,  List<String> options,  String? value,  WearSource? source,  double? confidence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WearFact() when $default != null:
return $default(_that.attribute,_that.options,_that.value,_that.source,_that.confidence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WearAttribute attribute,  List<String> options,  String? value,  WearSource? source,  double? confidence)  $default,) {final _that = this;
switch (_that) {
case _WearFact():
return $default(_that.attribute,_that.options,_that.value,_that.source,_that.confidence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WearAttribute attribute,  List<String> options,  String? value,  WearSource? source,  double? confidence)?  $default,) {final _that = this;
switch (_that) {
case _WearFact() when $default != null:
return $default(_that.attribute,_that.options,_that.value,_that.source,_that.confidence);case _:
  return null;

}
}

}

/// @nodoc


class _WearFact implements WearFact {
  const _WearFact({required this.attribute, required  List<String> options, this.value, this.source, this.confidence}): _options = options;
  

@override final  WearAttribute attribute;
 final  List<String> _options;
@override List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

@override final  String? value;
@override final  WearSource? source;
/// The judge's confidence, 0 to 1. Only a judged value has one.
@override final  double? confidence;

/// Create a copy of WearFact
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WearFactCopyWith<_WearFact> get copyWith => __$WearFactCopyWithImpl<_WearFact>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WearFact&&(identical(other.attribute, attribute) || other.attribute == attribute)&&const DeepCollectionEquality().equals(other.options, _options)&&(identical(other.value, value) || other.value == value)&&(identical(other.source, source) || other.source == source)&&(identical(other.confidence, confidence) || other.confidence == confidence));
}


@override
int get hashCode {
    return Object.hash(runtimeType,attribute,const DeepCollectionEquality().hash(_options),value,source,confidence);
}

@override
String toString() {
    return 'WearFact(attribute: $attribute, options: $options, value: $value, source: $source, confidence: $confidence)';
}


}

/// @nodoc
abstract mixin class _$WearFactCopyWith<$Res> implements $WearFactCopyWith<$Res> {
  factory _$WearFactCopyWith(_WearFact value, $Res Function(_WearFact) _then) = __$WearFactCopyWithImpl;
@override @useResult
$Res call({
 WearAttribute attribute, List<String> options, String? value, WearSource? source, double? confidence
});




}
/// @nodoc
class __$WearFactCopyWithImpl<$Res>
    implements _$WearFactCopyWith<$Res> {
  __$WearFactCopyWithImpl(this._self, this._then);

  final _WearFact _self;
  final $Res Function(_WearFact) _then;

/// Create a copy of WearFact
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attribute = null,Object? options = null,Object? value = freezed,Object? source = freezed,Object? confidence = freezed,}) {
  return _then(_WearFact(
attribute: null == attribute ? _self.attribute : attribute // ignore: cast_nullable_to_non_nullable
as WearAttribute,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,value: freezed == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as WearSource?,confidence: freezed == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
