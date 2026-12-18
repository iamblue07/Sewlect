// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_parameters.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JobParameters {

 int? get limit; String? get model; Map<String, double>? get thresholds; double? get minConfidence; bool? get reaudit; double? get maxScore; bool? get dryRun; bool? get reprofile;
/// Create a copy of JobParameters
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobParametersCopyWith<JobParameters> get copyWith => _$JobParametersCopyWithImpl<JobParameters>(this as JobParameters, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JobParameters;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobParameters&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.model, _this.model) || other.model == _this.model)&&const DeepCollectionEquality().equals(other.thresholds, _this.thresholds)&&(identical(other.minConfidence, _this.minConfidence) || other.minConfidence == _this.minConfidence)&&(identical(other.reaudit, _this.reaudit) || other.reaudit == _this.reaudit)&&(identical(other.maxScore, _this.maxScore) || other.maxScore == _this.maxScore)&&(identical(other.dryRun, _this.dryRun) || other.dryRun == _this.dryRun)&&(identical(other.reprofile, _this.reprofile) || other.reprofile == _this.reprofile));
}


@override
int get hashCode {
  final _this = this as JobParameters;
  return Object.hash(runtimeType,_this.limit,_this.model,const DeepCollectionEquality().hash(_this.thresholds),_this.minConfidence,_this.reaudit,_this.maxScore,_this.dryRun,_this.reprofile);
}

@override
String toString() {
  final _this = this as JobParameters;
  return 'JobParameters(limit: ${_this.limit}, model: ${_this.model}, thresholds: ${_this.thresholds}, minConfidence: ${_this.minConfidence}, reaudit: ${_this.reaudit}, maxScore: ${_this.maxScore}, dryRun: ${_this.dryRun}, reprofile: ${_this.reprofile})';
}


}

/// @nodoc
abstract mixin class $JobParametersCopyWith<$Res>  {
  factory $JobParametersCopyWith(JobParameters value, $Res Function(JobParameters) _then) = _$JobParametersCopyWithImpl;
@useResult
$Res call({
 int? limit, String? model, Map<String, double>? thresholds, double? minConfidence, bool? reaudit, double? maxScore, bool? dryRun, bool? reprofile
});




}
/// @nodoc
class _$JobParametersCopyWithImpl<$Res>
    implements $JobParametersCopyWith<$Res> {
  _$JobParametersCopyWithImpl(this._self, this._then);

  final JobParameters _self;
  final $Res Function(JobParameters) _then;

/// Create a copy of JobParameters
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = freezed,Object? model = freezed,Object? thresholds = freezed,Object? minConfidence = freezed,Object? reaudit = freezed,Object? maxScore = freezed,Object? dryRun = freezed,Object? reprofile = freezed,}) {
  return _then(JobParameters(
limit: freezed == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,thresholds: freezed == thresholds ? _self.thresholds : thresholds // ignore: cast_nullable_to_non_nullable
as Map<String, double>?,minConfidence: freezed == minConfidence ? _self.minConfidence : minConfidence // ignore: cast_nullable_to_non_nullable
as double?,reaudit: freezed == reaudit ? _self.reaudit : reaudit // ignore: cast_nullable_to_non_nullable
as bool?,maxScore: freezed == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as double?,dryRun: freezed == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool?,reprofile: freezed == reprofile ? _self.reprofile : reprofile // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}

}


/// Adds pattern-matching-related methods to [JobParameters].
extension JobParametersPatterns on JobParameters {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobParameters value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobParameters() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobParameters value)  $default,){
final _that = this;
switch (_that) {
case _JobParameters():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobParameters value)?  $default,){
final _that = this;
switch (_that) {
case _JobParameters() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? limit,  String? model,  Map<String, double>? thresholds,  double? minConfidence,  bool? reaudit,  double? maxScore,  bool? dryRun,  bool? reprofile)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobParameters() when $default != null:
return $default(_that.limit,_that.model,_that.thresholds,_that.minConfidence,_that.reaudit,_that.maxScore,_that.dryRun,_that.reprofile);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? limit,  String? model,  Map<String, double>? thresholds,  double? minConfidence,  bool? reaudit,  double? maxScore,  bool? dryRun,  bool? reprofile)  $default,) {final _that = this;
switch (_that) {
case _JobParameters():
return $default(_that.limit,_that.model,_that.thresholds,_that.minConfidence,_that.reaudit,_that.maxScore,_that.dryRun,_that.reprofile);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? limit,  String? model,  Map<String, double>? thresholds,  double? minConfidence,  bool? reaudit,  double? maxScore,  bool? dryRun,  bool? reprofile)?  $default,) {final _that = this;
switch (_that) {
case _JobParameters() when $default != null:
return $default(_that.limit,_that.model,_that.thresholds,_that.minConfidence,_that.reaudit,_that.maxScore,_that.dryRun,_that.reprofile);case _:
  return null;

}
}

}

/// @nodoc


class _JobParameters extends JobParameters {
  const _JobParameters({this.limit, this.model,  Map<String, double>? thresholds, this.minConfidence, this.reaudit, this.maxScore, this.dryRun, this.reprofile}): _thresholds = thresholds,super._();
  

@override final  int? limit;
@override final  String? model;
 final  Map<String, double>? _thresholds;
@override Map<String, double>? get thresholds {
  final value = _thresholds;
  if (value == null) return null;
  if (_thresholds is EqualUnmodifiableMapView) return _thresholds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(value);
}

@override final  double? minConfidence;
@override final  bool? reaudit;
@override final  double? maxScore;
@override final  bool? dryRun;
@override final  bool? reprofile;

/// Create a copy of JobParameters
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobParametersCopyWith<_JobParameters> get copyWith => __$JobParametersCopyWithImpl<_JobParameters>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobParameters&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.model, model) || other.model == model)&&const DeepCollectionEquality().equals(other.thresholds, _thresholds)&&(identical(other.minConfidence, minConfidence) || other.minConfidence == minConfidence)&&(identical(other.reaudit, reaudit) || other.reaudit == reaudit)&&(identical(other.maxScore, maxScore) || other.maxScore == maxScore)&&(identical(other.dryRun, dryRun) || other.dryRun == dryRun)&&(identical(other.reprofile, reprofile) || other.reprofile == reprofile));
}


@override
int get hashCode {
    return Object.hash(runtimeType,limit,model,const DeepCollectionEquality().hash(_thresholds),minConfidence,reaudit,maxScore,dryRun,reprofile);
}

@override
String toString() {
    return 'JobParameters(limit: $limit, model: $model, thresholds: $thresholds, minConfidence: $minConfidence, reaudit: $reaudit, maxScore: $maxScore, dryRun: $dryRun, reprofile: $reprofile)';
}


}

/// @nodoc
abstract mixin class _$JobParametersCopyWith<$Res> implements $JobParametersCopyWith<$Res> {
  factory _$JobParametersCopyWith(_JobParameters value, $Res Function(_JobParameters) _then) = __$JobParametersCopyWithImpl;
@override @useResult
$Res call({
 int? limit, String? model, Map<String, double>? thresholds, double? minConfidence, bool? reaudit, double? maxScore, bool? dryRun, bool? reprofile
});




}
/// @nodoc
class __$JobParametersCopyWithImpl<$Res>
    implements _$JobParametersCopyWith<$Res> {
  __$JobParametersCopyWithImpl(this._self, this._then);

  final _JobParameters _self;
  final $Res Function(_JobParameters) _then;

/// Create a copy of JobParameters
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = freezed,Object? model = freezed,Object? thresholds = freezed,Object? minConfidence = freezed,Object? reaudit = freezed,Object? maxScore = freezed,Object? dryRun = freezed,Object? reprofile = freezed,}) {
  return _then(_JobParameters(
limit: freezed == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int?,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,thresholds: freezed == thresholds ? _self._thresholds : thresholds // ignore: cast_nullable_to_non_nullable
as Map<String, double>?,minConfidence: freezed == minConfidence ? _self.minConfidence : minConfidence // ignore: cast_nullable_to_non_nullable
as double?,reaudit: freezed == reaudit ? _self.reaudit : reaudit // ignore: cast_nullable_to_non_nullable
as bool?,maxScore: freezed == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as double?,dryRun: freezed == dryRun ? _self.dryRun : dryRun // ignore: cast_nullable_to_non_nullable
as bool?,reprofile: freezed == reprofile ? _self.reprofile : reprofile // ignore: cast_nullable_to_non_nullable
as bool?,
  ));
}


}

// dart format on
