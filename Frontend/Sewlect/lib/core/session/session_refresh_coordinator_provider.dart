import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/guard_api_call.dart';
import 'package:sewlect/core/network/unauthenticated_dio_provider.dart';
import 'package:sewlect/core/session/auth_response_tokens.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_refresh_coordinator.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect_api/sewlect_api.dart';

part 'session_refresh_coordinator_provider.g.dart';

@Riverpod(keepAlive: true)
SessionRefreshCoordinator sessionRefreshCoordinator(Ref ref) {
  final authentication = AuthenticationClient(
    ref.watch(unauthenticatedDioProvider),
  );
  return SessionRefreshCoordinator(
    store: ref.watch(tokenStoreProvider),
    refresh: (refreshToken) async {
      final response = await guardApiCall(
        () => authentication.refresh(
          body: RefreshRequest(refreshToken: refreshToken),
        ),
      );
      return response.toTokenPair();
    },
    onSessionEnded: () => ref
        .read(sessionControllerProvider.notifier)
        .end(reason: SignedOutReason.expired),
  );
}
