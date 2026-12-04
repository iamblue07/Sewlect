// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rail_refinement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RefinementSource {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is RefinementSource);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'RefinementSource()';
}


}

/// @nodoc
class $RefinementSourceCopyWith<$Res>  {
$RefinementSourceCopyWith(RefinementSource _, $Res Function(RefinementSource) __);
}


/// Adds pattern-matching-related methods to [RefinementSource].
extension RefinementSourcePatterns on RefinementSource {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( QuickRefinementSource value)?  quick,TResult Function( DescribedRefinementSource value)?  described,required TResult orElse(),}){
final _that = this;
switch (_that) {
case QuickRefinementSource() when quick != null:
return quick(_that);case DescribedRefinementSource() when described != null:
return described(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( QuickRefinementSource value)  quick,required TResult Function( DescribedRefinementSource value)  described,}){
final _that = this;
switch (_that) {
case QuickRefinementSource():
return quick(_that);case DescribedRefinementSource():
return described(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( QuickRefinementSource value)?  quick,TResult? Function( DescribedRefinementSource value)?  described,}){
final _that = this;
switch (_that) {
case QuickRefinementSource() when quick != null:
return quick(_that);case DescribedRefinementSource() when described != null:
return described(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( QuickRefinement refinement)?  quick,TResult Function( String text)?  described,required TResult orElse(),}) {final _that = this;
switch (_that) {
case QuickRefinementSource() when quick != null:
return quick(_that.refinement);case DescribedRefinementSource() when described != null:
return described(_that.text);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( QuickRefinement refinement)  quick,required TResult Function( String text)  described,}) {final _that = this;
switch (_that) {
case QuickRefinementSource():
return quick(_that.refinement);case DescribedRefinementSource():
return described(_that.text);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( QuickRefinement refinement)?  quick,TResult? Function( String text)?  described,}) {final _that = this;
switch (_that) {
case QuickRefinementSource() when quick != null:
return quick(_that.refinement);case DescribedRefinementSource() when described != null:
return described(_that.text);case _:
  return null;

}
}

}

/// @nodoc


class QuickRefinementSource implements RefinementSource {
  const QuickRefinementSource({required this.refinement});
  

 final  QuickRefinement refinement;

/// Create a copy of RefinementSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuickRefinementSourceCopyWith<QuickRefinementSource> get copyWith => _$QuickRefinementSourceCopyWithImpl<QuickRefinementSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is QuickRefinementSource&&(identical(other.refinement, refinement) || other.refinement == refinement));
}


@override
int get hashCode {
    return Object.hash(runtimeType,refinement);
}

@override
String toString() {
    return 'RefinementSource.quick(refinement: $refinement)';
}


}

/// @nodoc
abstract mixin class $QuickRefinementSourceCopyWith<$Res> implements $RefinementSourceCopyWith<$Res> {
  factory $QuickRefinementSourceCopyWith(QuickRefinementSource value, $Res Function(QuickRefinementSource) _then) = _$QuickRefinementSourceCopyWithImpl;
@useResult
$Res call({
 QuickRefinement refinement
});




}
/// @nodoc
class _$QuickRefinementSourceCopyWithImpl<$Res>
    implements $QuickRefinementSourceCopyWith<$Res> {
  _$QuickRefinementSourceCopyWithImpl(this._self, this._then);

  final QuickRefinementSource _self;
  final $Res Function(QuickRefinementSource) _then;

/// Create a copy of RefinementSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? refinement = null,}) {
  return _then(QuickRefinementSource(
refinement: null == refinement ? _self.refinement : refinement // ignore: cast_nullable_to_non_nullable
as QuickRefinement,
  ));
}


}

/// @nodoc


class DescribedRefinementSource implements RefinementSource {
  const DescribedRefinementSource({required this.text});
  

 final  String text;

/// Create a copy of RefinementSource
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DescribedRefinementSourceCopyWith<DescribedRefinementSource> get copyWith => _$DescribedRefinementSourceCopyWithImpl<DescribedRefinementSource>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is DescribedRefinementSource&&(identical(other.text, text) || other.text == text));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text);
}

@override
String toString() {
    return 'RefinementSource.described(text: $text)';
}


}

/// @nodoc
abstract mixin class $DescribedRefinementSourceCopyWith<$Res> implements $RefinementSourceCopyWith<$Res> {
  factory $DescribedRefinementSourceCopyWith(DescribedRefinementSource value, $Res Function(DescribedRefinementSource) _then) = _$DescribedRefinementSourceCopyWithImpl;
@useResult
$Res call({
 String text
});




}
/// @nodoc
class _$DescribedRefinementSourceCopyWithImpl<$Res>
    implements $DescribedRefinementSourceCopyWith<$Res> {
  _$DescribedRefinementSourceCopyWithImpl(this._self, this._then);

  final DescribedRefinementSource _self;
  final $Res Function(DescribedRefinementSource) _then;

/// Create a copy of RefinementSource
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? text = null,}) {
  return _then(DescribedRefinementSource(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$RailRefinement {

 int get id; RefinementSource get source; List<Alternative> get alternatives; bool get loading;
/// Create a copy of RailRefinement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RailRefinementCopyWith<RailRefinement> get copyWith => _$RailRefinementCopyWithImpl<RailRefinement>(this as RailRefinement, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RailRefinement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RailRefinement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.source, _this.source) || other.source == _this.source)&&const DeepCollectionEquality().equals(other.alternatives, _this.alternatives)&&(identical(other.loading, _this.loading) || other.loading == _this.loading));
}


@override
int get hashCode {
  final _this = this as RailRefinement;
  return Object.hash(runtimeType,_this.id,_this.source,const DeepCollectionEquality().hash(_this.alternatives),_this.loading);
}

@override
String toString() {
  final _this = this as RailRefinement;
  return 'RailRefinement(id: ${_this.id}, source: ${_this.source}, alternatives: ${_this.alternatives}, loading: ${_this.loading})';
}


}

/// @nodoc
abstract mixin class $RailRefinementCopyWith<$Res>  {
  factory $RailRefinementCopyWith(RailRefinement value, $Res Function(RailRefinement) _then) = _$RailRefinementCopyWithImpl;
@useResult
$Res call({
 int id, RefinementSource source, List<Alternative> alternatives, bool loading
});


$RefinementSourceCopyWith<$Res> get source;

}
/// @nodoc
class _$RailRefinementCopyWithImpl<$Res>
    implements $RailRefinementCopyWith<$Res> {
  _$RailRefinementCopyWithImpl(this._self, this._then);

  final RailRefinement _self;
  final $Res Function(RailRefinement) _then;

/// Create a copy of RailRefinement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? source = null,Object? alternatives = null,Object? loading = null,}) {
  return _then(RailRefinement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as RefinementSource,alternatives: null == alternatives ? _self.alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<Alternative>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of RailRefinement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefinementSourceCopyWith<$Res> get source {
  
  return $RefinementSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}


/// Adds pattern-matching-related methods to [RailRefinement].
extension RailRefinementPatterns on RailRefinement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RailRefinement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RailRefinement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RailRefinement value)  $default,){
final _that = this;
switch (_that) {
case _RailRefinement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RailRefinement value)?  $default,){
final _that = this;
switch (_that) {
case _RailRefinement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  RefinementSource source,  List<Alternative> alternatives,  bool loading)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RailRefinement() when $default != null:
return $default(_that.id,_that.source,_that.alternatives,_that.loading);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  RefinementSource source,  List<Alternative> alternatives,  bool loading)  $default,) {final _that = this;
switch (_that) {
case _RailRefinement():
return $default(_that.id,_that.source,_that.alternatives,_that.loading);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  RefinementSource source,  List<Alternative> alternatives,  bool loading)?  $default,) {final _that = this;
switch (_that) {
case _RailRefinement() when $default != null:
return $default(_that.id,_that.source,_that.alternatives,_that.loading);case _:
  return null;

}
}

}

/// @nodoc


class _RailRefinement implements RailRefinement {
  const _RailRefinement({required this.id, required this.source, required  List<Alternative> alternatives, this.loading = false}): _alternatives = alternatives;
  

@override final  int id;
@override final  RefinementSource source;
 final  List<Alternative> _alternatives;
@override List<Alternative> get alternatives {
  if (_alternatives is EqualUnmodifiableListView) return _alternatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alternatives);
}

@override@JsonKey() final  bool loading;

/// Create a copy of RailRefinement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RailRefinementCopyWith<_RailRefinement> get copyWith => __$RailRefinementCopyWithImpl<_RailRefinement>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RailRefinement&&(identical(other.id, id) || other.id == id)&&(identical(other.source, source) || other.source == source)&&const DeepCollectionEquality().equals(other.alternatives, _alternatives)&&(identical(other.loading, loading) || other.loading == loading));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,source,const DeepCollectionEquality().hash(_alternatives),loading);
}

@override
String toString() {
    return 'RailRefinement(id: $id, source: $source, alternatives: $alternatives, loading: $loading)';
}


}

/// @nodoc
abstract mixin class _$RailRefinementCopyWith<$Res> implements $RailRefinementCopyWith<$Res> {
  factory _$RailRefinementCopyWith(_RailRefinement value, $Res Function(_RailRefinement) _then) = __$RailRefinementCopyWithImpl;
@override @useResult
$Res call({
 int id, RefinementSource source, List<Alternative> alternatives, bool loading
});


@override $RefinementSourceCopyWith<$Res> get source;

}
/// @nodoc
class __$RailRefinementCopyWithImpl<$Res>
    implements _$RailRefinementCopyWith<$Res> {
  __$RailRefinementCopyWithImpl(this._self, this._then);

  final _RailRefinement _self;
  final $Res Function(_RailRefinement) _then;

/// Create a copy of RailRefinement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? source = null,Object? alternatives = null,Object? loading = null,}) {
  return _then(_RailRefinement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as RefinementSource,alternatives: null == alternatives ? _self._alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<Alternative>,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of RailRefinement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RefinementSourceCopyWith<$Res> get source {
  
  return $RefinementSourceCopyWith<$Res>(_self.source, (value) {
    return _then(_self.copyWith(source: value));
  });
}
}

// dart format on
