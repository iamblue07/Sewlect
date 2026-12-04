// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stylist_results.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StylistResults {

 ConversationStatus get status; List<StylistSearch> get searches;
/// Create a copy of StylistResults
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistResultsCopyWith<StylistResults> get copyWith => _$StylistResultsCopyWithImpl<StylistResults>(this as StylistResults, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StylistResults;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistResults&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.searches, _this.searches));
}


@override
int get hashCode {
  final _this = this as StylistResults;
  return Object.hash(runtimeType,_this.status,const DeepCollectionEquality().hash(_this.searches));
}

@override
String toString() {
  final _this = this as StylistResults;
  return 'StylistResults(status: ${_this.status}, searches: ${_this.searches})';
}


}

/// @nodoc
abstract mixin class $StylistResultsCopyWith<$Res>  {
  factory $StylistResultsCopyWith(StylistResults value, $Res Function(StylistResults) _then) = _$StylistResultsCopyWithImpl;
@useResult
$Res call({
 ConversationStatus status, List<StylistSearch> searches
});




}
/// @nodoc
class _$StylistResultsCopyWithImpl<$Res>
    implements $StylistResultsCopyWith<$Res> {
  _$StylistResultsCopyWithImpl(this._self, this._then);

  final StylistResults _self;
  final $Res Function(StylistResults) _then;

/// Create a copy of StylistResults
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? searches = null,}) {
  return _then(StylistResults(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ConversationStatus,searches: null == searches ? _self.searches : searches // ignore: cast_nullable_to_non_nullable
as List<StylistSearch>,
  ));
}

}


/// Adds pattern-matching-related methods to [StylistResults].
extension StylistResultsPatterns on StylistResults {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistResults value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistResults() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistResults value)  $default,){
final _that = this;
switch (_that) {
case _StylistResults():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistResults value)?  $default,){
final _that = this;
switch (_that) {
case _StylistResults() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ConversationStatus status,  List<StylistSearch> searches)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistResults() when $default != null:
return $default(_that.status,_that.searches);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ConversationStatus status,  List<StylistSearch> searches)  $default,) {final _that = this;
switch (_that) {
case _StylistResults():
return $default(_that.status,_that.searches);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ConversationStatus status,  List<StylistSearch> searches)?  $default,) {final _that = this;
switch (_that) {
case _StylistResults() when $default != null:
return $default(_that.status,_that.searches);case _:
  return null;

}
}

}

/// @nodoc


class _StylistResults extends StylistResults {
  const _StylistResults({required this.status, required  List<StylistSearch> searches}): _searches = searches,super._();
  

@override final  ConversationStatus status;
 final  List<StylistSearch> _searches;
@override List<StylistSearch> get searches {
  if (_searches is EqualUnmodifiableListView) return _searches;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_searches);
}


/// Create a copy of StylistResults
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistResultsCopyWith<_StylistResults> get copyWith => __$StylistResultsCopyWithImpl<_StylistResults>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistResults&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.searches, _searches));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status,const DeepCollectionEquality().hash(_searches));
}

@override
String toString() {
    return 'StylistResults(status: $status, searches: $searches)';
}


}

/// @nodoc
abstract mixin class _$StylistResultsCopyWith<$Res> implements $StylistResultsCopyWith<$Res> {
  factory _$StylistResultsCopyWith(_StylistResults value, $Res Function(_StylistResults) _then) = __$StylistResultsCopyWithImpl;
@override @useResult
$Res call({
 ConversationStatus status, List<StylistSearch> searches
});




}
/// @nodoc
class __$StylistResultsCopyWithImpl<$Res>
    implements _$StylistResultsCopyWith<$Res> {
  __$StylistResultsCopyWithImpl(this._self, this._then);

  final _StylistResults _self;
  final $Res Function(_StylistResults) _then;

/// Create a copy of StylistResults
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? searches = null,}) {
  return _then(_StylistResults(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ConversationStatus,searches: null == searches ? _self._searches : searches // ignore: cast_nullable_to_non_nullable
as List<StylistSearch>,
  ));
}


}

// dart format on
