// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'score_breakdown.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ScoreBreakdown {

 double get colorScore; double get layeringScore; double get structuredScore; double get embeddingScore; double? get finalScore;
/// Create a copy of ScoreBreakdown
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ScoreBreakdownCopyWith<ScoreBreakdown> get copyWith => _$ScoreBreakdownCopyWithImpl<ScoreBreakdown>(this as ScoreBreakdown, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ScoreBreakdown;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ScoreBreakdown&&(identical(other.colorScore, _this.colorScore) || other.colorScore == _this.colorScore)&&(identical(other.layeringScore, _this.layeringScore) || other.layeringScore == _this.layeringScore)&&(identical(other.structuredScore, _this.structuredScore) || other.structuredScore == _this.structuredScore)&&(identical(other.embeddingScore, _this.embeddingScore) || other.embeddingScore == _this.embeddingScore)&&(identical(other.finalScore, _this.finalScore) || other.finalScore == _this.finalScore));
}


@override
int get hashCode {
  final _this = this as ScoreBreakdown;
  return Object.hash(runtimeType,_this.colorScore,_this.layeringScore,_this.structuredScore,_this.embeddingScore,_this.finalScore);
}

@override
String toString() {
  final _this = this as ScoreBreakdown;
  return 'ScoreBreakdown(colorScore: ${_this.colorScore}, layeringScore: ${_this.layeringScore}, structuredScore: ${_this.structuredScore}, embeddingScore: ${_this.embeddingScore}, finalScore: ${_this.finalScore})';
}


}

/// @nodoc
abstract mixin class $ScoreBreakdownCopyWith<$Res>  {
  factory $ScoreBreakdownCopyWith(ScoreBreakdown value, $Res Function(ScoreBreakdown) _then) = _$ScoreBreakdownCopyWithImpl;
@useResult
$Res call({
 double colorScore, double layeringScore, double structuredScore, double embeddingScore, double? finalScore
});




}
/// @nodoc
class _$ScoreBreakdownCopyWithImpl<$Res>
    implements $ScoreBreakdownCopyWith<$Res> {
  _$ScoreBreakdownCopyWithImpl(this._self, this._then);

  final ScoreBreakdown _self;
  final $Res Function(ScoreBreakdown) _then;

/// Create a copy of ScoreBreakdown
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? colorScore = null,Object? layeringScore = null,Object? structuredScore = null,Object? embeddingScore = null,Object? finalScore = freezed,}) {
  return _then(ScoreBreakdown(
colorScore: null == colorScore ? _self.colorScore : colorScore // ignore: cast_nullable_to_non_nullable
as double,layeringScore: null == layeringScore ? _self.layeringScore : layeringScore // ignore: cast_nullable_to_non_nullable
as double,structuredScore: null == structuredScore ? _self.structuredScore : structuredScore // ignore: cast_nullable_to_non_nullable
as double,embeddingScore: null == embeddingScore ? _self.embeddingScore : embeddingScore // ignore: cast_nullable_to_non_nullable
as double,finalScore: freezed == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [ScoreBreakdown].
extension ScoreBreakdownPatterns on ScoreBreakdown {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ScoreBreakdown value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ScoreBreakdown() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ScoreBreakdown value)  $default,){
final _that = this;
switch (_that) {
case _ScoreBreakdown():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ScoreBreakdown value)?  $default,){
final _that = this;
switch (_that) {
case _ScoreBreakdown() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double colorScore,  double layeringScore,  double structuredScore,  double embeddingScore,  double? finalScore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ScoreBreakdown() when $default != null:
return $default(_that.colorScore,_that.layeringScore,_that.structuredScore,_that.embeddingScore,_that.finalScore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double colorScore,  double layeringScore,  double structuredScore,  double embeddingScore,  double? finalScore)  $default,) {final _that = this;
switch (_that) {
case _ScoreBreakdown():
return $default(_that.colorScore,_that.layeringScore,_that.structuredScore,_that.embeddingScore,_that.finalScore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double colorScore,  double layeringScore,  double structuredScore,  double embeddingScore,  double? finalScore)?  $default,) {final _that = this;
switch (_that) {
case _ScoreBreakdown() when $default != null:
return $default(_that.colorScore,_that.layeringScore,_that.structuredScore,_that.embeddingScore,_that.finalScore);case _:
  return null;

}
}

}

/// @nodoc


class _ScoreBreakdown implements ScoreBreakdown {
  const _ScoreBreakdown({required this.colorScore, required this.layeringScore, required this.structuredScore, required this.embeddingScore, this.finalScore});
  

@override final  double colorScore;
@override final  double layeringScore;
@override final  double structuredScore;
@override final  double embeddingScore;
@override final  double? finalScore;

/// Create a copy of ScoreBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ScoreBreakdownCopyWith<_ScoreBreakdown> get copyWith => __$ScoreBreakdownCopyWithImpl<_ScoreBreakdown>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ScoreBreakdown&&(identical(other.colorScore, colorScore) || other.colorScore == colorScore)&&(identical(other.layeringScore, layeringScore) || other.layeringScore == layeringScore)&&(identical(other.structuredScore, structuredScore) || other.structuredScore == structuredScore)&&(identical(other.embeddingScore, embeddingScore) || other.embeddingScore == embeddingScore)&&(identical(other.finalScore, finalScore) || other.finalScore == finalScore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,colorScore,layeringScore,structuredScore,embeddingScore,finalScore);
}

@override
String toString() {
    return 'ScoreBreakdown(colorScore: $colorScore, layeringScore: $layeringScore, structuredScore: $structuredScore, embeddingScore: $embeddingScore, finalScore: $finalScore)';
}


}

/// @nodoc
abstract mixin class _$ScoreBreakdownCopyWith<$Res> implements $ScoreBreakdownCopyWith<$Res> {
  factory _$ScoreBreakdownCopyWith(_ScoreBreakdown value, $Res Function(_ScoreBreakdown) _then) = __$ScoreBreakdownCopyWithImpl;
@override @useResult
$Res call({
 double colorScore, double layeringScore, double structuredScore, double embeddingScore, double? finalScore
});




}
/// @nodoc
class __$ScoreBreakdownCopyWithImpl<$Res>
    implements _$ScoreBreakdownCopyWith<$Res> {
  __$ScoreBreakdownCopyWithImpl(this._self, this._then);

  final _ScoreBreakdown _self;
  final $Res Function(_ScoreBreakdown) _then;

/// Create a copy of ScoreBreakdown
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? colorScore = null,Object? layeringScore = null,Object? structuredScore = null,Object? embeddingScore = null,Object? finalScore = freezed,}) {
  return _then(_ScoreBreakdown(
colorScore: null == colorScore ? _self.colorScore : colorScore // ignore: cast_nullable_to_non_nullable
as double,layeringScore: null == layeringScore ? _self.layeringScore : layeringScore // ignore: cast_nullable_to_non_nullable
as double,structuredScore: null == structuredScore ? _self.structuredScore : structuredScore // ignore: cast_nullable_to_non_nullable
as double,embeddingScore: null == embeddingScore ? _self.embeddingScore : embeddingScore // ignore: cast_nullable_to_non_nullable
as double,finalScore: freezed == finalScore ? _self.finalScore : finalScore // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
