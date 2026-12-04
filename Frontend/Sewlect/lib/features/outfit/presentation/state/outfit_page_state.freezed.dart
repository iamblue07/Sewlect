// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit_page_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutfitPageState {

 Outfit get outfit; List<Rail>? get rails; AppFailure? get railsFailure; Set<GarmentRole> get loadingMore; Set<GarmentRole> get expanded; bool get editing; GarmentRole? get menuRole; Map<GarmentRole, RailRefinement> get refinements;
/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitPageStateCopyWith<OutfitPageState> get copyWith => _$OutfitPageStateCopyWithImpl<OutfitPageState>(this as OutfitPageState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutfitPageState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitPageState&&(identical(other.outfit, _this.outfit) || other.outfit == _this.outfit)&&const DeepCollectionEquality().equals(other.rails, _this.rails)&&(identical(other.railsFailure, _this.railsFailure) || other.railsFailure == _this.railsFailure)&&const DeepCollectionEquality().equals(other.loadingMore, _this.loadingMore)&&const DeepCollectionEquality().equals(other.expanded, _this.expanded)&&(identical(other.editing, _this.editing) || other.editing == _this.editing)&&(identical(other.menuRole, _this.menuRole) || other.menuRole == _this.menuRole)&&const DeepCollectionEquality().equals(other.refinements, _this.refinements));
}


@override
int get hashCode {
  final _this = this as OutfitPageState;
  return Object.hash(runtimeType,_this.outfit,const DeepCollectionEquality().hash(_this.rails),_this.railsFailure,const DeepCollectionEquality().hash(_this.loadingMore),const DeepCollectionEquality().hash(_this.expanded),_this.editing,_this.menuRole,const DeepCollectionEquality().hash(_this.refinements));
}

@override
String toString() {
  final _this = this as OutfitPageState;
  return 'OutfitPageState(outfit: ${_this.outfit}, rails: ${_this.rails}, railsFailure: ${_this.railsFailure}, loadingMore: ${_this.loadingMore}, expanded: ${_this.expanded}, editing: ${_this.editing}, menuRole: ${_this.menuRole}, refinements: ${_this.refinements})';
}


}

/// @nodoc
abstract mixin class $OutfitPageStateCopyWith<$Res>  {
  factory $OutfitPageStateCopyWith(OutfitPageState value, $Res Function(OutfitPageState) _then) = _$OutfitPageStateCopyWithImpl;
@useResult
$Res call({
 Outfit outfit, List<Rail>? rails, AppFailure? railsFailure, Set<GarmentRole> loadingMore, Set<GarmentRole> expanded, bool editing, GarmentRole? menuRole, Map<GarmentRole, RailRefinement> refinements
});


$OutfitCopyWith<$Res> get outfit;$AppFailureCopyWith<$Res>? get railsFailure;

}
/// @nodoc
class _$OutfitPageStateCopyWithImpl<$Res>
    implements $OutfitPageStateCopyWith<$Res> {
  _$OutfitPageStateCopyWithImpl(this._self, this._then);

  final OutfitPageState _self;
  final $Res Function(OutfitPageState) _then;

/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfit = null,Object? rails = freezed,Object? railsFailure = freezed,Object? loadingMore = null,Object? expanded = null,Object? editing = null,Object? menuRole = freezed,Object? refinements = null,}) {
  return _then(OutfitPageState(
outfit: null == outfit ? _self.outfit : outfit // ignore: cast_nullable_to_non_nullable
as Outfit,rails: freezed == rails ? _self.rails : rails // ignore: cast_nullable_to_non_nullable
as List<Rail>?,railsFailure: freezed == railsFailure ? _self.railsFailure : railsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as Set<GarmentRole>,expanded: null == expanded ? _self.expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<GarmentRole>,editing: null == editing ? _self.editing : editing // ignore: cast_nullable_to_non_nullable
as bool,menuRole: freezed == menuRole ? _self.menuRole : menuRole // ignore: cast_nullable_to_non_nullable
as GarmentRole?,refinements: null == refinements ? _self.refinements : refinements // ignore: cast_nullable_to_non_nullable
as Map<GarmentRole, RailRefinement>,
  ));
}
/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitCopyWith<$Res> get outfit {
  
  return $OutfitCopyWith<$Res>(_self.outfit, (value) {
    return _then(_self.copyWith(outfit: value));
  });
}/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get railsFailure {
    if (_self.railsFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.railsFailure!, (value) {
    return _then(_self.copyWith(railsFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [OutfitPageState].
extension OutfitPageStatePatterns on OutfitPageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitPageState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitPageState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitPageState value)  $default,){
final _that = this;
switch (_that) {
case _OutfitPageState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitPageState value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitPageState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Outfit outfit,  List<Rail>? rails,  AppFailure? railsFailure,  Set<GarmentRole> loadingMore,  Set<GarmentRole> expanded,  bool editing,  GarmentRole? menuRole,  Map<GarmentRole, RailRefinement> refinements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitPageState() when $default != null:
return $default(_that.outfit,_that.rails,_that.railsFailure,_that.loadingMore,_that.expanded,_that.editing,_that.menuRole,_that.refinements);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Outfit outfit,  List<Rail>? rails,  AppFailure? railsFailure,  Set<GarmentRole> loadingMore,  Set<GarmentRole> expanded,  bool editing,  GarmentRole? menuRole,  Map<GarmentRole, RailRefinement> refinements)  $default,) {final _that = this;
switch (_that) {
case _OutfitPageState():
return $default(_that.outfit,_that.rails,_that.railsFailure,_that.loadingMore,_that.expanded,_that.editing,_that.menuRole,_that.refinements);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Outfit outfit,  List<Rail>? rails,  AppFailure? railsFailure,  Set<GarmentRole> loadingMore,  Set<GarmentRole> expanded,  bool editing,  GarmentRole? menuRole,  Map<GarmentRole, RailRefinement> refinements)?  $default,) {final _that = this;
switch (_that) {
case _OutfitPageState() when $default != null:
return $default(_that.outfit,_that.rails,_that.railsFailure,_that.loadingMore,_that.expanded,_that.editing,_that.menuRole,_that.refinements);case _:
  return null;

}
}

}

/// @nodoc


class _OutfitPageState extends OutfitPageState {
  const _OutfitPageState({required this.outfit,  List<Rail>? rails, this.railsFailure,  Set<GarmentRole> loadingMore = const <GarmentRole>{},  Set<GarmentRole> expanded = const <GarmentRole>{}, this.editing = false, this.menuRole,  Map<GarmentRole, RailRefinement> refinements = const <GarmentRole, RailRefinement>{}}): _rails = rails,_loadingMore = loadingMore,_expanded = expanded,_refinements = refinements,super._();
  

@override final  Outfit outfit;
 final  List<Rail>? _rails;
@override List<Rail>? get rails {
  final value = _rails;
  if (value == null) return null;
  if (_rails is EqualUnmodifiableListView) return _rails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

@override final  AppFailure? railsFailure;
 final  Set<GarmentRole> _loadingMore;
@override@JsonKey() Set<GarmentRole> get loadingMore {
  if (_loadingMore is EqualUnmodifiableSetView) return _loadingMore;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_loadingMore);
}

 final  Set<GarmentRole> _expanded;
@override@JsonKey() Set<GarmentRole> get expanded {
  if (_expanded is EqualUnmodifiableSetView) return _expanded;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_expanded);
}

@override@JsonKey() final  bool editing;
@override final  GarmentRole? menuRole;
 final  Map<GarmentRole, RailRefinement> _refinements;
@override@JsonKey() Map<GarmentRole, RailRefinement> get refinements {
  if (_refinements is EqualUnmodifiableMapView) return _refinements;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_refinements);
}


/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitPageStateCopyWith<_OutfitPageState> get copyWith => __$OutfitPageStateCopyWithImpl<_OutfitPageState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitPageState&&(identical(other.outfit, outfit) || other.outfit == outfit)&&const DeepCollectionEquality().equals(other.rails, _rails)&&(identical(other.railsFailure, railsFailure) || other.railsFailure == railsFailure)&&const DeepCollectionEquality().equals(other.loadingMore, _loadingMore)&&const DeepCollectionEquality().equals(other.expanded, _expanded)&&(identical(other.editing, editing) || other.editing == editing)&&(identical(other.menuRole, menuRole) || other.menuRole == menuRole)&&const DeepCollectionEquality().equals(other.refinements, _refinements));
}


@override
int get hashCode {
    return Object.hash(runtimeType,outfit,const DeepCollectionEquality().hash(_rails),railsFailure,const DeepCollectionEquality().hash(_loadingMore),const DeepCollectionEquality().hash(_expanded),editing,menuRole,const DeepCollectionEquality().hash(_refinements));
}

@override
String toString() {
    return 'OutfitPageState(outfit: $outfit, rails: $rails, railsFailure: $railsFailure, loadingMore: $loadingMore, expanded: $expanded, editing: $editing, menuRole: $menuRole, refinements: $refinements)';
}


}

/// @nodoc
abstract mixin class _$OutfitPageStateCopyWith<$Res> implements $OutfitPageStateCopyWith<$Res> {
  factory _$OutfitPageStateCopyWith(_OutfitPageState value, $Res Function(_OutfitPageState) _then) = __$OutfitPageStateCopyWithImpl;
@override @useResult
$Res call({
 Outfit outfit, List<Rail>? rails, AppFailure? railsFailure, Set<GarmentRole> loadingMore, Set<GarmentRole> expanded, bool editing, GarmentRole? menuRole, Map<GarmentRole, RailRefinement> refinements
});


@override $OutfitCopyWith<$Res> get outfit;@override $AppFailureCopyWith<$Res>? get railsFailure;

}
/// @nodoc
class __$OutfitPageStateCopyWithImpl<$Res>
    implements _$OutfitPageStateCopyWith<$Res> {
  __$OutfitPageStateCopyWithImpl(this._self, this._then);

  final _OutfitPageState _self;
  final $Res Function(_OutfitPageState) _then;

/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfit = null,Object? rails = freezed,Object? railsFailure = freezed,Object? loadingMore = null,Object? expanded = null,Object? editing = null,Object? menuRole = freezed,Object? refinements = null,}) {
  return _then(_OutfitPageState(
outfit: null == outfit ? _self.outfit : outfit // ignore: cast_nullable_to_non_nullable
as Outfit,rails: freezed == rails ? _self._rails : rails // ignore: cast_nullable_to_non_nullable
as List<Rail>?,railsFailure: freezed == railsFailure ? _self.railsFailure : railsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,loadingMore: null == loadingMore ? _self._loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as Set<GarmentRole>,expanded: null == expanded ? _self._expanded : expanded // ignore: cast_nullable_to_non_nullable
as Set<GarmentRole>,editing: null == editing ? _self.editing : editing // ignore: cast_nullable_to_non_nullable
as bool,menuRole: freezed == menuRole ? _self.menuRole : menuRole // ignore: cast_nullable_to_non_nullable
as GarmentRole?,refinements: null == refinements ? _self._refinements : refinements // ignore: cast_nullable_to_non_nullable
as Map<GarmentRole, RailRefinement>,
  ));
}

/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitCopyWith<$Res> get outfit {
  
  return $OutfitCopyWith<$Res>(_self.outfit, (value) {
    return _then(_self.copyWith(outfit: value));
  });
}/// Create a copy of OutfitPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get railsFailure {
    if (_self.railsFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.railsFailure!, (value) {
    return _then(_self.copyWith(railsFailure: value));
  });
}
}

// dart format on
