// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'catalog_audit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuditProduct {

 String get productId; bool get retired; String? get name; Uri? get imageUrl; String? get description; double? get basePrice; String? get currency; AuditRole? get role; String? get gender; String? get articleType; String? get baseColour; String? get usage; DateTime? get auditedAt;
/// Create a copy of AuditProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditProductCopyWith<AuditProduct> get copyWith => _$AuditProductCopyWithImpl<AuditProduct>(this as AuditProduct, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuditProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditProduct&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.retired, _this.retired) || other.retired == _this.retired)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.basePrice, _this.basePrice) || other.basePrice == _this.basePrice)&&(identical(other.currency, _this.currency) || other.currency == _this.currency)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.gender, _this.gender) || other.gender == _this.gender)&&(identical(other.articleType, _this.articleType) || other.articleType == _this.articleType)&&(identical(other.baseColour, _this.baseColour) || other.baseColour == _this.baseColour)&&(identical(other.usage, _this.usage) || other.usage == _this.usage)&&(identical(other.auditedAt, _this.auditedAt) || other.auditedAt == _this.auditedAt));
}


@override
int get hashCode {
  final _this = this as AuditProduct;
  return Object.hash(runtimeType,_this.productId,_this.retired,_this.name,_this.imageUrl,_this.description,_this.basePrice,_this.currency,_this.role,_this.gender,_this.articleType,_this.baseColour,_this.usage,_this.auditedAt);
}

@override
String toString() {
  final _this = this as AuditProduct;
  return 'AuditProduct(productId: ${_this.productId}, retired: ${_this.retired}, name: ${_this.name}, imageUrl: ${_this.imageUrl}, description: ${_this.description}, basePrice: ${_this.basePrice}, currency: ${_this.currency}, role: ${_this.role}, gender: ${_this.gender}, articleType: ${_this.articleType}, baseColour: ${_this.baseColour}, usage: ${_this.usage}, auditedAt: ${_this.auditedAt})';
}


}

/// @nodoc
abstract mixin class $AuditProductCopyWith<$Res>  {
  factory $AuditProductCopyWith(AuditProduct value, $Res Function(AuditProduct) _then) = _$AuditProductCopyWithImpl;
@useResult
$Res call({
 String productId, bool retired, String? name, Uri? imageUrl, String? description, double? basePrice, String? currency, AuditRole? role, String? gender, String? articleType, String? baseColour, String? usage, DateTime? auditedAt
});




}
/// @nodoc
class _$AuditProductCopyWithImpl<$Res>
    implements $AuditProductCopyWith<$Res> {
  _$AuditProductCopyWithImpl(this._self, this._then);

  final AuditProduct _self;
  final $Res Function(AuditProduct) _then;

/// Create a copy of AuditProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? retired = null,Object? name = freezed,Object? imageUrl = freezed,Object? description = freezed,Object? basePrice = freezed,Object? currency = freezed,Object? role = freezed,Object? gender = freezed,Object? articleType = freezed,Object? baseColour = freezed,Object? usage = freezed,Object? auditedAt = freezed,}) {
  return _then(AuditProduct(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,retired: null == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as bool,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,basePrice: freezed == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AuditRole?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,articleType: freezed == articleType ? _self.articleType : articleType // ignore: cast_nullable_to_non_nullable
as String?,baseColour: freezed == baseColour ? _self.baseColour : baseColour // ignore: cast_nullable_to_non_nullable
as String?,usage: freezed == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as String?,auditedAt: freezed == auditedAt ? _self.auditedAt : auditedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditProduct].
extension AuditProductPatterns on AuditProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditProduct value)  $default,){
final _that = this;
switch (_that) {
case _AuditProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditProduct value)?  $default,){
final _that = this;
switch (_that) {
case _AuditProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  bool retired,  String? name,  Uri? imageUrl,  String? description,  double? basePrice,  String? currency,  AuditRole? role,  String? gender,  String? articleType,  String? baseColour,  String? usage,  DateTime? auditedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditProduct() when $default != null:
return $default(_that.productId,_that.retired,_that.name,_that.imageUrl,_that.description,_that.basePrice,_that.currency,_that.role,_that.gender,_that.articleType,_that.baseColour,_that.usage,_that.auditedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  bool retired,  String? name,  Uri? imageUrl,  String? description,  double? basePrice,  String? currency,  AuditRole? role,  String? gender,  String? articleType,  String? baseColour,  String? usage,  DateTime? auditedAt)  $default,) {final _that = this;
switch (_that) {
case _AuditProduct():
return $default(_that.productId,_that.retired,_that.name,_that.imageUrl,_that.description,_that.basePrice,_that.currency,_that.role,_that.gender,_that.articleType,_that.baseColour,_that.usage,_that.auditedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  bool retired,  String? name,  Uri? imageUrl,  String? description,  double? basePrice,  String? currency,  AuditRole? role,  String? gender,  String? articleType,  String? baseColour,  String? usage,  DateTime? auditedAt)?  $default,) {final _that = this;
switch (_that) {
case _AuditProduct() when $default != null:
return $default(_that.productId,_that.retired,_that.name,_that.imageUrl,_that.description,_that.basePrice,_that.currency,_that.role,_that.gender,_that.articleType,_that.baseColour,_that.usage,_that.auditedAt);case _:
  return null;

}
}

}

/// @nodoc


class _AuditProduct extends AuditProduct {
  const _AuditProduct({required this.productId, required this.retired, this.name, this.imageUrl, this.description, this.basePrice, this.currency, this.role, this.gender, this.articleType, this.baseColour, this.usage, this.auditedAt}): super._();
  

@override final  String productId;
@override final  bool retired;
@override final  String? name;
@override final  Uri? imageUrl;
@override final  String? description;
@override final  double? basePrice;
@override final  String? currency;
@override final  AuditRole? role;
@override final  String? gender;
@override final  String? articleType;
@override final  String? baseColour;
@override final  String? usage;
@override final  DateTime? auditedAt;

/// Create a copy of AuditProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditProductCopyWith<_AuditProduct> get copyWith => __$AuditProductCopyWithImpl<_AuditProduct>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditProduct&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.retired, retired) || other.retired == retired)&&(identical(other.name, name) || other.name == name)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.description, description) || other.description == description)&&(identical(other.basePrice, basePrice) || other.basePrice == basePrice)&&(identical(other.currency, currency) || other.currency == currency)&&(identical(other.role, role) || other.role == role)&&(identical(other.gender, gender) || other.gender == gender)&&(identical(other.articleType, articleType) || other.articleType == articleType)&&(identical(other.baseColour, baseColour) || other.baseColour == baseColour)&&(identical(other.usage, usage) || other.usage == usage)&&(identical(other.auditedAt, auditedAt) || other.auditedAt == auditedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,productId,retired,name,imageUrl,description,basePrice,currency,role,gender,articleType,baseColour,usage,auditedAt);
}

@override
String toString() {
    return 'AuditProduct(productId: $productId, retired: $retired, name: $name, imageUrl: $imageUrl, description: $description, basePrice: $basePrice, currency: $currency, role: $role, gender: $gender, articleType: $articleType, baseColour: $baseColour, usage: $usage, auditedAt: $auditedAt)';
}


}

/// @nodoc
abstract mixin class _$AuditProductCopyWith<$Res> implements $AuditProductCopyWith<$Res> {
  factory _$AuditProductCopyWith(_AuditProduct value, $Res Function(_AuditProduct) _then) = __$AuditProductCopyWithImpl;
@override @useResult
$Res call({
 String productId, bool retired, String? name, Uri? imageUrl, String? description, double? basePrice, String? currency, AuditRole? role, String? gender, String? articleType, String? baseColour, String? usage, DateTime? auditedAt
});




}
/// @nodoc
class __$AuditProductCopyWithImpl<$Res>
    implements _$AuditProductCopyWith<$Res> {
  __$AuditProductCopyWithImpl(this._self, this._then);

  final _AuditProduct _self;
  final $Res Function(_AuditProduct) _then;

/// Create a copy of AuditProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? retired = null,Object? name = freezed,Object? imageUrl = freezed,Object? description = freezed,Object? basePrice = freezed,Object? currency = freezed,Object? role = freezed,Object? gender = freezed,Object? articleType = freezed,Object? baseColour = freezed,Object? usage = freezed,Object? auditedAt = freezed,}) {
  return _then(_AuditProduct(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,retired: null == retired ? _self.retired : retired // ignore: cast_nullable_to_non_nullable
as bool,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,basePrice: freezed == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double?,currency: freezed == currency ? _self.currency : currency // ignore: cast_nullable_to_non_nullable
as String?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AuditRole?,gender: freezed == gender ? _self.gender : gender // ignore: cast_nullable_to_non_nullable
as String?,articleType: freezed == articleType ? _self.articleType : articleType // ignore: cast_nullable_to_non_nullable
as String?,baseColour: freezed == baseColour ? _self.baseColour : baseColour // ignore: cast_nullable_to_non_nullable
as String?,usage: freezed == usage ? _self.usage : usage // ignore: cast_nullable_to_non_nullable
as String?,auditedAt: freezed == auditedAt ? _self.auditedAt : auditedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$RankedOption {

 String get value; double get probability;
/// Create a copy of RankedOption
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RankedOptionCopyWith<RankedOption> get copyWith => _$RankedOptionCopyWithImpl<RankedOption>(this as RankedOption, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RankedOption;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RankedOption&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.probability, _this.probability) || other.probability == _this.probability));
}


@override
int get hashCode {
  final _this = this as RankedOption;
  return Object.hash(runtimeType,_this.value,_this.probability);
}

@override
String toString() {
  final _this = this as RankedOption;
  return 'RankedOption(value: ${_this.value}, probability: ${_this.probability})';
}


}

/// @nodoc
abstract mixin class $RankedOptionCopyWith<$Res>  {
  factory $RankedOptionCopyWith(RankedOption value, $Res Function(RankedOption) _then) = _$RankedOptionCopyWithImpl;
@useResult
$Res call({
 String value, double probability
});




}
/// @nodoc
class _$RankedOptionCopyWithImpl<$Res>
    implements $RankedOptionCopyWith<$Res> {
  _$RankedOptionCopyWithImpl(this._self, this._then);

  final RankedOption _self;
  final $Res Function(RankedOption) _then;

/// Create a copy of RankedOption
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? probability = null,}) {
  return _then(RankedOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,probability: null == probability ? _self.probability : probability // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RankedOption].
extension RankedOptionPatterns on RankedOption {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RankedOption value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RankedOption() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RankedOption value)  $default,){
final _that = this;
switch (_that) {
case _RankedOption():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RankedOption value)?  $default,){
final _that = this;
switch (_that) {
case _RankedOption() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  double probability)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RankedOption() when $default != null:
return $default(_that.value,_that.probability);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  double probability)  $default,) {final _that = this;
switch (_that) {
case _RankedOption():
return $default(_that.value,_that.probability);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  double probability)?  $default,) {final _that = this;
switch (_that) {
case _RankedOption() when $default != null:
return $default(_that.value,_that.probability);case _:
  return null;

}
}

}

/// @nodoc


class _RankedOption implements RankedOption {
  const _RankedOption({required this.value, required this.probability});
  

@override final  String value;
@override final  double probability;

/// Create a copy of RankedOption
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RankedOptionCopyWith<_RankedOption> get copyWith => __$RankedOptionCopyWithImpl<_RankedOption>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RankedOption&&(identical(other.value, value) || other.value == value)&&(identical(other.probability, probability) || other.probability == probability));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,probability);
}

@override
String toString() {
    return 'RankedOption(value: $value, probability: $probability)';
}


}

/// @nodoc
abstract mixin class _$RankedOptionCopyWith<$Res> implements $RankedOptionCopyWith<$Res> {
  factory _$RankedOptionCopyWith(_RankedOption value, $Res Function(_RankedOption) _then) = __$RankedOptionCopyWithImpl;
@override @useResult
$Res call({
 String value, double probability
});




}
/// @nodoc
class __$RankedOptionCopyWithImpl<$Res>
    implements _$RankedOptionCopyWith<$Res> {
  __$RankedOptionCopyWithImpl(this._self, this._then);

  final _RankedOption _self;
  final $Res Function(_RankedOption) _then;

/// Create a copy of RankedOption
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? probability = null,}) {
  return _then(_RankedOption(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,probability: null == probability ? _self.probability : probability // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc
mixin _$AuditSuggestion {

 AuditAttribute get attribute; String get suggested; double get confidence; bool get differsFromCurrent; List<RankedOption> get top; String? get current; double? get currentProbability;
/// Create a copy of AuditSuggestion
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditSuggestionCopyWith<AuditSuggestion> get copyWith => _$AuditSuggestionCopyWithImpl<AuditSuggestion>(this as AuditSuggestion, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuditSuggestion;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditSuggestion&&(identical(other.attribute, _this.attribute) || other.attribute == _this.attribute)&&(identical(other.suggested, _this.suggested) || other.suggested == _this.suggested)&&(identical(other.confidence, _this.confidence) || other.confidence == _this.confidence)&&(identical(other.differsFromCurrent, _this.differsFromCurrent) || other.differsFromCurrent == _this.differsFromCurrent)&&const DeepCollectionEquality().equals(other.top, _this.top)&&(identical(other.current, _this.current) || other.current == _this.current)&&(identical(other.currentProbability, _this.currentProbability) || other.currentProbability == _this.currentProbability));
}


@override
int get hashCode {
  final _this = this as AuditSuggestion;
  return Object.hash(runtimeType,_this.attribute,_this.suggested,_this.confidence,_this.differsFromCurrent,const DeepCollectionEquality().hash(_this.top),_this.current,_this.currentProbability);
}

@override
String toString() {
  final _this = this as AuditSuggestion;
  return 'AuditSuggestion(attribute: ${_this.attribute}, suggested: ${_this.suggested}, confidence: ${_this.confidence}, differsFromCurrent: ${_this.differsFromCurrent}, top: ${_this.top}, current: ${_this.current}, currentProbability: ${_this.currentProbability})';
}


}

/// @nodoc
abstract mixin class $AuditSuggestionCopyWith<$Res>  {
  factory $AuditSuggestionCopyWith(AuditSuggestion value, $Res Function(AuditSuggestion) _then) = _$AuditSuggestionCopyWithImpl;
@useResult
$Res call({
 AuditAttribute attribute, String suggested, double confidence, bool differsFromCurrent, List<RankedOption> top, String? current, double? currentProbability
});




}
/// @nodoc
class _$AuditSuggestionCopyWithImpl<$Res>
    implements $AuditSuggestionCopyWith<$Res> {
  _$AuditSuggestionCopyWithImpl(this._self, this._then);

  final AuditSuggestion _self;
  final $Res Function(AuditSuggestion) _then;

/// Create a copy of AuditSuggestion
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attribute = null,Object? suggested = null,Object? confidence = null,Object? differsFromCurrent = null,Object? top = null,Object? current = freezed,Object? currentProbability = freezed,}) {
  return _then(AuditSuggestion(
attribute: null == attribute ? _self.attribute : attribute // ignore: cast_nullable_to_non_nullable
as AuditAttribute,suggested: null == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,differsFromCurrent: null == differsFromCurrent ? _self.differsFromCurrent : differsFromCurrent // ignore: cast_nullable_to_non_nullable
as bool,top: null == top ? _self.top : top // ignore: cast_nullable_to_non_nullable
as List<RankedOption>,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String?,currentProbability: freezed == currentProbability ? _self.currentProbability : currentProbability // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditSuggestion].
extension AuditSuggestionPatterns on AuditSuggestion {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditSuggestion value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditSuggestion() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditSuggestion value)  $default,){
final _that = this;
switch (_that) {
case _AuditSuggestion():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditSuggestion value)?  $default,){
final _that = this;
switch (_that) {
case _AuditSuggestion() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AuditAttribute attribute,  String suggested,  double confidence,  bool differsFromCurrent,  List<RankedOption> top,  String? current,  double? currentProbability)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditSuggestion() when $default != null:
return $default(_that.attribute,_that.suggested,_that.confidence,_that.differsFromCurrent,_that.top,_that.current,_that.currentProbability);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AuditAttribute attribute,  String suggested,  double confidence,  bool differsFromCurrent,  List<RankedOption> top,  String? current,  double? currentProbability)  $default,) {final _that = this;
switch (_that) {
case _AuditSuggestion():
return $default(_that.attribute,_that.suggested,_that.confidence,_that.differsFromCurrent,_that.top,_that.current,_that.currentProbability);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AuditAttribute attribute,  String suggested,  double confidence,  bool differsFromCurrent,  List<RankedOption> top,  String? current,  double? currentProbability)?  $default,) {final _that = this;
switch (_that) {
case _AuditSuggestion() when $default != null:
return $default(_that.attribute,_that.suggested,_that.confidence,_that.differsFromCurrent,_that.top,_that.current,_that.currentProbability);case _:
  return null;

}
}

}

/// @nodoc


class _AuditSuggestion implements AuditSuggestion {
  const _AuditSuggestion({required this.attribute, required this.suggested, required this.confidence, required this.differsFromCurrent, required  List<RankedOption> top, this.current, this.currentProbability}): _top = top;
  

@override final  AuditAttribute attribute;
@override final  String suggested;
@override final  double confidence;
@override final  bool differsFromCurrent;
 final  List<RankedOption> _top;
@override List<RankedOption> get top {
  if (_top is EqualUnmodifiableListView) return _top;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_top);
}

@override final  String? current;
@override final  double? currentProbability;

/// Create a copy of AuditSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditSuggestionCopyWith<_AuditSuggestion> get copyWith => __$AuditSuggestionCopyWithImpl<_AuditSuggestion>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditSuggestion&&(identical(other.attribute, attribute) || other.attribute == attribute)&&(identical(other.suggested, suggested) || other.suggested == suggested)&&(identical(other.confidence, confidence) || other.confidence == confidence)&&(identical(other.differsFromCurrent, differsFromCurrent) || other.differsFromCurrent == differsFromCurrent)&&const DeepCollectionEquality().equals(other.top, _top)&&(identical(other.current, current) || other.current == current)&&(identical(other.currentProbability, currentProbability) || other.currentProbability == currentProbability));
}


@override
int get hashCode {
    return Object.hash(runtimeType,attribute,suggested,confidence,differsFromCurrent,const DeepCollectionEquality().hash(_top),current,currentProbability);
}

@override
String toString() {
    return 'AuditSuggestion(attribute: $attribute, suggested: $suggested, confidence: $confidence, differsFromCurrent: $differsFromCurrent, top: $top, current: $current, currentProbability: $currentProbability)';
}


}

/// @nodoc
abstract mixin class _$AuditSuggestionCopyWith<$Res> implements $AuditSuggestionCopyWith<$Res> {
  factory _$AuditSuggestionCopyWith(_AuditSuggestion value, $Res Function(_AuditSuggestion) _then) = __$AuditSuggestionCopyWithImpl;
@override @useResult
$Res call({
 AuditAttribute attribute, String suggested, double confidence, bool differsFromCurrent, List<RankedOption> top, String? current, double? currentProbability
});




}
/// @nodoc
class __$AuditSuggestionCopyWithImpl<$Res>
    implements _$AuditSuggestionCopyWith<$Res> {
  __$AuditSuggestionCopyWithImpl(this._self, this._then);

  final _AuditSuggestion _self;
  final $Res Function(_AuditSuggestion) _then;

/// Create a copy of AuditSuggestion
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attribute = null,Object? suggested = null,Object? confidence = null,Object? differsFromCurrent = null,Object? top = null,Object? current = freezed,Object? currentProbability = freezed,}) {
  return _then(_AuditSuggestion(
attribute: null == attribute ? _self.attribute : attribute // ignore: cast_nullable_to_non_nullable
as AuditAttribute,suggested: null == suggested ? _self.suggested : suggested // ignore: cast_nullable_to_non_nullable
as String,confidence: null == confidence ? _self.confidence : confidence // ignore: cast_nullable_to_non_nullable
as double,differsFromCurrent: null == differsFromCurrent ? _self.differsFromCurrent : differsFromCurrent // ignore: cast_nullable_to_non_nullable
as bool,top: null == top ? _self._top : top // ignore: cast_nullable_to_non_nullable
as List<RankedOption>,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as String?,currentProbability: freezed == currentProbability ? _self.currentProbability : currentProbability // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$AuditChange {

 String get field; String? get before; String? get after; bool get byHand;
/// Create a copy of AuditChange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditChangeCopyWith<AuditChange> get copyWith => _$AuditChangeCopyWithImpl<AuditChange>(this as AuditChange, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuditChange;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditChange&&(identical(other.field, _this.field) || other.field == _this.field)&&(identical(other.before, _this.before) || other.before == _this.before)&&(identical(other.after, _this.after) || other.after == _this.after)&&(identical(other.byHand, _this.byHand) || other.byHand == _this.byHand));
}


@override
int get hashCode {
  final _this = this as AuditChange;
  return Object.hash(runtimeType,_this.field,_this.before,_this.after,_this.byHand);
}

@override
String toString() {
  final _this = this as AuditChange;
  return 'AuditChange(field: ${_this.field}, before: ${_this.before}, after: ${_this.after}, byHand: ${_this.byHand})';
}


}

/// @nodoc
abstract mixin class $AuditChangeCopyWith<$Res>  {
  factory $AuditChangeCopyWith(AuditChange value, $Res Function(AuditChange) _then) = _$AuditChangeCopyWithImpl;
@useResult
$Res call({
 String field, String? before, String? after, bool byHand
});




}
/// @nodoc
class _$AuditChangeCopyWithImpl<$Res>
    implements $AuditChangeCopyWith<$Res> {
  _$AuditChangeCopyWithImpl(this._self, this._then);

  final AuditChange _self;
  final $Res Function(AuditChange) _then;

/// Create a copy of AuditChange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? field = null,Object? before = freezed,Object? after = freezed,Object? byHand = null,}) {
  return _then(AuditChange(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as String?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as String?,byHand: null == byHand ? _self.byHand : byHand // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditChange].
extension AuditChangePatterns on AuditChange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditChange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditChange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditChange value)  $default,){
final _that = this;
switch (_that) {
case _AuditChange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditChange value)?  $default,){
final _that = this;
switch (_that) {
case _AuditChange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String field,  String? before,  String? after,  bool byHand)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditChange() when $default != null:
return $default(_that.field,_that.before,_that.after,_that.byHand);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String field,  String? before,  String? after,  bool byHand)  $default,) {final _that = this;
switch (_that) {
case _AuditChange():
return $default(_that.field,_that.before,_that.after,_that.byHand);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String field,  String? before,  String? after,  bool byHand)?  $default,) {final _that = this;
switch (_that) {
case _AuditChange() when $default != null:
return $default(_that.field,_that.before,_that.after,_that.byHand);case _:
  return null;

}
}

}

/// @nodoc


class _AuditChange implements AuditChange {
  const _AuditChange({required this.field, this.before, this.after, this.byHand = false});
  

@override final  String field;
@override final  String? before;
@override final  String? after;
@override@JsonKey() final  bool byHand;

/// Create a copy of AuditChange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditChangeCopyWith<_AuditChange> get copyWith => __$AuditChangeCopyWithImpl<_AuditChange>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditChange&&(identical(other.field, field) || other.field == field)&&(identical(other.before, before) || other.before == before)&&(identical(other.after, after) || other.after == after)&&(identical(other.byHand, byHand) || other.byHand == byHand));
}


@override
int get hashCode {
    return Object.hash(runtimeType,field,before,after,byHand);
}

@override
String toString() {
    return 'AuditChange(field: $field, before: $before, after: $after, byHand: $byHand)';
}


}

/// @nodoc
abstract mixin class _$AuditChangeCopyWith<$Res> implements $AuditChangeCopyWith<$Res> {
  factory _$AuditChangeCopyWith(_AuditChange value, $Res Function(_AuditChange) _then) = __$AuditChangeCopyWithImpl;
@override @useResult
$Res call({
 String field, String? before, String? after, bool byHand
});




}
/// @nodoc
class __$AuditChangeCopyWithImpl<$Res>
    implements _$AuditChangeCopyWith<$Res> {
  __$AuditChangeCopyWithImpl(this._self, this._then);

  final _AuditChange _self;
  final $Res Function(_AuditChange) _then;

/// Create a copy of AuditChange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? field = null,Object? before = freezed,Object? after = freezed,Object? byHand = null,}) {
  return _then(_AuditChange(
field: null == field ? _self.field : field // ignore: cast_nullable_to_non_nullable
as String,before: freezed == before ? _self.before : before // ignore: cast_nullable_to_non_nullable
as String?,after: freezed == after ? _self.after : after // ignore: cast_nullable_to_non_nullable
as String?,byHand: null == byHand ? _self.byHand : byHand // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$CatalogAudit {

 String get auditId; AuditProduct get product; String get classifierModel; AuditVerdict get verdict; AuditReviewStatus get reviewStatus; double get score; Map<AuditCheck, double> get scores; Map<AuditCheck, double> get thresholds; List<AuditSuggestion> get suggestions; List<AuditChange> get appliedChanges; DateTime get createdAt; String? get jobId; DateTime? get reviewedAt;
/// Create a copy of CatalogAudit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CatalogAuditCopyWith<CatalogAudit> get copyWith => _$CatalogAuditCopyWithImpl<CatalogAudit>(this as CatalogAudit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CatalogAudit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CatalogAudit&&(identical(other.auditId, _this.auditId) || other.auditId == _this.auditId)&&(identical(other.product, _this.product) || other.product == _this.product)&&(identical(other.classifierModel, _this.classifierModel) || other.classifierModel == _this.classifierModel)&&(identical(other.verdict, _this.verdict) || other.verdict == _this.verdict)&&(identical(other.reviewStatus, _this.reviewStatus) || other.reviewStatus == _this.reviewStatus)&&(identical(other.score, _this.score) || other.score == _this.score)&&const DeepCollectionEquality().equals(other.scores, _this.scores)&&const DeepCollectionEquality().equals(other.thresholds, _this.thresholds)&&const DeepCollectionEquality().equals(other.suggestions, _this.suggestions)&&const DeepCollectionEquality().equals(other.appliedChanges, _this.appliedChanges)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.jobId, _this.jobId) || other.jobId == _this.jobId)&&(identical(other.reviewedAt, _this.reviewedAt) || other.reviewedAt == _this.reviewedAt));
}


@override
int get hashCode {
  final _this = this as CatalogAudit;
  return Object.hash(runtimeType,_this.auditId,_this.product,_this.classifierModel,_this.verdict,_this.reviewStatus,_this.score,const DeepCollectionEquality().hash(_this.scores),const DeepCollectionEquality().hash(_this.thresholds),const DeepCollectionEquality().hash(_this.suggestions),const DeepCollectionEquality().hash(_this.appliedChanges),_this.createdAt,_this.jobId,_this.reviewedAt);
}

@override
String toString() {
  final _this = this as CatalogAudit;
  return 'CatalogAudit(auditId: ${_this.auditId}, product: ${_this.product}, classifierModel: ${_this.classifierModel}, verdict: ${_this.verdict}, reviewStatus: ${_this.reviewStatus}, score: ${_this.score}, scores: ${_this.scores}, thresholds: ${_this.thresholds}, suggestions: ${_this.suggestions}, appliedChanges: ${_this.appliedChanges}, createdAt: ${_this.createdAt}, jobId: ${_this.jobId}, reviewedAt: ${_this.reviewedAt})';
}


}

/// @nodoc
abstract mixin class $CatalogAuditCopyWith<$Res>  {
  factory $CatalogAuditCopyWith(CatalogAudit value, $Res Function(CatalogAudit) _then) = _$CatalogAuditCopyWithImpl;
@useResult
$Res call({
 String auditId, AuditProduct product, String classifierModel, AuditVerdict verdict, AuditReviewStatus reviewStatus, double score, Map<AuditCheck, double> scores, Map<AuditCheck, double> thresholds, List<AuditSuggestion> suggestions, List<AuditChange> appliedChanges, DateTime createdAt, String? jobId, DateTime? reviewedAt
});


$AuditProductCopyWith<$Res> get product;

}
/// @nodoc
class _$CatalogAuditCopyWithImpl<$Res>
    implements $CatalogAuditCopyWith<$Res> {
  _$CatalogAuditCopyWithImpl(this._self, this._then);

  final CatalogAudit _self;
  final $Res Function(CatalogAudit) _then;

/// Create a copy of CatalogAudit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? auditId = null,Object? product = null,Object? classifierModel = null,Object? verdict = null,Object? reviewStatus = null,Object? score = null,Object? scores = null,Object? thresholds = null,Object? suggestions = null,Object? appliedChanges = null,Object? createdAt = null,Object? jobId = freezed,Object? reviewedAt = freezed,}) {
  return _then(CatalogAudit(
auditId: null == auditId ? _self.auditId : auditId // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as AuditProduct,classifierModel: null == classifierModel ? _self.classifierModel : classifierModel // ignore: cast_nullable_to_non_nullable
as String,verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as AuditVerdict,reviewStatus: null == reviewStatus ? _self.reviewStatus : reviewStatus // ignore: cast_nullable_to_non_nullable
as AuditReviewStatus,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,scores: null == scores ? _self.scores : scores // ignore: cast_nullable_to_non_nullable
as Map<AuditCheck, double>,thresholds: null == thresholds ? _self.thresholds : thresholds // ignore: cast_nullable_to_non_nullable
as Map<AuditCheck, double>,suggestions: null == suggestions ? _self.suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<AuditSuggestion>,appliedChanges: null == appliedChanges ? _self.appliedChanges : appliedChanges // ignore: cast_nullable_to_non_nullable
as List<AuditChange>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,jobId: freezed == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of CatalogAudit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuditProductCopyWith<$Res> get product {
  
  return $AuditProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}


/// Adds pattern-matching-related methods to [CatalogAudit].
extension CatalogAuditPatterns on CatalogAudit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CatalogAudit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CatalogAudit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CatalogAudit value)  $default,){
final _that = this;
switch (_that) {
case _CatalogAudit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CatalogAudit value)?  $default,){
final _that = this;
switch (_that) {
case _CatalogAudit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String auditId,  AuditProduct product,  String classifierModel,  AuditVerdict verdict,  AuditReviewStatus reviewStatus,  double score,  Map<AuditCheck, double> scores,  Map<AuditCheck, double> thresholds,  List<AuditSuggestion> suggestions,  List<AuditChange> appliedChanges,  DateTime createdAt,  String? jobId,  DateTime? reviewedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CatalogAudit() when $default != null:
return $default(_that.auditId,_that.product,_that.classifierModel,_that.verdict,_that.reviewStatus,_that.score,_that.scores,_that.thresholds,_that.suggestions,_that.appliedChanges,_that.createdAt,_that.jobId,_that.reviewedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String auditId,  AuditProduct product,  String classifierModel,  AuditVerdict verdict,  AuditReviewStatus reviewStatus,  double score,  Map<AuditCheck, double> scores,  Map<AuditCheck, double> thresholds,  List<AuditSuggestion> suggestions,  List<AuditChange> appliedChanges,  DateTime createdAt,  String? jobId,  DateTime? reviewedAt)  $default,) {final _that = this;
switch (_that) {
case _CatalogAudit():
return $default(_that.auditId,_that.product,_that.classifierModel,_that.verdict,_that.reviewStatus,_that.score,_that.scores,_that.thresholds,_that.suggestions,_that.appliedChanges,_that.createdAt,_that.jobId,_that.reviewedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String auditId,  AuditProduct product,  String classifierModel,  AuditVerdict verdict,  AuditReviewStatus reviewStatus,  double score,  Map<AuditCheck, double> scores,  Map<AuditCheck, double> thresholds,  List<AuditSuggestion> suggestions,  List<AuditChange> appliedChanges,  DateTime createdAt,  String? jobId,  DateTime? reviewedAt)?  $default,) {final _that = this;
switch (_that) {
case _CatalogAudit() when $default != null:
return $default(_that.auditId,_that.product,_that.classifierModel,_that.verdict,_that.reviewStatus,_that.score,_that.scores,_that.thresholds,_that.suggestions,_that.appliedChanges,_that.createdAt,_that.jobId,_that.reviewedAt);case _:
  return null;

}
}

}

/// @nodoc


class _CatalogAudit extends CatalogAudit {
  const _CatalogAudit({required this.auditId, required this.product, required this.classifierModel, required this.verdict, required this.reviewStatus, required this.score, required  Map<AuditCheck, double> scores, required  Map<AuditCheck, double> thresholds, required  List<AuditSuggestion> suggestions, required  List<AuditChange> appliedChanges, required this.createdAt, this.jobId, this.reviewedAt}): _scores = scores,_thresholds = thresholds,_suggestions = suggestions,_appliedChanges = appliedChanges,super._();
  

@override final  String auditId;
@override final  AuditProduct product;
@override final  String classifierModel;
@override final  AuditVerdict verdict;
@override final  AuditReviewStatus reviewStatus;
@override final  double score;
 final  Map<AuditCheck, double> _scores;
@override Map<AuditCheck, double> get scores {
  if (_scores is EqualUnmodifiableMapView) return _scores;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_scores);
}

 final  Map<AuditCheck, double> _thresholds;
@override Map<AuditCheck, double> get thresholds {
  if (_thresholds is EqualUnmodifiableMapView) return _thresholds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_thresholds);
}

 final  List<AuditSuggestion> _suggestions;
@override List<AuditSuggestion> get suggestions {
  if (_suggestions is EqualUnmodifiableListView) return _suggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestions);
}

 final  List<AuditChange> _appliedChanges;
@override List<AuditChange> get appliedChanges {
  if (_appliedChanges is EqualUnmodifiableListView) return _appliedChanges;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appliedChanges);
}

@override final  DateTime createdAt;
@override final  String? jobId;
@override final  DateTime? reviewedAt;

/// Create a copy of CatalogAudit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CatalogAuditCopyWith<_CatalogAudit> get copyWith => __$CatalogAuditCopyWithImpl<_CatalogAudit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CatalogAudit&&(identical(other.auditId, auditId) || other.auditId == auditId)&&(identical(other.product, product) || other.product == product)&&(identical(other.classifierModel, classifierModel) || other.classifierModel == classifierModel)&&(identical(other.verdict, verdict) || other.verdict == verdict)&&(identical(other.reviewStatus, reviewStatus) || other.reviewStatus == reviewStatus)&&(identical(other.score, score) || other.score == score)&&const DeepCollectionEquality().equals(other.scores, _scores)&&const DeepCollectionEquality().equals(other.thresholds, _thresholds)&&const DeepCollectionEquality().equals(other.suggestions, _suggestions)&&const DeepCollectionEquality().equals(other.appliedChanges, _appliedChanges)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,auditId,product,classifierModel,verdict,reviewStatus,score,const DeepCollectionEquality().hash(_scores),const DeepCollectionEquality().hash(_thresholds),const DeepCollectionEquality().hash(_suggestions),const DeepCollectionEquality().hash(_appliedChanges),createdAt,jobId,reviewedAt);
}

@override
String toString() {
    return 'CatalogAudit(auditId: $auditId, product: $product, classifierModel: $classifierModel, verdict: $verdict, reviewStatus: $reviewStatus, score: $score, scores: $scores, thresholds: $thresholds, suggestions: $suggestions, appliedChanges: $appliedChanges, createdAt: $createdAt, jobId: $jobId, reviewedAt: $reviewedAt)';
}


}

/// @nodoc
abstract mixin class _$CatalogAuditCopyWith<$Res> implements $CatalogAuditCopyWith<$Res> {
  factory _$CatalogAuditCopyWith(_CatalogAudit value, $Res Function(_CatalogAudit) _then) = __$CatalogAuditCopyWithImpl;
@override @useResult
$Res call({
 String auditId, AuditProduct product, String classifierModel, AuditVerdict verdict, AuditReviewStatus reviewStatus, double score, Map<AuditCheck, double> scores, Map<AuditCheck, double> thresholds, List<AuditSuggestion> suggestions, List<AuditChange> appliedChanges, DateTime createdAt, String? jobId, DateTime? reviewedAt
});


@override $AuditProductCopyWith<$Res> get product;

}
/// @nodoc
class __$CatalogAuditCopyWithImpl<$Res>
    implements _$CatalogAuditCopyWith<$Res> {
  __$CatalogAuditCopyWithImpl(this._self, this._then);

  final _CatalogAudit _self;
  final $Res Function(_CatalogAudit) _then;

/// Create a copy of CatalogAudit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? auditId = null,Object? product = null,Object? classifierModel = null,Object? verdict = null,Object? reviewStatus = null,Object? score = null,Object? scores = null,Object? thresholds = null,Object? suggestions = null,Object? appliedChanges = null,Object? createdAt = null,Object? jobId = freezed,Object? reviewedAt = freezed,}) {
  return _then(_CatalogAudit(
auditId: null == auditId ? _self.auditId : auditId // ignore: cast_nullable_to_non_nullable
as String,product: null == product ? _self.product : product // ignore: cast_nullable_to_non_nullable
as AuditProduct,classifierModel: null == classifierModel ? _self.classifierModel : classifierModel // ignore: cast_nullable_to_non_nullable
as String,verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as AuditVerdict,reviewStatus: null == reviewStatus ? _self.reviewStatus : reviewStatus // ignore: cast_nullable_to_non_nullable
as AuditReviewStatus,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double,scores: null == scores ? _self._scores : scores // ignore: cast_nullable_to_non_nullable
as Map<AuditCheck, double>,thresholds: null == thresholds ? _self._thresholds : thresholds // ignore: cast_nullable_to_non_nullable
as Map<AuditCheck, double>,suggestions: null == suggestions ? _self._suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<AuditSuggestion>,appliedChanges: null == appliedChanges ? _self._appliedChanges : appliedChanges // ignore: cast_nullable_to_non_nullable
as List<AuditChange>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,jobId: freezed == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of CatalogAudit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuditProductCopyWith<$Res> get product {
  
  return $AuditProductCopyWith<$Res>(_self.product, (value) {
    return _then(_self.copyWith(product: value));
  });
}
}

/// @nodoc
mixin _$AuditPage {

 List<CatalogAudit> get items; int get page; int get totalPages; int get totalElements;
/// Create a copy of AuditPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditPageCopyWith<AuditPage> get copyWith => _$AuditPageCopyWithImpl<AuditPage>(this as AuditPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuditPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.totalElements, _this.totalElements) || other.totalElements == _this.totalElements));
}


@override
int get hashCode {
  final _this = this as AuditPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.totalPages,_this.totalElements);
}

@override
String toString() {
  final _this = this as AuditPage;
  return 'AuditPage(items: ${_this.items}, page: ${_this.page}, totalPages: ${_this.totalPages}, totalElements: ${_this.totalElements})';
}


}

/// @nodoc
abstract mixin class $AuditPageCopyWith<$Res>  {
  factory $AuditPageCopyWith(AuditPage value, $Res Function(AuditPage) _then) = _$AuditPageCopyWithImpl;
@useResult
$Res call({
 List<CatalogAudit> items, int page, int totalPages, int totalElements
});




}
/// @nodoc
class _$AuditPageCopyWithImpl<$Res>
    implements $AuditPageCopyWith<$Res> {
  _$AuditPageCopyWithImpl(this._self, this._then);

  final AuditPage _self;
  final $Res Function(AuditPage) _then;

/// Create a copy of AuditPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? totalPages = null,Object? totalElements = null,}) {
  return _then(AuditPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogAudit>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,totalElements: null == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditPage].
extension AuditPagePatterns on AuditPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditPage value)  $default,){
final _that = this;
switch (_that) {
case _AuditPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditPage value)?  $default,){
final _that = this;
switch (_that) {
case _AuditPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogAudit> items,  int page,  int totalPages,  int totalElements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditPage() when $default != null:
return $default(_that.items,_that.page,_that.totalPages,_that.totalElements);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogAudit> items,  int page,  int totalPages,  int totalElements)  $default,) {final _that = this;
switch (_that) {
case _AuditPage():
return $default(_that.items,_that.page,_that.totalPages,_that.totalElements);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogAudit> items,  int page,  int totalPages,  int totalElements)?  $default,) {final _that = this;
switch (_that) {
case _AuditPage() when $default != null:
return $default(_that.items,_that.page,_that.totalPages,_that.totalElements);case _:
  return null;

}
}

}

/// @nodoc


class _AuditPage extends AuditPage {
  const _AuditPage({required  List<CatalogAudit> items, required this.page, required this.totalPages, required this.totalElements}): _items = items,super._();
  

 final  List<CatalogAudit> _items;
@override List<CatalogAudit> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int totalPages;
@override final  int totalElements;

/// Create a copy of AuditPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditPageCopyWith<_AuditPage> get copyWith => __$AuditPageCopyWithImpl<_AuditPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.totalElements, totalElements) || other.totalElements == totalElements));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,totalPages,totalElements);
}

@override
String toString() {
    return 'AuditPage(items: $items, page: $page, totalPages: $totalPages, totalElements: $totalElements)';
}


}

/// @nodoc
abstract mixin class _$AuditPageCopyWith<$Res> implements $AuditPageCopyWith<$Res> {
  factory _$AuditPageCopyWith(_AuditPage value, $Res Function(_AuditPage) _then) = __$AuditPageCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogAudit> items, int page, int totalPages, int totalElements
});




}
/// @nodoc
class __$AuditPageCopyWithImpl<$Res>
    implements _$AuditPageCopyWith<$Res> {
  __$AuditPageCopyWithImpl(this._self, this._then);

  final _AuditPage _self;
  final $Res Function(_AuditPage) _then;

/// Create a copy of AuditPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? totalPages = null,Object? totalElements = null,}) {
  return _then(_AuditPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogAudit>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,totalElements: null == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$VocabularyValue {

 String get value; int get frequency;
/// Create a copy of VocabularyValue
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VocabularyValueCopyWith<VocabularyValue> get copyWith => _$VocabularyValueCopyWithImpl<VocabularyValue>(this as VocabularyValue, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VocabularyValue;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VocabularyValue&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.frequency, _this.frequency) || other.frequency == _this.frequency));
}


@override
int get hashCode {
  final _this = this as VocabularyValue;
  return Object.hash(runtimeType,_this.value,_this.frequency);
}

@override
String toString() {
  final _this = this as VocabularyValue;
  return 'VocabularyValue(value: ${_this.value}, frequency: ${_this.frequency})';
}


}

/// @nodoc
abstract mixin class $VocabularyValueCopyWith<$Res>  {
  factory $VocabularyValueCopyWith(VocabularyValue value, $Res Function(VocabularyValue) _then) = _$VocabularyValueCopyWithImpl;
@useResult
$Res call({
 String value, int frequency
});




}
/// @nodoc
class _$VocabularyValueCopyWithImpl<$Res>
    implements $VocabularyValueCopyWith<$Res> {
  _$VocabularyValueCopyWithImpl(this._self, this._then);

  final VocabularyValue _self;
  final $Res Function(VocabularyValue) _then;

/// Create a copy of VocabularyValue
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? value = null,Object? frequency = null,}) {
  return _then(VocabularyValue(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [VocabularyValue].
extension VocabularyValuePatterns on VocabularyValue {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VocabularyValue value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VocabularyValue() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VocabularyValue value)  $default,){
final _that = this;
switch (_that) {
case _VocabularyValue():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VocabularyValue value)?  $default,){
final _that = this;
switch (_that) {
case _VocabularyValue() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String value,  int frequency)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VocabularyValue() when $default != null:
return $default(_that.value,_that.frequency);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String value,  int frequency)  $default,) {final _that = this;
switch (_that) {
case _VocabularyValue():
return $default(_that.value,_that.frequency);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String value,  int frequency)?  $default,) {final _that = this;
switch (_that) {
case _VocabularyValue() when $default != null:
return $default(_that.value,_that.frequency);case _:
  return null;

}
}

}

/// @nodoc


class _VocabularyValue implements VocabularyValue {
  const _VocabularyValue({required this.value, required this.frequency});
  

@override final  String value;
@override final  int frequency;

/// Create a copy of VocabularyValue
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VocabularyValueCopyWith<_VocabularyValue> get copyWith => __$VocabularyValueCopyWithImpl<_VocabularyValue>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VocabularyValue&&(identical(other.value, value) || other.value == value)&&(identical(other.frequency, frequency) || other.frequency == frequency));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,frequency);
}

@override
String toString() {
    return 'VocabularyValue(value: $value, frequency: $frequency)';
}


}

/// @nodoc
abstract mixin class _$VocabularyValueCopyWith<$Res> implements $VocabularyValueCopyWith<$Res> {
  factory _$VocabularyValueCopyWith(_VocabularyValue value, $Res Function(_VocabularyValue) _then) = __$VocabularyValueCopyWithImpl;
@override @useResult
$Res call({
 String value, int frequency
});




}
/// @nodoc
class __$VocabularyValueCopyWithImpl<$Res>
    implements _$VocabularyValueCopyWith<$Res> {
  __$VocabularyValueCopyWithImpl(this._self, this._then);

  final _VocabularyValue _self;
  final $Res Function(_VocabularyValue) _then;

/// Create a copy of VocabularyValue
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? value = null,Object? frequency = null,}) {
  return _then(_VocabularyValue(
value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as String,frequency: null == frequency ? _self.frequency : frequency // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$BulkRetirePreview {

 double get maxScore; int get audits;
/// Create a copy of BulkRetirePreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BulkRetirePreviewCopyWith<BulkRetirePreview> get copyWith => _$BulkRetirePreviewCopyWithImpl<BulkRetirePreview>(this as BulkRetirePreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BulkRetirePreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BulkRetirePreview&&(identical(other.maxScore, _this.maxScore) || other.maxScore == _this.maxScore)&&(identical(other.audits, _this.audits) || other.audits == _this.audits));
}


@override
int get hashCode {
  final _this = this as BulkRetirePreview;
  return Object.hash(runtimeType,_this.maxScore,_this.audits);
}

@override
String toString() {
  final _this = this as BulkRetirePreview;
  return 'BulkRetirePreview(maxScore: ${_this.maxScore}, audits: ${_this.audits})';
}


}

/// @nodoc
abstract mixin class $BulkRetirePreviewCopyWith<$Res>  {
  factory $BulkRetirePreviewCopyWith(BulkRetirePreview value, $Res Function(BulkRetirePreview) _then) = _$BulkRetirePreviewCopyWithImpl;
@useResult
$Res call({
 double maxScore, int audits
});




}
/// @nodoc
class _$BulkRetirePreviewCopyWithImpl<$Res>
    implements $BulkRetirePreviewCopyWith<$Res> {
  _$BulkRetirePreviewCopyWithImpl(this._self, this._then);

  final BulkRetirePreview _self;
  final $Res Function(BulkRetirePreview) _then;

/// Create a copy of BulkRetirePreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxScore = null,Object? audits = null,}) {
  return _then(BulkRetirePreview(
maxScore: null == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as double,audits: null == audits ? _self.audits : audits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BulkRetirePreview].
extension BulkRetirePreviewPatterns on BulkRetirePreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BulkRetirePreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BulkRetirePreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BulkRetirePreview value)  $default,){
final _that = this;
switch (_that) {
case _BulkRetirePreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BulkRetirePreview value)?  $default,){
final _that = this;
switch (_that) {
case _BulkRetirePreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double maxScore,  int audits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BulkRetirePreview() when $default != null:
return $default(_that.maxScore,_that.audits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double maxScore,  int audits)  $default,) {final _that = this;
switch (_that) {
case _BulkRetirePreview():
return $default(_that.maxScore,_that.audits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double maxScore,  int audits)?  $default,) {final _that = this;
switch (_that) {
case _BulkRetirePreview() when $default != null:
return $default(_that.maxScore,_that.audits);case _:
  return null;

}
}

}

/// @nodoc


class _BulkRetirePreview implements BulkRetirePreview {
  const _BulkRetirePreview({required this.maxScore, required this.audits});
  

@override final  double maxScore;
@override final  int audits;

/// Create a copy of BulkRetirePreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BulkRetirePreviewCopyWith<_BulkRetirePreview> get copyWith => __$BulkRetirePreviewCopyWithImpl<_BulkRetirePreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BulkRetirePreview&&(identical(other.maxScore, maxScore) || other.maxScore == maxScore)&&(identical(other.audits, audits) || other.audits == audits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,maxScore,audits);
}

@override
String toString() {
    return 'BulkRetirePreview(maxScore: $maxScore, audits: $audits)';
}


}

/// @nodoc
abstract mixin class _$BulkRetirePreviewCopyWith<$Res> implements $BulkRetirePreviewCopyWith<$Res> {
  factory _$BulkRetirePreviewCopyWith(_BulkRetirePreview value, $Res Function(_BulkRetirePreview) _then) = __$BulkRetirePreviewCopyWithImpl;
@override @useResult
$Res call({
 double maxScore, int audits
});




}
/// @nodoc
class __$BulkRetirePreviewCopyWithImpl<$Res>
    implements _$BulkRetirePreviewCopyWith<$Res> {
  __$BulkRetirePreviewCopyWithImpl(this._self, this._then);

  final _BulkRetirePreview _self;
  final $Res Function(_BulkRetirePreview) _then;

/// Create a copy of BulkRetirePreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxScore = null,Object? audits = null,}) {
  return _then(_BulkRetirePreview(
maxScore: null == maxScore ? _self.maxScore : maxScore // ignore: cast_nullable_to_non_nullable
as double,audits: null == audits ? _self.audits : audits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$BulkPreview {

 double get minConfidence; int get audits; int get changes;
/// Create a copy of BulkPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BulkPreviewCopyWith<BulkPreview> get copyWith => _$BulkPreviewCopyWithImpl<BulkPreview>(this as BulkPreview, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BulkPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BulkPreview&&(identical(other.minConfidence, _this.minConfidence) || other.minConfidence == _this.minConfidence)&&(identical(other.audits, _this.audits) || other.audits == _this.audits)&&(identical(other.changes, _this.changes) || other.changes == _this.changes));
}


@override
int get hashCode {
  final _this = this as BulkPreview;
  return Object.hash(runtimeType,_this.minConfidence,_this.audits,_this.changes);
}

@override
String toString() {
  final _this = this as BulkPreview;
  return 'BulkPreview(minConfidence: ${_this.minConfidence}, audits: ${_this.audits}, changes: ${_this.changes})';
}


}

/// @nodoc
abstract mixin class $BulkPreviewCopyWith<$Res>  {
  factory $BulkPreviewCopyWith(BulkPreview value, $Res Function(BulkPreview) _then) = _$BulkPreviewCopyWithImpl;
@useResult
$Res call({
 double minConfidence, int audits, int changes
});




}
/// @nodoc
class _$BulkPreviewCopyWithImpl<$Res>
    implements $BulkPreviewCopyWith<$Res> {
  _$BulkPreviewCopyWithImpl(this._self, this._then);

  final BulkPreview _self;
  final $Res Function(BulkPreview) _then;

/// Create a copy of BulkPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minConfidence = null,Object? audits = null,Object? changes = null,}) {
  return _then(BulkPreview(
minConfidence: null == minConfidence ? _self.minConfidence : minConfidence // ignore: cast_nullable_to_non_nullable
as double,audits: null == audits ? _self.audits : audits // ignore: cast_nullable_to_non_nullable
as int,changes: null == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [BulkPreview].
extension BulkPreviewPatterns on BulkPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BulkPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BulkPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BulkPreview value)  $default,){
final _that = this;
switch (_that) {
case _BulkPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BulkPreview value)?  $default,){
final _that = this;
switch (_that) {
case _BulkPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double minConfidence,  int audits,  int changes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BulkPreview() when $default != null:
return $default(_that.minConfidence,_that.audits,_that.changes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double minConfidence,  int audits,  int changes)  $default,) {final _that = this;
switch (_that) {
case _BulkPreview():
return $default(_that.minConfidence,_that.audits,_that.changes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double minConfidence,  int audits,  int changes)?  $default,) {final _that = this;
switch (_that) {
case _BulkPreview() when $default != null:
return $default(_that.minConfidence,_that.audits,_that.changes);case _:
  return null;

}
}

}

/// @nodoc


class _BulkPreview implements BulkPreview {
  const _BulkPreview({required this.minConfidence, required this.audits, required this.changes});
  

@override final  double minConfidence;
@override final  int audits;
@override final  int changes;

/// Create a copy of BulkPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BulkPreviewCopyWith<_BulkPreview> get copyWith => __$BulkPreviewCopyWithImpl<_BulkPreview>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BulkPreview&&(identical(other.minConfidence, minConfidence) || other.minConfidence == minConfidence)&&(identical(other.audits, audits) || other.audits == audits)&&(identical(other.changes, changes) || other.changes == changes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,minConfidence,audits,changes);
}

@override
String toString() {
    return 'BulkPreview(minConfidence: $minConfidence, audits: $audits, changes: $changes)';
}


}

/// @nodoc
abstract mixin class _$BulkPreviewCopyWith<$Res> implements $BulkPreviewCopyWith<$Res> {
  factory _$BulkPreviewCopyWith(_BulkPreview value, $Res Function(_BulkPreview) _then) = __$BulkPreviewCopyWithImpl;
@override @useResult
$Res call({
 double minConfidence, int audits, int changes
});




}
/// @nodoc
class __$BulkPreviewCopyWithImpl<$Res>
    implements _$BulkPreviewCopyWith<$Res> {
  __$BulkPreviewCopyWithImpl(this._self, this._then);

  final _BulkPreview _self;
  final $Res Function(_BulkPreview) _then;

/// Create a copy of BulkPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minConfidence = null,Object? audits = null,Object? changes = null,}) {
  return _then(_BulkPreview(
minConfidence: null == minConfidence ? _self.minConfidence : minConfidence // ignore: cast_nullable_to_non_nullable
as double,audits: null == audits ? _self.audits : audits // ignore: cast_nullable_to_non_nullable
as int,changes: null == changes ? _self.changes : changes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
