// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_security_repository_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(accountSecurityRepository)
final accountSecurityRepositoryProvider = AccountSecurityRepositoryProvider._();

final class AccountSecurityRepositoryProvider
    extends
        $FunctionalProvider<
          AccountSecurityRepository,
          AccountSecurityRepository,
          AccountSecurityRepository
        >
    with $Provider<AccountSecurityRepository> {
  AccountSecurityRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountSecurityRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountSecurityRepositoryHash();

  @$internal
  @override
  $ProviderElement<AccountSecurityRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AccountSecurityRepository create(Ref ref) {
    return accountSecurityRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountSecurityRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountSecurityRepository>(value),
    );
  }
}

String _$accountSecurityRepositoryHash() =>
    r'8f397a54e053cd6fa5453389a859a4a7f8da04e4';
