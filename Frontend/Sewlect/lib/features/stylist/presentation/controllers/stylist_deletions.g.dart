// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_deletions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StylistDeletions)
final stylistDeletionsProvider = StylistDeletionsProvider._();

final class StylistDeletionsProvider
    extends $NotifierProvider<StylistDeletions, Set<String>> {
  StylistDeletionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'stylistDeletionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$stylistDeletionsHash();

  @$internal
  @override
  StylistDeletions create() => StylistDeletions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Set<String> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Set<String>>(value),
    );
  }
}

String _$stylistDeletionsHash() => r'ed3ad10d591eddb039a23fc7926d7d0fd990876f';

abstract class _$StylistDeletions extends $Notifier<Set<String>> {
  Set<String> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<Set<String>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<Set<String>, Set<String>>,
              Set<String>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
