// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audit_queue_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AuditDraft {

 Set<AuditAttribute> get off; Map<AuditAttribute, String> get edits;
/// Create a copy of AuditDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditDraftCopyWith<AuditDraft> get copyWith => _$AuditDraftCopyWithImpl<AuditDraft>(this as AuditDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuditDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditDraft&&const DeepCollectionEquality().equals(other.off, _this.off)&&const DeepCollectionEquality().equals(other.edits, _this.edits));
}


@override
int get hashCode {
  final _this = this as AuditDraft;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.off),const DeepCollectionEquality().hash(_this.edits));
}

@override
String toString() {
  final _this = this as AuditDraft;
  return 'AuditDraft(off: ${_this.off}, edits: ${_this.edits})';
}


}

/// @nodoc
abstract mixin class $AuditDraftCopyWith<$Res>  {
  factory $AuditDraftCopyWith(AuditDraft value, $Res Function(AuditDraft) _then) = _$AuditDraftCopyWithImpl;
@useResult
$Res call({
 Set<AuditAttribute> off, Map<AuditAttribute, String> edits
});




}
/// @nodoc
class _$AuditDraftCopyWithImpl<$Res>
    implements $AuditDraftCopyWith<$Res> {
  _$AuditDraftCopyWithImpl(this._self, this._then);

  final AuditDraft _self;
  final $Res Function(AuditDraft) _then;

/// Create a copy of AuditDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? off = null,Object? edits = null,}) {
  return _then(AuditDraft(
off: null == off ? _self.off : off // ignore: cast_nullable_to_non_nullable
as Set<AuditAttribute>,edits: null == edits ? _self.edits : edits // ignore: cast_nullable_to_non_nullable
as Map<AuditAttribute, String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AuditDraft].
extension AuditDraftPatterns on AuditDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditDraft value)  $default,){
final _that = this;
switch (_that) {
case _AuditDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditDraft value)?  $default,){
final _that = this;
switch (_that) {
case _AuditDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Set<AuditAttribute> off,  Map<AuditAttribute, String> edits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditDraft() when $default != null:
return $default(_that.off,_that.edits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Set<AuditAttribute> off,  Map<AuditAttribute, String> edits)  $default,) {final _that = this;
switch (_that) {
case _AuditDraft():
return $default(_that.off,_that.edits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Set<AuditAttribute> off,  Map<AuditAttribute, String> edits)?  $default,) {final _that = this;
switch (_that) {
case _AuditDraft() when $default != null:
return $default(_that.off,_that.edits);case _:
  return null;

}
}

}

/// @nodoc


class _AuditDraft extends AuditDraft {
  const _AuditDraft({ Set<AuditAttribute> off = const <AuditAttribute>{},  Map<AuditAttribute, String> edits = const <AuditAttribute, String>{}}): _off = off,_edits = edits,super._();
  

 final  Set<AuditAttribute> _off;
@override@JsonKey() Set<AuditAttribute> get off {
  if (_off is EqualUnmodifiableSetView) return _off;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_off);
}

 final  Map<AuditAttribute, String> _edits;
@override@JsonKey() Map<AuditAttribute, String> get edits {
  if (_edits is EqualUnmodifiableMapView) return _edits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_edits);
}


/// Create a copy of AuditDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditDraftCopyWith<_AuditDraft> get copyWith => __$AuditDraftCopyWithImpl<_AuditDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditDraft&&const DeepCollectionEquality().equals(other.off, _off)&&const DeepCollectionEquality().equals(other.edits, _edits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_off),const DeepCollectionEquality().hash(_edits));
}

@override
String toString() {
    return 'AuditDraft(off: $off, edits: $edits)';
}


}

/// @nodoc
abstract mixin class _$AuditDraftCopyWith<$Res> implements $AuditDraftCopyWith<$Res> {
  factory _$AuditDraftCopyWith(_AuditDraft value, $Res Function(_AuditDraft) _then) = __$AuditDraftCopyWithImpl;
@override @useResult
$Res call({
 Set<AuditAttribute> off, Map<AuditAttribute, String> edits
});




}
/// @nodoc
class __$AuditDraftCopyWithImpl<$Res>
    implements _$AuditDraftCopyWith<$Res> {
  __$AuditDraftCopyWithImpl(this._self, this._then);

  final _AuditDraft _self;
  final $Res Function(_AuditDraft) _then;

/// Create a copy of AuditDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? off = null,Object? edits = null,}) {
  return _then(_AuditDraft(
off: null == off ? _self._off : off // ignore: cast_nullable_to_non_nullable
as Set<AuditAttribute>,edits: null == edits ? _self._edits : edits // ignore: cast_nullable_to_non_nullable
as Map<AuditAttribute, String>,
  ));
}


}

/// @nodoc
mixin _$AuditQueueState {

 List<CatalogAudit> get items; int get total; int get page; bool get hasMore; bool get reviewed; AuditVerdict? get verdict; AuditRole? get role; bool get loadingMore; AppFailure? get loadMoreFailure; Map<String, AuditDraft> get drafts; Set<String> get acting;
/// Create a copy of AuditQueueState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuditQueueStateCopyWith<AuditQueueState> get copyWith => _$AuditQueueStateCopyWithImpl<AuditQueueState>(this as AuditQueueState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AuditQueueState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AuditQueueState&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.reviewed, _this.reviewed) || other.reviewed == _this.reviewed)&&(identical(other.verdict, _this.verdict) || other.verdict == _this.verdict)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure)&&const DeepCollectionEquality().equals(other.drafts, _this.drafts)&&const DeepCollectionEquality().equals(other.acting, _this.acting));
}


@override
int get hashCode {
  final _this = this as AuditQueueState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.total,_this.page,_this.hasMore,_this.reviewed,_this.verdict,_this.role,_this.loadingMore,_this.loadMoreFailure,const DeepCollectionEquality().hash(_this.drafts),const DeepCollectionEquality().hash(_this.acting));
}

@override
String toString() {
  final _this = this as AuditQueueState;
  return 'AuditQueueState(items: ${_this.items}, total: ${_this.total}, page: ${_this.page}, hasMore: ${_this.hasMore}, reviewed: ${_this.reviewed}, verdict: ${_this.verdict}, role: ${_this.role}, loadingMore: ${_this.loadingMore}, loadMoreFailure: ${_this.loadMoreFailure}, drafts: ${_this.drafts}, acting: ${_this.acting})';
}


}

/// @nodoc
abstract mixin class $AuditQueueStateCopyWith<$Res>  {
  factory $AuditQueueStateCopyWith(AuditQueueState value, $Res Function(AuditQueueState) _then) = _$AuditQueueStateCopyWithImpl;
@useResult
$Res call({
 List<CatalogAudit> items, int total, int page, bool hasMore, bool reviewed, AuditVerdict? verdict, AuditRole? role, bool loadingMore, AppFailure? loadMoreFailure, Map<String, AuditDraft> drafts, Set<String> acting
});


$AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class _$AuditQueueStateCopyWithImpl<$Res>
    implements $AuditQueueStateCopyWith<$Res> {
  _$AuditQueueStateCopyWithImpl(this._self, this._then);

  final AuditQueueState _self;
  final $Res Function(AuditQueueState) _then;

/// Create a copy of AuditQueueState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? total = null,Object? page = null,Object? hasMore = null,Object? reviewed = null,Object? verdict = freezed,Object? role = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,Object? drafts = null,Object? acting = null,}) {
  return _then(AuditQueueState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogAudit>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,reviewed: null == reviewed ? _self.reviewed : reviewed // ignore: cast_nullable_to_non_nullable
as bool,verdict: freezed == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as AuditVerdict?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AuditRole?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,drafts: null == drafts ? _self.drafts : drafts // ignore: cast_nullable_to_non_nullable
as Map<String, AuditDraft>,acting: null == acting ? _self.acting : acting // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}
/// Create a copy of AuditQueueState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get loadMoreFailure {
    if (_self.loadMoreFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.loadMoreFailure!, (value) {
    return _then(_self.copyWith(loadMoreFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [AuditQueueState].
extension AuditQueueStatePatterns on AuditQueueState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AuditQueueState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AuditQueueState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AuditQueueState value)  $default,){
final _that = this;
switch (_that) {
case _AuditQueueState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AuditQueueState value)?  $default,){
final _that = this;
switch (_that) {
case _AuditQueueState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<CatalogAudit> items,  int total,  int page,  bool hasMore,  bool reviewed,  AuditVerdict? verdict,  AuditRole? role,  bool loadingMore,  AppFailure? loadMoreFailure,  Map<String, AuditDraft> drafts,  Set<String> acting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AuditQueueState() when $default != null:
return $default(_that.items,_that.total,_that.page,_that.hasMore,_that.reviewed,_that.verdict,_that.role,_that.loadingMore,_that.loadMoreFailure,_that.drafts,_that.acting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<CatalogAudit> items,  int total,  int page,  bool hasMore,  bool reviewed,  AuditVerdict? verdict,  AuditRole? role,  bool loadingMore,  AppFailure? loadMoreFailure,  Map<String, AuditDraft> drafts,  Set<String> acting)  $default,) {final _that = this;
switch (_that) {
case _AuditQueueState():
return $default(_that.items,_that.total,_that.page,_that.hasMore,_that.reviewed,_that.verdict,_that.role,_that.loadingMore,_that.loadMoreFailure,_that.drafts,_that.acting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<CatalogAudit> items,  int total,  int page,  bool hasMore,  bool reviewed,  AuditVerdict? verdict,  AuditRole? role,  bool loadingMore,  AppFailure? loadMoreFailure,  Map<String, AuditDraft> drafts,  Set<String> acting)?  $default,) {final _that = this;
switch (_that) {
case _AuditQueueState() when $default != null:
return $default(_that.items,_that.total,_that.page,_that.hasMore,_that.reviewed,_that.verdict,_that.role,_that.loadingMore,_that.loadMoreFailure,_that.drafts,_that.acting);case _:
  return null;

}
}

}

/// @nodoc


class _AuditQueueState extends AuditQueueState {
  const _AuditQueueState({required  List<CatalogAudit> items, required this.total, required this.page, required this.hasMore, this.reviewed = false, this.verdict, this.role, this.loadingMore = false, this.loadMoreFailure,  Map<String, AuditDraft> drafts = const <String, AuditDraft>{},  Set<String> acting = const <String>{}}): _items = items,_drafts = drafts,_acting = acting,super._();
  

 final  List<CatalogAudit> _items;
@override List<CatalogAudit> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int total;
@override final  int page;
@override final  bool hasMore;
@override@JsonKey() final  bool reviewed;
@override final  AuditVerdict? verdict;
@override final  AuditRole? role;
@override@JsonKey() final  bool loadingMore;
@override final  AppFailure? loadMoreFailure;
 final  Map<String, AuditDraft> _drafts;
@override@JsonKey() Map<String, AuditDraft> get drafts {
  if (_drafts is EqualUnmodifiableMapView) return _drafts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_drafts);
}

 final  Set<String> _acting;
@override@JsonKey() Set<String> get acting {
  if (_acting is EqualUnmodifiableSetView) return _acting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_acting);
}


/// Create a copy of AuditQueueState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuditQueueStateCopyWith<_AuditQueueState> get copyWith => __$AuditQueueStateCopyWithImpl<_AuditQueueState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AuditQueueState&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.total, total) || other.total == total)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.reviewed, reviewed) || other.reviewed == reviewed)&&(identical(other.verdict, verdict) || other.verdict == verdict)&&(identical(other.role, role) || other.role == role)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure)&&const DeepCollectionEquality().equals(other.drafts, _drafts)&&const DeepCollectionEquality().equals(other.acting, _acting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),total,page,hasMore,reviewed,verdict,role,loadingMore,loadMoreFailure,const DeepCollectionEquality().hash(_drafts),const DeepCollectionEquality().hash(_acting));
}

@override
String toString() {
    return 'AuditQueueState(items: $items, total: $total, page: $page, hasMore: $hasMore, reviewed: $reviewed, verdict: $verdict, role: $role, loadingMore: $loadingMore, loadMoreFailure: $loadMoreFailure, drafts: $drafts, acting: $acting)';
}


}

/// @nodoc
abstract mixin class _$AuditQueueStateCopyWith<$Res> implements $AuditQueueStateCopyWith<$Res> {
  factory _$AuditQueueStateCopyWith(_AuditQueueState value, $Res Function(_AuditQueueState) _then) = __$AuditQueueStateCopyWithImpl;
@override @useResult
$Res call({
 List<CatalogAudit> items, int total, int page, bool hasMore, bool reviewed, AuditVerdict? verdict, AuditRole? role, bool loadingMore, AppFailure? loadMoreFailure, Map<String, AuditDraft> drafts, Set<String> acting
});


@override $AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class __$AuditQueueStateCopyWithImpl<$Res>
    implements _$AuditQueueStateCopyWith<$Res> {
  __$AuditQueueStateCopyWithImpl(this._self, this._then);

  final _AuditQueueState _self;
  final $Res Function(_AuditQueueState) _then;

/// Create a copy of AuditQueueState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? total = null,Object? page = null,Object? hasMore = null,Object? reviewed = null,Object? verdict = freezed,Object? role = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,Object? drafts = null,Object? acting = null,}) {
  return _then(_AuditQueueState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<CatalogAudit>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,reviewed: null == reviewed ? _self.reviewed : reviewed // ignore: cast_nullable_to_non_nullable
as bool,verdict: freezed == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as AuditVerdict?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as AuditRole?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,drafts: null == drafts ? _self._drafts : drafts // ignore: cast_nullable_to_non_nullable
as Map<String, AuditDraft>,acting: null == acting ? _self._acting : acting // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of AuditQueueState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get loadMoreFailure {
    if (_self.loadMoreFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.loadMoreFailure!, (value) {
    return _then(_self.copyWith(loadMoreFailure: value));
  });
}
}

// dart format on
