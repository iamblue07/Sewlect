// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_overview.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$CatalogHealth {

 int get products; int get enriched; int get embedded; int get missingEmbedding; int get retired; int get audited; int get auditable; Map<AuditVerdict, int> get openAudits; int get wearProfiled; int get wearProfilable;
/// Create a copy of CatalogHealth
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogHealthCopyWith<CatalogHealth> get copyWith => _$CatalogHealthCopyWithImpl<CatalogHealth>(this as CatalogHealth, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogHealth;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogHealth&&(identical(other.products, _this.products) || other.products == _this.products)&&(identical(other.enriched, _this.enriched) || other.enriched == _this.enriched)&&(identical(other.embedded, _this.embedded) || other.embedded == _this.embedded)&&(identical(other.missingEmbedding, _this.missingEmbedding) || other.missingEmbedding == _this.missingEmbedding)&&(identical(other.retired, _this.retired) || other.retired == _this.retired)&&(identical(other.audited, _this.audited) || other.audited == _this.audited)&&(identical(other.auditable, _this.auditable) || other.auditable == _this.auditable)&&const DeepCollectionEquality().equals(other.openAudits, _this.openAudits)&&(identical(other.wearProfiled, _this.wearProfiled) || other.wearProfiled == _this.wearProfiled)&&(identical(other.wearProfilable, _this.wearProfilable) || other.wearProfilable == _this.wearProfilable));
}


@override
int get hashCode {
  final _this = this as CatalogHealth;
  return Object.hash(runtimeType,_this.products,_this.enriched,_this.embedded,_this.missingEmbedding,_this.retired,_this.audited,_this.auditable,const DeepCollectionEquality().hash(_this.openAudits),_this.wearProfiled,_this.wearProfilable);
}

@override
String toString() {
  final _this = this as CatalogHealth;
  return 'CatalogHealth(products: ${_this.products}, enriched: ${_this.enriched}, embedded: ${_this.embedded}, missingEmbedding: ${_this.missingEmbedding}, retired: ${_this.retired}, audited: ${_this.audited}, auditable: ${_this.auditable}, openAudits: ${_this.openAudits}, wearProfiled: ${_this.wearProfiled}, wearProfilable: ${_this.wearProfilable})';
}


}

/// @nodoc
abstract mixin class $CatalogHealthCopyWith<$Res>  {
  factory $CatalogHealthCopyWith(CatalogHealth value, $Res Function(CatalogHealth) _then) = _$CatalogHealthCopyWithImpl;
@useResult
$Res call({
 int products, int enriched, int embedded, int missingEmbedding, int retired, int audited, int auditable, Map<AuditVerdict, int> openAudits, int wearProfiled, int wearProfilable
});




}
/// @nodoc
class _$CatalogHealthCopyWithImpl<$Res>
    implements $CatalogHealthCopyWith<$Res> {
  _$CatalogHealthCopyWithImpl(this._self, this._then);

  final CatalogHealth _self;
  final $Res Function(CatalogHealth) _then;

/// Create a copy of CatalogHealth
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? products = null,Object? enriched = null,Object? embedded = null,Object? missingEmbedding = null,Object? retired = null,Object? audited = null,Object? auditable = null,Object? openAudits = null,Object? wearProfiled = null,Object? wearProfilable = null,}) {
  return _then(CatalogHealth(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as int,enriched: null == enriched ? _self.enriched : enriched // ignore: cast_nullable_to_non_nullable
as int,embedded: null == embedded ? _self.embedded : embedded // ignore: cast_nullable_to_non_nullable
as int,missingEmbedding: null == missingEmbedding ? _self.missingEmbedding : missingEmbedding // ignore: cast_nullable_to_non_nullable
as int,retired: null == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as int,audited: null == audited ? _self.audited : audited // ignore: cast_nullable_to_non_nullable
as int,auditable: null == auditable ? _self.auditable : auditable // ignore: cast_nullable_to_non_nullable
as int,openAudits: null == openAudits ? _self.openAudits : openAudits // ignore: cast_nullable_to_non_nullable
as Map<AuditVerdict, int>,wearProfiled: null == wearProfiled ? _self.wearProfiled : wearProfiled // ignore: cast_nullable_to_non_nullable
as int,wearProfilable: null == wearProfilable ? _self.wearProfilable : wearProfilable // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CatalogHealth].
extension CatalogHealthPatterns on CatalogHealth {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogHealth value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogHealth() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogHealth value)  $default,){
final _that = this;
switch (_that) {
case _CatalogHealth():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogHealth value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogHealth() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int products,  int enriched,  int embedded,  int missingEmbedding,  int retired,  int audited,  int auditable,  Map<AuditVerdict, int> openAudits,  int wearProfiled,  int wearProfilable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogHealth() when $default != null:
return $default(_that.products,_that.enriched,_that.embedded,_that.missingEmbedding,_that.retired,_that.audited,_that.auditable,_that.openAudits,_that.wearProfiled,_that.wearProfilable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int products,  int enriched,  int embedded,  int missingEmbedding,  int retired,  int audited,  int auditable,  Map<AuditVerdict, int> openAudits,  int wearProfiled,  int wearProfilable)  $default,) {final _that = this;
switch (_that) {
case _CatalogHealth():
return $default(_that.products,_that.enriched,_that.embedded,_that.missingEmbedding,_that.retired,_that.audited,_that.auditable,_that.openAudits,_that.wearProfiled,_that.wearProfilable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int products,  int enriched,  int embedded,  int missingEmbedding,  int retired,  int audited,  int auditable,  Map<AuditVerdict, int> openAudits,  int wearProfiled,  int wearProfilable)?  $default,) {final _that = this;
switch (_that) {
case _CatalogHealth() when $default != null:
return $default(_that.products,_that.enriched,_that.embedded,_that.missingEmbedding,_that.retired,_that.audited,_that.auditable,_that.openAudits,_that.wearProfiled,_that.wearProfilable);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogHealth extends CatalogHealth {
  const _CatalogHealth({required this.products, required this.enriched, required this.embedded, required this.missingEmbedding, required this.retired, required this.audited, required this.auditable, required  Map<AuditVerdict, int> openAudits, required this.wearProfiled, required this.wearProfilable}): _openAudits = openAudits,super._();
  

@override final  int products;
@override final  int enriched;
@override final  int embedded;
@override final  int missingEmbedding;
@override final  int retired;
@override final  int audited;
@override final  int auditable;
 final  Map<AuditVerdict, int> _openAudits;
@override Map<AuditVerdict, int> get openAudits {
  if (_openAudits is EqualUnmodifiableMapView) return _openAudits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_openAudits);
}

@override final  int wearProfiled;
@override final  int wearProfilable;

/// Create a copy of CatalogHealth
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogHealthCopyWith<_CatalogHealth> get copyWith => __$CatalogHealthCopyWithImpl<_CatalogHealth>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogHealth&&(identical(other.products, products) || other.products == products)&&(identical(other.enriched, enriched) || other.enriched == enriched)&&(identical(other.embedded, embedded) || other.embedded == embedded)&&(identical(other.missingEmbedding, missingEmbedding) || other.missingEmbedding == missingEmbedding)&&(identical(other.retired, retired) || other.retired == retired)&&(identical(other.audited, audited) || other.audited == audited)&&(identical(other.auditable, auditable) || other.auditable == auditable)&&const DeepCollectionEquality().equals(other.openAudits, _openAudits)&&(identical(other.wearProfiled, wearProfiled) || other.wearProfiled == wearProfiled)&&(identical(other.wearProfilable, wearProfilable) || other.wearProfilable == wearProfilable));
}


@override
int get hashCode {
    return Object.hash(runtimeType,products,enriched,embedded,missingEmbedding,retired,audited,auditable,const DeepCollectionEquality().hash(_openAudits),wearProfiled,wearProfilable);
}

@override
String toString() {
    return 'CatalogHealth(products: $products, enriched: $enriched, embedded: $embedded, missingEmbedding: $missingEmbedding, retired: $retired, audited: $audited, auditable: $auditable, openAudits: $openAudits, wearProfiled: $wearProfiled, wearProfilable: $wearProfilable)';
}


}

/// @nodoc
abstract mixin class _$CatalogHealthCopyWith<$Res> implements $CatalogHealthCopyWith<$Res> {
  factory _$CatalogHealthCopyWith(_CatalogHealth value, $Res Function(_CatalogHealth) _then) = __$CatalogHealthCopyWithImpl;
@override @useResult
$Res call({
 int products, int enriched, int embedded, int missingEmbedding, int retired, int audited, int auditable, Map<AuditVerdict, int> openAudits, int wearProfiled, int wearProfilable
});




}
/// @nodoc
class __$CatalogHealthCopyWithImpl<$Res>
    implements _$CatalogHealthCopyWith<$Res> {
  __$CatalogHealthCopyWithImpl(this._self, this._then);

  final _CatalogHealth _self;
  final $Res Function(_CatalogHealth) _then;

/// Create a copy of CatalogHealth
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? products = null,Object? enriched = null,Object? embedded = null,Object? missingEmbedding = null,Object? retired = null,Object? audited = null,Object? auditable = null,Object? openAudits = null,Object? wearProfiled = null,Object? wearProfilable = null,}) {
  return _then(_CatalogHealth(
products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as int,enriched: null == enriched ? _self.enriched : enriched // ignore: cast_nullable_to_non_nullable
as int,embedded: null == embedded ? _self.embedded : embedded // ignore: cast_nullable_to_non_nullable
as int,missingEmbedding: null == missingEmbedding ? _self.missingEmbedding : missingEmbedding // ignore: cast_nullable_to_non_nullable
as int,retired: null == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as int,audited: null == audited ? _self.audited : audited // ignore: cast_nullable_to_non_nullable
as int,auditable: null == auditable ? _self.auditable : auditable // ignore: cast_nullable_to_non_nullable
as int,openAudits: null == openAudits ? _self._openAudits : openAudits // ignore: cast_nullable_to_non_nullable
as Map<AuditVerdict, int>,wearProfiled: null == wearProfiled ? _self.wearProfiled : wearProfiled // ignore: cast_nullable_to_non_nullable
as int,wearProfilable: null == wearProfilable ? _self.wearProfilable : wearProfilable // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$SystemHealth {

 bool get redisUp; int? get databaseSizeBytes;
/// Create a copy of SystemHealth
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SystemHealthCopyWith<SystemHealth> get copyWith => _$SystemHealthCopyWithImpl<SystemHealth>(this as SystemHealth, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SystemHealth;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SystemHealth&&(identical(other.redisUp, _this.redisUp) || other.redisUp == _this.redisUp)&&(identical(other.databaseSizeBytes, _this.databaseSizeBytes) || other.databaseSizeBytes == _this.databaseSizeBytes));
}


@override
int get hashCode {
  final _this = this as SystemHealth;
  return Object.hash(runtimeType,_this.redisUp,_this.databaseSizeBytes);
}

@override
String toString() {
  final _this = this as SystemHealth;
  return 'SystemHealth(redisUp: ${_this.redisUp}, databaseSizeBytes: ${_this.databaseSizeBytes})';
}


}

/// @nodoc
abstract mixin class $SystemHealthCopyWith<$Res>  {
  factory $SystemHealthCopyWith(SystemHealth value, $Res Function(SystemHealth) _then) = _$SystemHealthCopyWithImpl;
@useResult
$Res call({
 bool redisUp, int? databaseSizeBytes
});




}
/// @nodoc
class _$SystemHealthCopyWithImpl<$Res>
    implements $SystemHealthCopyWith<$Res> {
  _$SystemHealthCopyWithImpl(this._self, this._then);

  final SystemHealth _self;
  final $Res Function(SystemHealth) _then;

/// Create a copy of SystemHealth
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? redisUp = null,Object? databaseSizeBytes = freezed,}) {
  return _then(SystemHealth(
redisUp: null == redisUp ? _self.redisUp : redisUp // ignore: cast_nullable_to_non_nullable
as bool,databaseSizeBytes: freezed == databaseSizeBytes ? _self.databaseSizeBytes : databaseSizeBytes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [SystemHealth].
extension SystemHealthPatterns on SystemHealth {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SystemHealth value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SystemHealth() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SystemHealth value)  $default,){
final _that = this;
switch (_that) {
case _SystemHealth():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SystemHealth value)?  $default,){
final _that = this;
switch (_that) {
case _SystemHealth() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool redisUp,  int? databaseSizeBytes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SystemHealth() when $default != null:
return $default(_that.redisUp,_that.databaseSizeBytes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool redisUp,  int? databaseSizeBytes)  $default,) {final _that = this;
switch (_that) {
case _SystemHealth():
return $default(_that.redisUp,_that.databaseSizeBytes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool redisUp,  int? databaseSizeBytes)?  $default,) {final _that = this;
switch (_that) {
case _SystemHealth() when $default != null:
return $default(_that.redisUp,_that.databaseSizeBytes);case _:
  return null;

}
}

}

/// @nodoc


class _SystemHealth implements SystemHealth {
  const _SystemHealth({required this.redisUp, this.databaseSizeBytes});
  

@override final  bool redisUp;
@override final  int? databaseSizeBytes;

/// Create a copy of SystemHealth
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SystemHealthCopyWith<_SystemHealth> get copyWith => __$SystemHealthCopyWithImpl<_SystemHealth>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SystemHealth&&(identical(other.redisUp, redisUp) || other.redisUp == redisUp)&&(identical(other.databaseSizeBytes, databaseSizeBytes) || other.databaseSizeBytes == databaseSizeBytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,redisUp,databaseSizeBytes);
}

@override
String toString() {
    return 'SystemHealth(redisUp: $redisUp, databaseSizeBytes: $databaseSizeBytes)';
}


}

/// @nodoc
abstract mixin class _$SystemHealthCopyWith<$Res> implements $SystemHealthCopyWith<$Res> {
  factory _$SystemHealthCopyWith(_SystemHealth value, $Res Function(_SystemHealth) _then) = __$SystemHealthCopyWithImpl;
@override @useResult
$Res call({
 bool redisUp, int? databaseSizeBytes
});




}
/// @nodoc
class __$SystemHealthCopyWithImpl<$Res>
    implements _$SystemHealthCopyWith<$Res> {
  __$SystemHealthCopyWithImpl(this._self, this._then);

  final _SystemHealth _self;
  final $Res Function(_SystemHealth) _then;

/// Create a copy of SystemHealth
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? redisUp = null,Object? databaseSizeBytes = freezed,}) {
  return _then(_SystemHealth(
redisUp: null == redisUp ? _self.redisUp : redisUp // ignore: cast_nullable_to_non_nullable
as bool,databaseSizeBytes: freezed == databaseSizeBytes ? _self.databaseSizeBytes : databaseSizeBytes // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$FeedOverview {

/// Outfits with enough likes lately to count as popular.
 int get popularOutfits;/// When they were last counted. Null before the first count.
 DateTime? get popularityRefreshedAt;
/// Create a copy of FeedOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedOverviewCopyWith<FeedOverview> get copyWith => _$FeedOverviewCopyWithImpl<FeedOverview>(this as FeedOverview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedOverview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedOverview&&(identical(other.popularOutfits, _this.popularOutfits) || other.popularOutfits == _this.popularOutfits)&&(identical(other.popularityRefreshedAt, _this.popularityRefreshedAt) || other.popularityRefreshedAt == _this.popularityRefreshedAt));
}


@override
int get hashCode {
  final _this = this as FeedOverview;
  return Object.hash(runtimeType,_this.popularOutfits,_this.popularityRefreshedAt);
}

@override
String toString() {
  final _this = this as FeedOverview;
  return 'FeedOverview(popularOutfits: ${_this.popularOutfits}, popularityRefreshedAt: ${_this.popularityRefreshedAt})';
}


}

/// @nodoc
abstract mixin class $FeedOverviewCopyWith<$Res>  {
  factory $FeedOverviewCopyWith(FeedOverview value, $Res Function(FeedOverview) _then) = _$FeedOverviewCopyWithImpl;
@useResult
$Res call({
 int popularOutfits, DateTime? popularityRefreshedAt
});




}
/// @nodoc
class _$FeedOverviewCopyWithImpl<$Res>
    implements $FeedOverviewCopyWith<$Res> {
  _$FeedOverviewCopyWithImpl(this._self, this._then);

  final FeedOverview _self;
  final $Res Function(FeedOverview) _then;

/// Create a copy of FeedOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? popularOutfits = null,Object? popularityRefreshedAt = freezed,}) {
  return _then(FeedOverview(
popularOutfits: null == popularOutfits ? _self.popularOutfits : popularOutfits // ignore: cast_nullable_to_non_nullable
as int,popularityRefreshedAt: freezed == popularityRefreshedAt ? _self.popularityRefreshedAt : popularityRefreshedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedOverview].
extension FeedOverviewPatterns on FeedOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedOverview value)  $default,){
final _that = this;
switch (_that) {
case _FeedOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedOverview value)?  $default,){
final _that = this;
switch (_that) {
case _FeedOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int popularOutfits,  DateTime? popularityRefreshedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedOverview() when $default != null:
return $default(_that.popularOutfits,_that.popularityRefreshedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int popularOutfits,  DateTime? popularityRefreshedAt)  $default,) {final _that = this;
switch (_that) {
case _FeedOverview():
return $default(_that.popularOutfits,_that.popularityRefreshedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int popularOutfits,  DateTime? popularityRefreshedAt)?  $default,) {final _that = this;
switch (_that) {
case _FeedOverview() when $default != null:
return $default(_that.popularOutfits,_that.popularityRefreshedAt);case _:
  return null;

}
}

}

/// @nodoc


class _FeedOverview implements FeedOverview {
  const _FeedOverview({required this.popularOutfits, this.popularityRefreshedAt});
  

/// Outfits with enough likes lately to count as popular.
@override final  int popularOutfits;
/// When they were last counted. Null before the first count.
@override final  DateTime? popularityRefreshedAt;

/// Create a copy of FeedOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedOverviewCopyWith<_FeedOverview> get copyWith => __$FeedOverviewCopyWithImpl<_FeedOverview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedOverview&&(identical(other.popularOutfits, popularOutfits) || other.popularOutfits == popularOutfits)&&(identical(other.popularityRefreshedAt, popularityRefreshedAt) || other.popularityRefreshedAt == popularityRefreshedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,popularOutfits,popularityRefreshedAt);
}

@override
String toString() {
    return 'FeedOverview(popularOutfits: $popularOutfits, popularityRefreshedAt: $popularityRefreshedAt)';
}


}

/// @nodoc
abstract mixin class _$FeedOverviewCopyWith<$Res> implements $FeedOverviewCopyWith<$Res> {
  factory _$FeedOverviewCopyWith(_FeedOverview value, $Res Function(_FeedOverview) _then) = __$FeedOverviewCopyWithImpl;
@override @useResult
$Res call({
 int popularOutfits, DateTime? popularityRefreshedAt
});




}
/// @nodoc
class __$FeedOverviewCopyWithImpl<$Res>
    implements _$FeedOverviewCopyWith<$Res> {
  __$FeedOverviewCopyWithImpl(this._self, this._then);

  final _FeedOverview _self;
  final $Res Function(_FeedOverview) _then;

/// Create a copy of FeedOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? popularOutfits = null,Object? popularityRefreshedAt = freezed,}) {
  return _then(_FeedOverview(
popularOutfits: null == popularOutfits ? _self.popularOutfits : popularOutfits // ignore: cast_nullable_to_non_nullable
as int,popularityRefreshedAt: freezed == popularityRefreshedAt ? _self.popularityRefreshedAt : popularityRefreshedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$AdminOverview {

 CatalogHealth get catalog; FeedOverview get feed; AdminModels get models; List<AdminJob> get jobs; SystemHealth get health;
/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminOverviewCopyWith<AdminOverview> get copyWith => _$AdminOverviewCopyWithImpl<AdminOverview>(this as AdminOverview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminOverview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminOverview&&(identical(other.catalog, _this.catalog) || other.catalog == _this.catalog)&&(identical(other.feed, _this.feed) || other.feed == _this.feed)&&(identical(other.models, _this.models) || other.models == _this.models)&&const DeepCollectionEquality().equals(other.jobs, _this.jobs)&&(identical(other.health, _this.health) || other.health == _this.health));
}


@override
int get hashCode {
  final _this = this as AdminOverview;
  return Object.hash(runtimeType,_this.catalog,_this.feed,_this.models,const DeepCollectionEquality().hash(_this.jobs),_this.health);
}

@override
String toString() {
  final _this = this as AdminOverview;
  return 'AdminOverview(catalog: ${_this.catalog}, feed: ${_this.feed}, models: ${_this.models}, jobs: ${_this.jobs}, health: ${_this.health})';
}


}

/// @nodoc
abstract mixin class $AdminOverviewCopyWith<$Res>  {
  factory $AdminOverviewCopyWith(AdminOverview value, $Res Function(AdminOverview) _then) = _$AdminOverviewCopyWithImpl;
@useResult
$Res call({
 CatalogHealth catalog, FeedOverview feed, AdminModels models, List<AdminJob> jobs, SystemHealth health
});


$CatalogHealthCopyWith<$Res> get catalog;$FeedOverviewCopyWith<$Res> get feed;$AdminModelsCopyWith<$Res> get models;$SystemHealthCopyWith<$Res> get health;

}
/// @nodoc
class _$AdminOverviewCopyWithImpl<$Res>
    implements $AdminOverviewCopyWith<$Res> {
  _$AdminOverviewCopyWithImpl(this._self, this._then);

  final AdminOverview _self;
  final $Res Function(AdminOverview) _then;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? catalog = null,Object? feed = null,Object? models = null,Object? jobs = null,Object? health = null,}) {
  return _then(AdminOverview(
catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CatalogHealth,feed: null == feed ? _self.feed : feed // ignore: cast_nullable_to_non_nullable
as FeedOverview,models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as AdminModels,jobs: null == jobs ? _self.jobs : jobs // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,health: null == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as SystemHealth,
  ));
}
/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogHealthCopyWith<$Res> get catalog {
  
  return $CatalogHealthCopyWith<$Res>(_self.catalog, (value) {
    return _then(_self.copyWith(catalog: value));
  });
}/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeedOverviewCopyWith<$Res> get feed {
  
  return $FeedOverviewCopyWith<$Res>(_self.feed, (value) {
    return _then(_self.copyWith(feed: value));
  });
}/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminModelsCopyWith<$Res> get models {
  
  return $AdminModelsCopyWith<$Res>(_self.models, (value) {
    return _then(_self.copyWith(models: value));
  });
}/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SystemHealthCopyWith<$Res> get health {
  
  return $SystemHealthCopyWith<$Res>(_self.health, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminOverview].
extension AdminOverviewPatterns on AdminOverview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminOverview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminOverview value)  $default,){
final _that = this;
switch (_that) {
case _AdminOverview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminOverview value)?  $default,){
final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( CatalogHealth catalog,  FeedOverview feed,  AdminModels models,  List<AdminJob> jobs,  SystemHealth health)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
return $default(_that.catalog,_that.feed,_that.models,_that.jobs,_that.health);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( CatalogHealth catalog,  FeedOverview feed,  AdminModels models,  List<AdminJob> jobs,  SystemHealth health)  $default,) {final _that = this;
switch (_that) {
case _AdminOverview():
return $default(_that.catalog,_that.feed,_that.models,_that.jobs,_that.health);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( CatalogHealth catalog,  FeedOverview feed,  AdminModels models,  List<AdminJob> jobs,  SystemHealth health)?  $default,) {final _that = this;
switch (_that) {
case _AdminOverview() when $default != null:
return $default(_that.catalog,_that.feed,_that.models,_that.jobs,_that.health);case _:
  return null;

}
}

}

/// @nodoc


class _AdminOverview implements AdminOverview {
  const _AdminOverview({required this.catalog, required this.feed, required this.models, required  List<AdminJob> jobs, required this.health}): _jobs = jobs;
  

@override final  CatalogHealth catalog;
@override final  FeedOverview feed;
@override final  AdminModels models;
 final  List<AdminJob> _jobs;
@override List<AdminJob> get jobs {
  if (_jobs is EqualUnmodifiableListView) return _jobs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_jobs);
}

@override final  SystemHealth health;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminOverviewCopyWith<_AdminOverview> get copyWith => __$AdminOverviewCopyWithImpl<_AdminOverview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminOverview&&(identical(other.catalog, catalog) || other.catalog == catalog)&&(identical(other.feed, feed) || other.feed == feed)&&(identical(other.models, models) || other.models == models)&&const DeepCollectionEquality().equals(other.jobs, _jobs)&&(identical(other.health, health) || other.health == health));
}


@override
int get hashCode {
    return Object.hash(runtimeType,catalog,feed,models,const DeepCollectionEquality().hash(_jobs),health);
}

@override
String toString() {
    return 'AdminOverview(catalog: $catalog, feed: $feed, models: $models, jobs: $jobs, health: $health)';
}


}

/// @nodoc
abstract mixin class _$AdminOverviewCopyWith<$Res> implements $AdminOverviewCopyWith<$Res> {
  factory _$AdminOverviewCopyWith(_AdminOverview value, $Res Function(_AdminOverview) _then) = __$AdminOverviewCopyWithImpl;
@override @useResult
$Res call({
 CatalogHealth catalog, FeedOverview feed, AdminModels models, List<AdminJob> jobs, SystemHealth health
});


@override $CatalogHealthCopyWith<$Res> get catalog;@override $FeedOverviewCopyWith<$Res> get feed;@override $AdminModelsCopyWith<$Res> get models;@override $SystemHealthCopyWith<$Res> get health;

}
/// @nodoc
class __$AdminOverviewCopyWithImpl<$Res>
    implements _$AdminOverviewCopyWith<$Res> {
  __$AdminOverviewCopyWithImpl(this._self, this._then);

  final _AdminOverview _self;
  final $Res Function(_AdminOverview) _then;

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? catalog = null,Object? feed = null,Object? models = null,Object? jobs = null,Object? health = null,}) {
  return _then(_AdminOverview(
catalog: null == catalog ? _self.catalog : catalog // ignore: cast_nullable_to_non_nullable
as CatalogHealth,feed: null == feed ? _self.feed : feed // ignore: cast_nullable_to_non_nullable
as FeedOverview,models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as AdminModels,jobs: null == jobs ? _self._jobs : jobs // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,health: null == health ? _self.health : health // ignore: cast_nullable_to_non_nullable
as SystemHealth,
  ));
}

/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$CatalogHealthCopyWith<$Res> get catalog {
  
  return $CatalogHealthCopyWith<$Res>(_self.catalog, (value) {
    return _then(_self.copyWith(catalog: value));
  });
}/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$FeedOverviewCopyWith<$Res> get feed {
  
  return $FeedOverviewCopyWith<$Res>(_self.feed, (value) {
    return _then(_self.copyWith(feed: value));
  });
}/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminModelsCopyWith<$Res> get models {
  
  return $AdminModelsCopyWith<$Res>(_self.models, (value) {
    return _then(_self.copyWith(models: value));
  });
}/// Create a copy of AdminOverview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SystemHealthCopyWith<$Res> get health {
  
  return $SystemHealthCopyWith<$Res>(_self.health, (value) {
    return _then(_self.copyWith(health: value));
  });
}
}

// dart format on
