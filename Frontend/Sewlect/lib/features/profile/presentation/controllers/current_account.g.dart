// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_account.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(CurrentAccount)
final currentAccountProvider = CurrentAccountProvider._();

final class CurrentAccountProvider
    extends $AsyncNotifierProvider<CurrentAccount, Account?> {
  CurrentAccountProvider._()
    : super(
        from: null,
        argument: null,
        retry: noAutomaticRetry,
        name: r'currentAccountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$currentAccountHash();

  @$internal
  @override
  CurrentAccount create() => CurrentAccount();
}

String _$currentAccountHash() => r'9327417d47e0c30f4f1955f4d1be6299aa8a613f';

abstract class _$CurrentAccount extends $AsyncNotifier<Account?> {
  FutureOr<Account?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Account?>, Account?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Account?>, Account?>,
              AsyncValue<Account?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
