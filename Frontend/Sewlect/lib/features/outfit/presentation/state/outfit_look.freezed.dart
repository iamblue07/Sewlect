// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit_look.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PieceFacts {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PieceFacts);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PieceFacts()';
}


}

/// @nodoc
class $PieceFactsCopyWith<$Res>  {
$PieceFactsCopyWith(PieceFacts _, $Res Function(PieceFacts) __);
}


/// Adds pattern-matching-related methods to [PieceFacts].
extension PieceFactsPatterns on PieceFacts {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PieceFactsLoading value)?  loading,TResult Function( PieceFactsLoaded value)?  loaded,TResult Function( PieceFactsFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PieceFactsLoading() when loading != null:
return loading(_that);case PieceFactsLoaded() when loaded != null:
return loaded(_that);case PieceFactsFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PieceFactsLoading value)  loading,required TResult Function( PieceFactsLoaded value)  loaded,required TResult Function( PieceFactsFailed value)  failed,}){
final _that = this;
switch (_that) {
case PieceFactsLoading():
return loading(_that);case PieceFactsLoaded():
return loaded(_that);case PieceFactsFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PieceFactsLoading value)?  loading,TResult? Function( PieceFactsLoaded value)?  loaded,TResult? Function( PieceFactsFailed value)?  failed,}){
final _that = this;
switch (_that) {
case PieceFactsLoading() when loading != null:
return loading(_that);case PieceFactsLoaded() when loaded != null:
return loaded(_that);case PieceFactsFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  loading,TResult Function( ProductDetail detail)?  loaded,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PieceFactsLoading() when loading != null:
return loading();case PieceFactsLoaded() when loaded != null:
return loaded(_that.detail);case PieceFactsFailed() when failed != null:
return failed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  loading,required TResult Function( ProductDetail detail)  loaded,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case PieceFactsLoading():
return loading();case PieceFactsLoaded():
return loaded(_that.detail);case PieceFactsFailed():
return failed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  loading,TResult? Function( ProductDetail detail)?  loaded,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case PieceFactsLoading() when loading != null:
return loading();case PieceFactsLoaded() when loaded != null:
return loaded(_that.detail);case PieceFactsFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class PieceFactsLoading implements PieceFacts {
  const PieceFactsLoading();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PieceFactsLoading);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PieceFacts.loading()';
}


}




/// @nodoc


class PieceFactsLoaded implements PieceFacts {
  const PieceFactsLoaded(this.detail);
  

 final  ProductDetail detail;

/// Create a copy of PieceFacts
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PieceFactsLoadedCopyWith<PieceFactsLoaded> get copyWith => _$PieceFactsLoadedCopyWithImpl<PieceFactsLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PieceFactsLoaded&&(identical(other.detail, detail) || other.detail == detail));
}


@override
int get hashCode {
    return Object.hash(runtimeType,detail);
}

@override
String toString() {
    return 'PieceFacts.loaded(detail: $detail)';
}


}

/// @nodoc
abstract mixin class $PieceFactsLoadedCopyWith<$Res> implements $PieceFactsCopyWith<$Res> {
  factory $PieceFactsLoadedCopyWith(PieceFactsLoaded value, $Res Function(PieceFactsLoaded) _then) = _$PieceFactsLoadedCopyWithImpl;
@useResult
$Res call({
 ProductDetail detail
});


$ProductDetailCopyWith<$Res> get detail;

}
/// @nodoc
class _$PieceFactsLoadedCopyWithImpl<$Res>
    implements $PieceFactsLoadedCopyWith<$Res> {
  _$PieceFactsLoadedCopyWithImpl(this._self, this._then);

  final PieceFactsLoaded _self;
  final $Res Function(PieceFactsLoaded) _then;

/// Create a copy of PieceFacts
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? detail = null,}) {
  return _then(PieceFactsLoaded(
null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as ProductDetail,
  ));
}

/// Create a copy of PieceFacts
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductDetailCopyWith<$Res> get detail {
  
  return $ProductDetailCopyWith<$Res>(_self.detail, (value) {
    return _then(_self.copyWith(detail: value));
  });
}
}

/// @nodoc


class PieceFactsFailed implements PieceFacts {
  const PieceFactsFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PieceFactsFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'PieceFacts.failed()';
}


}




/// @nodoc
mixin _$OutfitLook {

 Map<String, PieceFacts> get pieces; LookSummary get summary;
/// Create a copy of OutfitLook
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitLookCopyWith<OutfitLook> get copyWith => _$OutfitLookCopyWithImpl<OutfitLook>(this as OutfitLook, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutfitLook;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitLook&&const DeepCollectionEquality().equals(other.pieces, _this.pieces)&&(identical(other.summary, _this.summary) || other.summary == _this.summary));
}


@override
int get hashCode {
  final _this = this as OutfitLook;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pieces),_this.summary);
}

@override
String toString() {
  final _this = this as OutfitLook;
  return 'OutfitLook(pieces: ${_this.pieces}, summary: ${_this.summary})';
}


}

/// @nodoc
abstract mixin class $OutfitLookCopyWith<$Res>  {
  factory $OutfitLookCopyWith(OutfitLook value, $Res Function(OutfitLook) _then) = _$OutfitLookCopyWithImpl;
@useResult
$Res call({
 Map<String, PieceFacts> pieces, LookSummary summary
});


$LookSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$OutfitLookCopyWithImpl<$Res>
    implements $OutfitLookCopyWith<$Res> {
  _$OutfitLookCopyWithImpl(this._self, this._then);

  final OutfitLook _self;
  final $Res Function(OutfitLook) _then;

/// Create a copy of OutfitLook
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pieces = null,Object? summary = null,}) {
  return _then(OutfitLook(
pieces: null == pieces ? _self.pieces : pieces // ignore: cast_nullable_to_non_nullable
as Map<String, PieceFacts>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as LookSummary,
  ));
}
/// Create a copy of OutfitLook
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookSummaryCopyWith<$Res> get summary {
  
  return $LookSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [OutfitLook].
extension OutfitLookPatterns on OutfitLook {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitLook value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitLook() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitLook value)  $default,){
final _that = this;
switch (_that) {
case _OutfitLook():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitLook value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitLook() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<String, PieceFacts> pieces,  LookSummary summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitLook() when $default != null:
return $default(_that.pieces,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<String, PieceFacts> pieces,  LookSummary summary)  $default,) {final _that = this;
switch (_that) {
case _OutfitLook():
return $default(_that.pieces,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<String, PieceFacts> pieces,  LookSummary summary)?  $default,) {final _that = this;
switch (_that) {
case _OutfitLook() when $default != null:
return $default(_that.pieces,_that.summary);case _:
  return null;

}
}

}

/// @nodoc


class _OutfitLook extends OutfitLook {
  const _OutfitLook({required  Map<String, PieceFacts> pieces, required this.summary}): _pieces = pieces,super._();
  

 final  Map<String, PieceFacts> _pieces;
@override Map<String, PieceFacts> get pieces {
  if (_pieces is EqualUnmodifiableMapView) return _pieces;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pieces);
}

@override final  LookSummary summary;

/// Create a copy of OutfitLook
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitLookCopyWith<_OutfitLook> get copyWith => __$OutfitLookCopyWithImpl<_OutfitLook>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitLook&&const DeepCollectionEquality().equals(other.pieces, _pieces)&&(identical(other.summary, summary) || other.summary == summary));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pieces),summary);
}

@override
String toString() {
    return 'OutfitLook(pieces: $pieces, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$OutfitLookCopyWith<$Res> implements $OutfitLookCopyWith<$Res> {
  factory _$OutfitLookCopyWith(_OutfitLook value, $Res Function(_OutfitLook) _then) = __$OutfitLookCopyWithImpl;
@override @useResult
$Res call({
 Map<String, PieceFacts> pieces, LookSummary summary
});


@override $LookSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$OutfitLookCopyWithImpl<$Res>
    implements _$OutfitLookCopyWith<$Res> {
  __$OutfitLookCopyWithImpl(this._self, this._then);

  final _OutfitLook _self;
  final $Res Function(_OutfitLook) _then;

/// Create a copy of OutfitLook
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pieces = null,Object? summary = null,}) {
  return _then(_OutfitLook(
pieces: null == pieces ? _self._pieces : pieces // ignore: cast_nullable_to_non_nullable
as Map<String, PieceFacts>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as LookSummary,
  ));
}

/// Create a copy of OutfitLook
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LookSummaryCopyWith<$Res> get summary {
  
  return $LookSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}

// dart format on
