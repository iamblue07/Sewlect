// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'look_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LookSummary {

 List<String> get palette; List<String> get fabrics; List<String> get occasions; List<String> get seasons; List<String> get styleTags; String? get dressCode;
/// Create a copy of LookSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookSummaryCopyWith<LookSummary> get copyWith => _$LookSummaryCopyWithImpl<LookSummary>(this as LookSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LookSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LookSummary&&const DeepCollectionEquality().equals(other.palette, _this.palette)&&const DeepCollectionEquality().equals(other.fabrics, _this.fabrics)&&const DeepCollectionEquality().equals(other.occasions, _this.occasions)&&const DeepCollectionEquality().equals(other.seasons, _this.seasons)&&const DeepCollectionEquality().equals(other.styleTags, _this.styleTags)&&(identical(other.dressCode, _this.dressCode) || other.dressCode == _this.dressCode));
}


@override
int get hashCode {
  final _this = this as LookSummary;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.palette),const DeepCollectionEquality().hash(_this.fabrics),const DeepCollectionEquality().hash(_this.occasions),const DeepCollectionEquality().hash(_this.seasons),const DeepCollectionEquality().hash(_this.styleTags),_this.dressCode);
}

@override
String toString() {
  final _this = this as LookSummary;
  return 'LookSummary(palette: ${_this.palette}, fabrics: ${_this.fabrics}, occasions: ${_this.occasions}, seasons: ${_this.seasons}, styleTags: ${_this.styleTags}, dressCode: ${_this.dressCode})';
}


}

/// @nodoc
abstract mixin class $LookSummaryCopyWith<$Res>  {
  factory $LookSummaryCopyWith(LookSummary value, $Res Function(LookSummary) _then) = _$LookSummaryCopyWithImpl;
@useResult
$Res call({
 List<String> palette, List<String> fabrics, List<String> occasions, List<String> seasons, List<String> styleTags, String? dressCode
});




}
/// @nodoc
class _$LookSummaryCopyWithImpl<$Res>
    implements $LookSummaryCopyWith<$Res> {
  _$LookSummaryCopyWithImpl(this._self, this._then);

  final LookSummary _self;
  final $Res Function(LookSummary) _then;

/// Create a copy of LookSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? palette = null,Object? fabrics = null,Object? occasions = null,Object? seasons = null,Object? styleTags = null,Object? dressCode = freezed,}) {
  return _then(LookSummary(
palette: null == palette ? _self.palette : palette // ignore: cast_nullable_to_non_nullable
as List<String>,fabrics: null == fabrics ? _self.fabrics : fabrics // ignore: cast_nullable_to_non_nullable
as List<String>,occasions: null == occasions ? _self.occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self.seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,styleTags: null == styleTags ? _self.styleTags : styleTags // ignore: cast_nullable_to_non_nullable
as List<String>,dressCode: freezed == dressCode ? _self.dressCode : dressCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LookSummary].
extension LookSummaryPatterns on LookSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LookSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LookSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LookSummary value)  $default,){
final _that = this;
switch (_that) {
case _LookSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LookSummary value)?  $default,){
final _that = this;
switch (_that) {
case _LookSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> palette,  List<String> fabrics,  List<String> occasions,  List<String> seasons,  List<String> styleTags,  String? dressCode)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LookSummary() when $default != null:
return $default(_that.palette,_that.fabrics,_that.occasions,_that.seasons,_that.styleTags,_that.dressCode);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> palette,  List<String> fabrics,  List<String> occasions,  List<String> seasons,  List<String> styleTags,  String? dressCode)  $default,) {final _that = this;
switch (_that) {
case _LookSummary():
return $default(_that.palette,_that.fabrics,_that.occasions,_that.seasons,_that.styleTags,_that.dressCode);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> palette,  List<String> fabrics,  List<String> occasions,  List<String> seasons,  List<String> styleTags,  String? dressCode)?  $default,) {final _that = this;
switch (_that) {
case _LookSummary() when $default != null:
return $default(_that.palette,_that.fabrics,_that.occasions,_that.seasons,_that.styleTags,_that.dressCode);case _:
  return null;

}
}

}

/// @nodoc


class _LookSummary extends LookSummary {
  const _LookSummary({required  List<String> palette, required  List<String> fabrics, required  List<String> occasions, required  List<String> seasons, required  List<String> styleTags, this.dressCode}): _palette = palette,_fabrics = fabrics,_occasions = occasions,_seasons = seasons,_styleTags = styleTags,super._();
  

 final  List<String> _palette;
@override List<String> get palette {
  if (_palette is EqualUnmodifiableListView) return _palette;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_palette);
}

 final  List<String> _fabrics;
@override List<String> get fabrics {
  if (_fabrics is EqualUnmodifiableListView) return _fabrics;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_fabrics);
}

 final  List<String> _occasions;
@override List<String> get occasions {
  if (_occasions is EqualUnmodifiableListView) return _occasions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_occasions);
}

 final  List<String> _seasons;
@override List<String> get seasons {
  if (_seasons is EqualUnmodifiableListView) return _seasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_seasons);
}

 final  List<String> _styleTags;
@override List<String> get styleTags {
  if (_styleTags is EqualUnmodifiableListView) return _styleTags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_styleTags);
}

@override final  String? dressCode;

/// Create a copy of LookSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookSummaryCopyWith<_LookSummary> get copyWith => __$LookSummaryCopyWithImpl<_LookSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LookSummary&&const DeepCollectionEquality().equals(other.palette, _palette)&&const DeepCollectionEquality().equals(other.fabrics, _fabrics)&&const DeepCollectionEquality().equals(other.occasions, _occasions)&&const DeepCollectionEquality().equals(other.seasons, _seasons)&&const DeepCollectionEquality().equals(other.styleTags, _styleTags)&&(identical(other.dressCode, dressCode) || other.dressCode == dressCode));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_palette),const DeepCollectionEquality().hash(_fabrics),const DeepCollectionEquality().hash(_occasions),const DeepCollectionEquality().hash(_seasons),const DeepCollectionEquality().hash(_styleTags),dressCode);
}

@override
String toString() {
    return 'LookSummary(palette: $palette, fabrics: $fabrics, occasions: $occasions, seasons: $seasons, styleTags: $styleTags, dressCode: $dressCode)';
}


}

/// @nodoc
abstract mixin class _$LookSummaryCopyWith<$Res> implements $LookSummaryCopyWith<$Res> {
  factory _$LookSummaryCopyWith(_LookSummary value, $Res Function(_LookSummary) _then) = __$LookSummaryCopyWithImpl;
@override @useResult
$Res call({
 List<String> palette, List<String> fabrics, List<String> occasions, List<String> seasons, List<String> styleTags, String? dressCode
});




}
/// @nodoc
class __$LookSummaryCopyWithImpl<$Res>
    implements _$LookSummaryCopyWith<$Res> {
  __$LookSummaryCopyWithImpl(this._self, this._then);

  final _LookSummary _self;
  final $Res Function(_LookSummary) _then;

/// Create a copy of LookSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? palette = null,Object? fabrics = null,Object? occasions = null,Object? seasons = null,Object? styleTags = null,Object? dressCode = freezed,}) {
  return _then(_LookSummary(
palette: null == palette ? _self._palette : palette // ignore: cast_nullable_to_non_nullable
as List<String>,fabrics: null == fabrics ? _self._fabrics : fabrics // ignore: cast_nullable_to_non_nullable
as List<String>,occasions: null == occasions ? _self._occasions : occasions // ignore: cast_nullable_to_non_nullable
as List<String>,seasons: null == seasons ? _self._seasons : seasons // ignore: cast_nullable_to_non_nullable
as List<String>,styleTags: null == styleTags ? _self._styleTags : styleTags // ignore: cast_nullable_to_non_nullable
as List<String>,dressCode: freezed == dressCode ? _self.dressCode : dressCode // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
