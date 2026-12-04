// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stylist_chat_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StylistChatController)
final stylistChatControllerProvider = StylistChatControllerFamily._();

final class StylistChatControllerProvider
    extends $AsyncNotifierProvider<StylistChatController, StylistChatState> {
  StylistChatControllerProvider._({
    required StylistChatControllerFamily super.from,
    required String? super.argument,
  }) : super(
         retry: noAutomaticRetry,
         name: r'stylistChatControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$stylistChatControllerHash();

  @override
  String toString() {
    return r'stylistChatControllerProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  StylistChatController create() => StylistChatController();

  @override
  bool operator ==(Object other) {
    return other is StylistChatControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$stylistChatControllerHash() =>
    r'1a00e1510aa05f921dcc1fa94d8f85ccfacbc246';

final class StylistChatControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          StylistChatController,
          AsyncValue<StylistChatState>,
          StylistChatState,
          FutureOr<StylistChatState>,
          String?
        > {
  StylistChatControllerFamily._()
    : super(
        retry: noAutomaticRetry,
        name: r'stylistChatControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  StylistChatControllerProvider call(String? conversationId) =>
      StylistChatControllerProvider._(argument: conversationId, from: this);

  @override
  String toString() => r'stylistChatControllerProvider';
}

abstract class _$StylistChatController
    extends $AsyncNotifier<StylistChatState> {
  late final _$args = ref.$arg as String?;
  String? get conversationId => _$args;

  FutureOr<StylistChatState> build(String? conversationId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<StylistChatState>, StylistChatState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<StylistChatState>, StylistChatState>,
              AsyncValue<StylistChatState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
