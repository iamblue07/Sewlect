// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ModelChoice {

 ModelRole get role; String get activeModel; bool get selectable; List<String> get allowedModels;
/// Create a copy of ModelChoice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ModelChoiceCopyWith<ModelChoice> get copyWith => _$ModelChoiceCopyWithImpl<ModelChoice>(this as ModelChoice, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ModelChoice;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ModelChoice&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.activeModel, _this.activeModel) || other.activeModel == _this.activeModel)&&(identical(other.selectable, _this.selectable) || other.selectable == _this.selectable)&&const DeepCollectionEquality().equals(other.allowedModels, _this.allowedModels));
}


@override
int get hashCode {
  final _this = this as ModelChoice;
  return Object.hash(runtimeType,_this.role,_this.activeModel,_this.selectable,const DeepCollectionEquality().hash(_this.allowedModels));
}

@override
String toString() {
  final _this = this as ModelChoice;
  return 'ModelChoice(role: ${_this.role}, activeModel: ${_this.activeModel}, selectable: ${_this.selectable}, allowedModels: ${_this.allowedModels})';
}


}

/// @nodoc
abstract mixin class $ModelChoiceCopyWith<$Res>  {
  factory $ModelChoiceCopyWith(ModelChoice value, $Res Function(ModelChoice) _then) = _$ModelChoiceCopyWithImpl;
@useResult
$Res call({
 ModelRole role, String activeModel, bool selectable, List<String> allowedModels
});




}
/// @nodoc
class _$ModelChoiceCopyWithImpl<$Res>
    implements $ModelChoiceCopyWith<$Res> {
  _$ModelChoiceCopyWithImpl(this._self, this._then);

  final ModelChoice _self;
  final $Res Function(ModelChoice) _then;

/// Create a copy of ModelChoice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? activeModel = null,Object? selectable = null,Object? allowedModels = null,}) {
  return _then(ModelChoice(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ModelRole,activeModel: null == activeModel ? _self.activeModel : activeModel // ignore: cast_nullable_to_non_nullable
as String,selectable: null == selectable ? _self.selectable : selectable // ignore: cast_nullable_to_non_nullable
as bool,allowedModels: null == allowedModels ? _self.allowedModels : allowedModels // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ModelChoice].
extension ModelChoicePatterns on ModelChoice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ModelChoice value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ModelChoice() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ModelChoice value)  $default,){
final _that = this;
switch (_that) {
case _ModelChoice():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ModelChoice value)?  $default,){
final _that = this;
switch (_that) {
case _ModelChoice() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ModelRole role,  String activeModel,  bool selectable,  List<String> allowedModels)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ModelChoice() when $default != null:
return $default(_that.role,_that.activeModel,_that.selectable,_that.allowedModels);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ModelRole role,  String activeModel,  bool selectable,  List<String> allowedModels)  $default,) {final _that = this;
switch (_that) {
case _ModelChoice():
return $default(_that.role,_that.activeModel,_that.selectable,_that.allowedModels);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ModelRole role,  String activeModel,  bool selectable,  List<String> allowedModels)?  $default,) {final _that = this;
switch (_that) {
case _ModelChoice() when $default != null:
return $default(_that.role,_that.activeModel,_that.selectable,_that.allowedModels);case _:
  return null;

}
}

}

/// @nodoc


class _ModelChoice implements ModelChoice {
  const _ModelChoice({required this.role, required this.activeModel, required this.selectable, required  List<String> allowedModels}): _allowedModels = allowedModels;
  

@override final  ModelRole role;
@override final  String activeModel;
@override final  bool selectable;
 final  List<String> _allowedModels;
@override List<String> get allowedModels {
  if (_allowedModels is EqualUnmodifiableListView) return _allowedModels;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_allowedModels);
}


/// Create a copy of ModelChoice
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ModelChoiceCopyWith<_ModelChoice> get copyWith => __$ModelChoiceCopyWithImpl<_ModelChoice>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ModelChoice&&(identical(other.role, role) || other.role == role)&&(identical(other.activeModel, activeModel) || other.activeModel == activeModel)&&(identical(other.selectable, selectable) || other.selectable == selectable)&&const DeepCollectionEquality().equals(other.allowedModels, _allowedModels));
}


@override
int get hashCode {
    return Object.hash(runtimeType,role,activeModel,selectable,const DeepCollectionEquality().hash(_allowedModels));
}

@override
String toString() {
    return 'ModelChoice(role: $role, activeModel: $activeModel, selectable: $selectable, allowedModels: $allowedModels)';
}


}

/// @nodoc
abstract mixin class _$ModelChoiceCopyWith<$Res> implements $ModelChoiceCopyWith<$Res> {
  factory _$ModelChoiceCopyWith(_ModelChoice value, $Res Function(_ModelChoice) _then) = __$ModelChoiceCopyWithImpl;
@override @useResult
$Res call({
 ModelRole role, String activeModel, bool selectable, List<String> allowedModels
});




}
/// @nodoc
class __$ModelChoiceCopyWithImpl<$Res>
    implements _$ModelChoiceCopyWith<$Res> {
  __$ModelChoiceCopyWithImpl(this._self, this._then);

  final _ModelChoice _self;
  final $Res Function(_ModelChoice) _then;

/// Create a copy of ModelChoice
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? activeModel = null,Object? selectable = null,Object? allowedModels = null,}) {
  return _then(_ModelChoice(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as ModelRole,activeModel: null == activeModel ? _self.activeModel : activeModel // ignore: cast_nullable_to_non_nullable
as String,selectable: null == selectable ? _self.selectable : selectable // ignore: cast_nullable_to_non_nullable
as bool,allowedModels: null == allowedModels ? _self._allowedModels : allowedModels // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

/// @nodoc
mixin _$EmbeddingShadow {

 bool get previousActive; int get filled; int get total; bool get indexReady; bool get complete; String? get model;
/// Create a copy of EmbeddingShadow
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EmbeddingShadowCopyWith<EmbeddingShadow> get copyWith => _$EmbeddingShadowCopyWithImpl<EmbeddingShadow>(this as EmbeddingShadow, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as EmbeddingShadow;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EmbeddingShadow&&(identical(other.previousActive, _this.previousActive) || other.previousActive == _this.previousActive)&&(identical(other.filled, _this.filled) || other.filled == _this.filled)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.indexReady, _this.indexReady) || other.indexReady == _this.indexReady)&&(identical(other.complete, _this.complete) || other.complete == _this.complete)&&(identical(other.model, _this.model) || other.model == _this.model));
}


@override
int get hashCode {
  final _this = this as EmbeddingShadow;
  return Object.hash(runtimeType,_this.previousActive,_this.filled,_this.total,_this.indexReady,_this.complete,_this.model);
}

@override
String toString() {
  final _this = this as EmbeddingShadow;
  return 'EmbeddingShadow(previousActive: ${_this.previousActive}, filled: ${_this.filled}, total: ${_this.total}, indexReady: ${_this.indexReady}, complete: ${_this.complete}, model: ${_this.model})';
}


}

/// @nodoc
abstract mixin class $EmbeddingShadowCopyWith<$Res>  {
  factory $EmbeddingShadowCopyWith(EmbeddingShadow value, $Res Function(EmbeddingShadow) _then) = _$EmbeddingShadowCopyWithImpl;
@useResult
$Res call({
 bool previousActive, int filled, int total, bool indexReady, bool complete, String? model
});




}
/// @nodoc
class _$EmbeddingShadowCopyWithImpl<$Res>
    implements $EmbeddingShadowCopyWith<$Res> {
  _$EmbeddingShadowCopyWithImpl(this._self, this._then);

  final EmbeddingShadow _self;
  final $Res Function(EmbeddingShadow) _then;

/// Create a copy of EmbeddingShadow
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? previousActive = null,Object? filled = null,Object? total = null,Object? indexReady = null,Object? complete = null,Object? model = freezed,}) {
  return _then(EmbeddingShadow(
previousActive: null == previousActive ? _self.previousActive : previousActive // ignore: cast_nullable_to_non_nullable
as bool,filled: null == filled ? _self.filled : filled // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,indexReady: null == indexReady ? _self.indexReady : indexReady // ignore: cast_nullable_to_non_nullable
as bool,complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as bool,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [EmbeddingShadow].
extension EmbeddingShadowPatterns on EmbeddingShadow {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EmbeddingShadow value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EmbeddingShadow() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EmbeddingShadow value)  $default,){
final _that = this;
switch (_that) {
case _EmbeddingShadow():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EmbeddingShadow value)?  $default,){
final _that = this;
switch (_that) {
case _EmbeddingShadow() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool previousActive,  int filled,  int total,  bool indexReady,  bool complete,  String? model)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EmbeddingShadow() when $default != null:
return $default(_that.previousActive,_that.filled,_that.total,_that.indexReady,_that.complete,_that.model);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool previousActive,  int filled,  int total,  bool indexReady,  bool complete,  String? model)  $default,) {final _that = this;
switch (_that) {
case _EmbeddingShadow():
return $default(_that.previousActive,_that.filled,_that.total,_that.indexReady,_that.complete,_that.model);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool previousActive,  int filled,  int total,  bool indexReady,  bool complete,  String? model)?  $default,) {final _that = this;
switch (_that) {
case _EmbeddingShadow() when $default != null:
return $default(_that.previousActive,_that.filled,_that.total,_that.indexReady,_that.complete,_that.model);case _:
  return null;

}
}

}

/// @nodoc


class _EmbeddingShadow extends EmbeddingShadow {
  const _EmbeddingShadow({required this.previousActive, required this.filled, required this.total, required this.indexReady, required this.complete, this.model}): super._();
  

@override final  bool previousActive;
@override final  int filled;
@override final  int total;
@override final  bool indexReady;
@override final  bool complete;
@override final  String? model;

/// Create a copy of EmbeddingShadow
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EmbeddingShadowCopyWith<_EmbeddingShadow> get copyWith => __$EmbeddingShadowCopyWithImpl<_EmbeddingShadow>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EmbeddingShadow&&(identical(other.previousActive, previousActive) || other.previousActive == previousActive)&&(identical(other.filled, filled) || other.filled == filled)&&(identical(other.total, total) || other.total == total)&&(identical(other.indexReady, indexReady) || other.indexReady == indexReady)&&(identical(other.complete, complete) || other.complete == complete)&&(identical(other.model, model) || other.model == model));
}


@override
int get hashCode {
    return Object.hash(runtimeType,previousActive,filled,total,indexReady,complete,model);
}

@override
String toString() {
    return 'EmbeddingShadow(previousActive: $previousActive, filled: $filled, total: $total, indexReady: $indexReady, complete: $complete, model: $model)';
}


}

/// @nodoc
abstract mixin class _$EmbeddingShadowCopyWith<$Res> implements $EmbeddingShadowCopyWith<$Res> {
  factory _$EmbeddingShadowCopyWith(_EmbeddingShadow value, $Res Function(_EmbeddingShadow) _then) = __$EmbeddingShadowCopyWithImpl;
@override @useResult
$Res call({
 bool previousActive, int filled, int total, bool indexReady, bool complete, String? model
});




}
/// @nodoc
class __$EmbeddingShadowCopyWithImpl<$Res>
    implements _$EmbeddingShadowCopyWith<$Res> {
  __$EmbeddingShadowCopyWithImpl(this._self, this._then);

  final _EmbeddingShadow _self;
  final $Res Function(_EmbeddingShadow) _then;

/// Create a copy of EmbeddingShadow
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? previousActive = null,Object? filled = null,Object? total = null,Object? indexReady = null,Object? complete = null,Object? model = freezed,}) {
  return _then(_EmbeddingShadow(
previousActive: null == previousActive ? _self.previousActive : previousActive // ignore: cast_nullable_to_non_nullable
as bool,filled: null == filled ? _self.filled : filled // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,indexReady: null == indexReady ? _self.indexReady : indexReady // ignore: cast_nullable_to_non_nullable
as bool,complete: null == complete ? _self.complete : complete // ignore: cast_nullable_to_non_nullable
as bool,model: freezed == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$AdminModels {

 List<ModelChoice> get roles; String get guardModel; EmbeddingShadow get shadow;
/// Create a copy of AdminModels
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminModelsCopyWith<AdminModels> get copyWith => _$AdminModelsCopyWithImpl<AdminModels>(this as AdminModels, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminModels;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminModels&&const DeepCollectionEquality().equals(other.roles, _this.roles)&&(identical(other.guardModel, _this.guardModel) || other.guardModel == _this.guardModel)&&(identical(other.shadow, _this.shadow) || other.shadow == _this.shadow));
}


@override
int get hashCode {
  final _this = this as AdminModels;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.roles),_this.guardModel,_this.shadow);
}

@override
String toString() {
  final _this = this as AdminModels;
  return 'AdminModels(roles: ${_this.roles}, guardModel: ${_this.guardModel}, shadow: ${_this.shadow})';
}


}

/// @nodoc
abstract mixin class $AdminModelsCopyWith<$Res>  {
  factory $AdminModelsCopyWith(AdminModels value, $Res Function(AdminModels) _then) = _$AdminModelsCopyWithImpl;
@useResult
$Res call({
 List<ModelChoice> roles, String guardModel, EmbeddingShadow shadow
});


$EmbeddingShadowCopyWith<$Res> get shadow;

}
/// @nodoc
class _$AdminModelsCopyWithImpl<$Res>
    implements $AdminModelsCopyWith<$Res> {
  _$AdminModelsCopyWithImpl(this._self, this._then);

  final AdminModels _self;
  final $Res Function(AdminModels) _then;

/// Create a copy of AdminModels
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? roles = null,Object? guardModel = null,Object? shadow = null,}) {
  return _then(AdminModels(
roles: null == roles ? _self.roles : roles // ignore: cast_nullable_to_non_nullable
as List<ModelChoice>,guardModel: null == guardModel ? _self.guardModel : guardModel // ignore: cast_nullable_to_non_nullable
as String,shadow: null == shadow ? _self.shadow : shadow // ignore: cast_nullable_to_non_nullable
as EmbeddingShadow,
  ));
}
/// Create a copy of AdminModels
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmbeddingShadowCopyWith<$Res> get shadow {
  
  return $EmbeddingShadowCopyWith<$Res>(_self.shadow, (value) {
    return _then(_self.copyWith(shadow: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminModels].
extension AdminModelsPatterns on AdminModels {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminModels value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminModels() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminModels value)  $default,){
final _that = this;
switch (_that) {
case _AdminModels():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminModels value)?  $default,){
final _that = this;
switch (_that) {
case _AdminModels() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ModelChoice> roles,  String guardModel,  EmbeddingShadow shadow)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminModels() when $default != null:
return $default(_that.roles,_that.guardModel,_that.shadow);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ModelChoice> roles,  String guardModel,  EmbeddingShadow shadow)  $default,) {final _that = this;
switch (_that) {
case _AdminModels():
return $default(_that.roles,_that.guardModel,_that.shadow);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ModelChoice> roles,  String guardModel,  EmbeddingShadow shadow)?  $default,) {final _that = this;
switch (_that) {
case _AdminModels() when $default != null:
return $default(_that.roles,_that.guardModel,_that.shadow);case _:
  return null;

}
}

}

/// @nodoc


class _AdminModels extends AdminModels {
  const _AdminModels({required  List<ModelChoice> roles, required this.guardModel, required this.shadow}): _roles = roles,super._();
  

 final  List<ModelChoice> _roles;
@override List<ModelChoice> get roles {
  if (_roles is EqualUnmodifiableListView) return _roles;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_roles);
}

@override final  String guardModel;
@override final  EmbeddingShadow shadow;

/// Create a copy of AdminModels
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminModelsCopyWith<_AdminModels> get copyWith => __$AdminModelsCopyWithImpl<_AdminModels>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminModels&&const DeepCollectionEquality().equals(other.roles, _roles)&&(identical(other.guardModel, guardModel) || other.guardModel == guardModel)&&(identical(other.shadow, shadow) || other.shadow == shadow));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_roles),guardModel,shadow);
}

@override
String toString() {
    return 'AdminModels(roles: $roles, guardModel: $guardModel, shadow: $shadow)';
}


}

/// @nodoc
abstract mixin class _$AdminModelsCopyWith<$Res> implements $AdminModelsCopyWith<$Res> {
  factory _$AdminModelsCopyWith(_AdminModels value, $Res Function(_AdminModels) _then) = __$AdminModelsCopyWithImpl;
@override @useResult
$Res call({
 List<ModelChoice> roles, String guardModel, EmbeddingShadow shadow
});


@override $EmbeddingShadowCopyWith<$Res> get shadow;

}
/// @nodoc
class __$AdminModelsCopyWithImpl<$Res>
    implements _$AdminModelsCopyWith<$Res> {
  __$AdminModelsCopyWithImpl(this._self, this._then);

  final _AdminModels _self;
  final $Res Function(_AdminModels) _then;

/// Create a copy of AdminModels
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? roles = null,Object? guardModel = null,Object? shadow = null,}) {
  return _then(_AdminModels(
roles: null == roles ? _self._roles : roles // ignore: cast_nullable_to_non_nullable
as List<ModelChoice>,guardModel: null == guardModel ? _self.guardModel : guardModel // ignore: cast_nullable_to_non_nullable
as String,shadow: null == shadow ? _self.shadow : shadow // ignore: cast_nullable_to_non_nullable
as EmbeddingShadow,
  ));
}

/// Create a copy of AdminModels
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EmbeddingShadowCopyWith<$Res> get shadow {
  
  return $EmbeddingShadowCopyWith<$Res>(_self.shadow, (value) {
    return _then(_self.copyWith(shadow: value));
  });
}
}

// dart format on
