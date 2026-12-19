// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_search_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedSearchState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSearchState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedSearchState()';
}


}

/// @nodoc
class $FeedSearchStateCopyWith<$Res>  {
$FeedSearchStateCopyWith(FeedSearchState _, $Res Function(FeedSearchState) __);
}


/// Adds pattern-matching-related methods to [FeedSearchState].
extension FeedSearchStatePatterns on FeedSearchState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( FeedSearchIdle value)?  idle,TResult Function( FeedSearchInProgress value)?  searching,TResult Function( FeedSearchLoaded value)?  results,TResult Function( FeedSearchFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case FeedSearchIdle() when idle != null:
return idle(_that);case FeedSearchInProgress() when searching != null:
return searching(_that);case FeedSearchLoaded() when results != null:
return results(_that);case FeedSearchFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( FeedSearchIdle value)  idle,required TResult Function( FeedSearchInProgress value)  searching,required TResult Function( FeedSearchLoaded value)  results,required TResult Function( FeedSearchFailed value)  failed,}){
final _that = this;
switch (_that) {
case FeedSearchIdle():
return idle(_that);case FeedSearchInProgress():
return searching(_that);case FeedSearchLoaded():
return results(_that);case FeedSearchFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( FeedSearchIdle value)?  idle,TResult? Function( FeedSearchInProgress value)?  searching,TResult? Function( FeedSearchLoaded value)?  results,TResult? Function( FeedSearchFailed value)?  failed,}){
final _that = this;
switch (_that) {
case FeedSearchIdle() when idle != null:
return idle(_that);case FeedSearchInProgress() when searching != null:
return searching(_that);case FeedSearchLoaded() when results != null:
return results(_that);case FeedSearchFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  idle,TResult Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  SearchStage stage)?  searching,TResult Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  List<FeedEntry> entries,  bool fallback,  Set<RelaxedRule> relaxedRules)?  results,TResult Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  AppFailure failure)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case FeedSearchIdle() when idle != null:
return idle();case FeedSearchInProgress() when searching != null:
return searching(_that.run,_that.prompt,_that.forSomeoneElse,_that.stage);case FeedSearchLoaded() when results != null:
return results(_that.run,_that.prompt,_that.forSomeoneElse,_that.entries,_that.fallback,_that.relaxedRules);case FeedSearchFailed() when failed != null:
return failed(_that.run,_that.prompt,_that.forSomeoneElse,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  idle,required TResult Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  SearchStage stage)  searching,required TResult Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  List<FeedEntry> entries,  bool fallback,  Set<RelaxedRule> relaxedRules)  results,required TResult Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  AppFailure failure)  failed,}) {final _that = this;
switch (_that) {
case FeedSearchIdle():
return idle();case FeedSearchInProgress():
return searching(_that.run,_that.prompt,_that.forSomeoneElse,_that.stage);case FeedSearchLoaded():
return results(_that.run,_that.prompt,_that.forSomeoneElse,_that.entries,_that.fallback,_that.relaxedRules);case FeedSearchFailed():
return failed(_that.run,_that.prompt,_that.forSomeoneElse,_that.failure);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  idle,TResult? Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  SearchStage stage)?  searching,TResult? Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  List<FeedEntry> entries,  bool fallback,  Set<RelaxedRule> relaxedRules)?  results,TResult? Function( int run,  SearchPrompt prompt,  bool forSomeoneElse,  AppFailure failure)?  failed,}) {final _that = this;
switch (_that) {
case FeedSearchIdle() when idle != null:
return idle();case FeedSearchInProgress() when searching != null:
return searching(_that.run,_that.prompt,_that.forSomeoneElse,_that.stage);case FeedSearchLoaded() when results != null:
return results(_that.run,_that.prompt,_that.forSomeoneElse,_that.entries,_that.fallback,_that.relaxedRules);case FeedSearchFailed() when failed != null:
return failed(_that.run,_that.prompt,_that.forSomeoneElse,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class FeedSearchIdle implements FeedSearchState {
  const FeedSearchIdle();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSearchIdle);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'FeedSearchState.idle()';
}


}




/// @nodoc


class FeedSearchInProgress implements FeedSearchState {
  const FeedSearchInProgress({required this.run, required this.prompt, required this.forSomeoneElse, required this.stage});
  

 final  int run;
 final  SearchPrompt prompt;
 final  bool forSomeoneElse;
 final  SearchStage stage;

/// Create a copy of FeedSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedSearchInProgressCopyWith<FeedSearchInProgress> get copyWith => _$FeedSearchInProgressCopyWithImpl<FeedSearchInProgress>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSearchInProgress&&(identical(other.run, run) || other.run == run)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.forSomeoneElse, forSomeoneElse) || other.forSomeoneElse == forSomeoneElse)&&(identical(other.stage, stage) || other.stage == stage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,run,prompt,forSomeoneElse,stage);
}

@override
String toString() {
    return 'FeedSearchState.searching(run: $run, prompt: $prompt, forSomeoneElse: $forSomeoneElse, stage: $stage)';
}


}

/// @nodoc
abstract mixin class $FeedSearchInProgressCopyWith<$Res> implements $FeedSearchStateCopyWith<$Res> {
  factory $FeedSearchInProgressCopyWith(FeedSearchInProgress value, $Res Function(FeedSearchInProgress) _then) = _$FeedSearchInProgressCopyWithImpl;
@useResult
$Res call({
 int run, SearchPrompt prompt, bool forSomeoneElse, SearchStage stage
});




}
/// @nodoc
class _$FeedSearchInProgressCopyWithImpl<$Res>
    implements $FeedSearchInProgressCopyWith<$Res> {
  _$FeedSearchInProgressCopyWithImpl(this._self, this._then);

  final FeedSearchInProgress _self;
  final $Res Function(FeedSearchInProgress) _then;

/// Create a copy of FeedSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? run = null,Object? prompt = null,Object? forSomeoneElse = null,Object? stage = null,}) {
  return _then(FeedSearchInProgress(
run: null == run ? _self.run : run // ignore: cast_nullable_to_non_nullable
as int,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as SearchPrompt,forSomeoneElse: null == forSomeoneElse ? _self.forSomeoneElse : forSomeoneElse // ignore: cast_nullable_to_non_nullable
as bool,stage: null == stage ? _self.stage : stage // ignore: cast_nullable_to_non_nullable
as SearchStage,
  ));
}


}

/// @nodoc


class FeedSearchLoaded implements FeedSearchState {
  const FeedSearchLoaded({required this.run, required this.prompt, required this.forSomeoneElse, required  List<FeedEntry> entries, required this.fallback,  Set<RelaxedRule> relaxedRules = const <RelaxedRule>{}}): _entries = entries,_relaxedRules = relaxedRules;
  

 final  int run;
 final  SearchPrompt prompt;
 final  bool forSomeoneElse;
 final  List<FeedEntry> _entries;
 List<FeedEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

 final  bool fallback;
 final  Set<RelaxedRule> _relaxedRules;
@JsonKey() Set<RelaxedRule> get relaxedRules {
  if (_relaxedRules is EqualUnmodifiableSetView) return _relaxedRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_relaxedRules);
}


/// Create a copy of FeedSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedSearchLoadedCopyWith<FeedSearchLoaded> get copyWith => _$FeedSearchLoadedCopyWithImpl<FeedSearchLoaded>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSearchLoaded&&(identical(other.run, run) || other.run == run)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.forSomeoneElse, forSomeoneElse) || other.forSomeoneElse == forSomeoneElse)&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.fallback, fallback) || other.fallback == fallback)&&const DeepCollectionEquality().equals(other.relaxedRules, _relaxedRules));
}


@override
int get hashCode {
    return Object.hash(runtimeType,run,prompt,forSomeoneElse,const DeepCollectionEquality().hash(_entries),fallback,const DeepCollectionEquality().hash(_relaxedRules));
}

@override
String toString() {
    return 'FeedSearchState.results(run: $run, prompt: $prompt, forSomeoneElse: $forSomeoneElse, entries: $entries, fallback: $fallback, relaxedRules: $relaxedRules)';
}


}

/// @nodoc
abstract mixin class $FeedSearchLoadedCopyWith<$Res> implements $FeedSearchStateCopyWith<$Res> {
  factory $FeedSearchLoadedCopyWith(FeedSearchLoaded value, $Res Function(FeedSearchLoaded) _then) = _$FeedSearchLoadedCopyWithImpl;
@useResult
$Res call({
 int run, SearchPrompt prompt, bool forSomeoneElse, List<FeedEntry> entries, bool fallback, Set<RelaxedRule> relaxedRules
});




}
/// @nodoc
class _$FeedSearchLoadedCopyWithImpl<$Res>
    implements $FeedSearchLoadedCopyWith<$Res> {
  _$FeedSearchLoadedCopyWithImpl(this._self, this._then);

  final FeedSearchLoaded _self;
  final $Res Function(FeedSearchLoaded) _then;

/// Create a copy of FeedSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? run = null,Object? prompt = null,Object? forSomeoneElse = null,Object? entries = null,Object? fallback = null,Object? relaxedRules = null,}) {
  return _then(FeedSearchLoaded(
run: null == run ? _self.run : run // ignore: cast_nullable_to_non_nullable
as int,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as SearchPrompt,forSomeoneElse: null == forSomeoneElse ? _self.forSomeoneElse : forSomeoneElse // ignore: cast_nullable_to_non_nullable
as bool,entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<FeedEntry>,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as bool,relaxedRules: null == relaxedRules ? _self._relaxedRules : relaxedRules // ignore: cast_nullable_to_non_nullable
as Set<RelaxedRule>,
  ));
}


}

/// @nodoc


class FeedSearchFailed implements FeedSearchState {
  const FeedSearchFailed({required this.run, required this.prompt, required this.forSomeoneElse, required this.failure});
  

 final  int run;
 final  SearchPrompt prompt;
 final  bool forSomeoneElse;
 final  AppFailure failure;

/// Create a copy of FeedSearchState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedSearchFailedCopyWith<FeedSearchFailed> get copyWith => _$FeedSearchFailedCopyWithImpl<FeedSearchFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSearchFailed&&(identical(other.run, run) || other.run == run)&&(identical(other.prompt, prompt) || other.prompt == prompt)&&(identical(other.forSomeoneElse, forSomeoneElse) || other.forSomeoneElse == forSomeoneElse)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,run,prompt,forSomeoneElse,failure);
}

@override
String toString() {
    return 'FeedSearchState.failed(run: $run, prompt: $prompt, forSomeoneElse: $forSomeoneElse, failure: $failure)';
}


}

/// @nodoc
abstract mixin class $FeedSearchFailedCopyWith<$Res> implements $FeedSearchStateCopyWith<$Res> {
  factory $FeedSearchFailedCopyWith(FeedSearchFailed value, $Res Function(FeedSearchFailed) _then) = _$FeedSearchFailedCopyWithImpl;
@useResult
$Res call({
 int run, SearchPrompt prompt, bool forSomeoneElse, AppFailure failure
});


$AppFailureCopyWith<$Res> get failure;

}
/// @nodoc
class _$FeedSearchFailedCopyWithImpl<$Res>
    implements $FeedSearchFailedCopyWith<$Res> {
  _$FeedSearchFailedCopyWithImpl(this._self, this._then);

  final FeedSearchFailed _self;
  final $Res Function(FeedSearchFailed) _then;

/// Create a copy of FeedSearchState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? run = null,Object? prompt = null,Object? forSomeoneElse = null,Object? failure = null,}) {
  return _then(FeedSearchFailed(
run: null == run ? _self.run : run // ignore: cast_nullable_to_non_nullable
as int,prompt: null == prompt ? _self.prompt : prompt // ignore: cast_nullable_to_non_nullable
as SearchPrompt,forSomeoneElse: null == forSomeoneElse ? _self.forSomeoneElse : forSomeoneElse // ignore: cast_nullable_to_non_nullable
as bool,failure: null == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure,
  ));
}

/// Create a copy of FeedSearchState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res> get failure {
  
  return $AppFailureCopyWith<$Res>(_self.failure, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
