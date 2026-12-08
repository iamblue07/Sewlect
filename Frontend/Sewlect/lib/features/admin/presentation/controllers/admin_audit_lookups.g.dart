// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'admin_audit_lookups.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The values an attribute can take, most used first. Kept for the session.

@ProviderFor(adminVocabulary)
final adminVocabularyProvider = AdminVocabularyFamily._();

/// The values an attribute can take, most used first. Kept for the session.

final class AdminVocabularyProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<VocabularyValue>>,
          List<VocabularyValue>,
          FutureOr<List<VocabularyValue>>
        >
    with
        $FutureModifier<List<VocabularyValue>>,
        $FutureProvider<List<VocabularyValue>> {
  /// The values an attribute can take, most used first. Kept for the session.
  AdminVocabularyProvider._({
    required AdminVocabularyFamily super.from,
    required AuditAttribute super.argument,
  }) : super(
         retry: null,
         name: r'adminVocabularyProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminVocabularyHash();

  @override
  String toString() {
    return r'adminVocabularyProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<VocabularyValue>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<VocabularyValue>> create(Ref ref) {
    final argument = this.argument as AuditAttribute;
    return adminVocabulary(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdminVocabularyProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminVocabularyHash() => r'6a32d8064b926d4aea3b5241395264b9eef8a001';

/// The values an attribute can take, most used first. Kept for the session.

final class AdminVocabularyFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<VocabularyValue>>,
          AuditAttribute
        > {
  AdminVocabularyFamily._()
    : super(
        retry: null,
        name: r'adminVocabularyProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The values an attribute can take, most used first. Kept for the session.

  AdminVocabularyProvider call(AuditAttribute attribute) =>
      AdminVocabularyProvider._(argument: attribute, from: this);

  @override
  String toString() => r'adminVocabularyProvider';
}

/// How many open Retire findings score at most [percent].

@ProviderFor(adminBulkRetirePreview)
final adminBulkRetirePreviewProvider = AdminBulkRetirePreviewFamily._();

/// How many open Retire findings score at most [percent].

final class AdminBulkRetirePreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<BulkRetirePreview>,
          BulkRetirePreview,
          FutureOr<BulkRetirePreview>
        >
    with
        $FutureModifier<BulkRetirePreview>,
        $FutureProvider<BulkRetirePreview> {
  /// How many open Retire findings score at most [percent].
  AdminBulkRetirePreviewProvider._({
    required AdminBulkRetirePreviewFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'adminBulkRetirePreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminBulkRetirePreviewHash();

  @override
  String toString() {
    return r'adminBulkRetirePreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<BulkRetirePreview> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BulkRetirePreview> create(Ref ref) {
    final argument = this.argument as int;
    return adminBulkRetirePreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdminBulkRetirePreviewProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminBulkRetirePreviewHash() =>
    r'ae130ef7fe54848cfcfcba6d94828fb5c0fede6f';

/// How many open Retire findings score at most [percent].

final class AdminBulkRetirePreviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<BulkRetirePreview>, int> {
  AdminBulkRetirePreviewFamily._()
    : super(
        retry: null,
        name: r'adminBulkRetirePreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How many open Retire findings score at most [percent].

  AdminBulkRetirePreviewProvider call(int percent) =>
      AdminBulkRetirePreviewProvider._(argument: percent, from: this);

  @override
  String toString() => r'adminBulkRetirePreviewProvider';
}

/// How many audits and changes a bulk apply at this confidence would take.
/// [hundredths] is the confidence in hundredths so equal choices share one
/// request.

@ProviderFor(adminBulkPreview)
final adminBulkPreviewProvider = AdminBulkPreviewFamily._();

/// How many audits and changes a bulk apply at this confidence would take.
/// [hundredths] is the confidence in hundredths so equal choices share one
/// request.

final class AdminBulkPreviewProvider
    extends
        $FunctionalProvider<
          AsyncValue<BulkPreview>,
          BulkPreview,
          FutureOr<BulkPreview>
        >
    with $FutureModifier<BulkPreview>, $FutureProvider<BulkPreview> {
  /// How many audits and changes a bulk apply at this confidence would take.
  /// [hundredths] is the confidence in hundredths so equal choices share one
  /// request.
  AdminBulkPreviewProvider._({
    required AdminBulkPreviewFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'adminBulkPreviewProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$adminBulkPreviewHash();

  @override
  String toString() {
    return r'adminBulkPreviewProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<BulkPreview> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<BulkPreview> create(Ref ref) {
    final argument = this.argument as int;
    return adminBulkPreview(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is AdminBulkPreviewProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$adminBulkPreviewHash() => r'060951e0a74f9e15b2f49e12948b558c82875283';

/// How many audits and changes a bulk apply at this confidence would take.
/// [hundredths] is the confidence in hundredths so equal choices share one
/// request.

final class AdminBulkPreviewFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<BulkPreview>, int> {
  AdminBulkPreviewFamily._()
    : super(
        retry: null,
        name: r'adminBulkPreviewProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// How many audits and changes a bulk apply at this confidence would take.
  /// [hundredths] is the confidence in hundredths so equal choices share one
  /// request.

  AdminBulkPreviewProvider call(int hundredths) =>
      AdminBulkPreviewProvider._(argument: hundredths, from: this);

  @override
  String toString() => r'adminBulkPreviewProvider';
}
