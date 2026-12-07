import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/app/feedback/toast_host.dart';
import 'package:sewlect/app/router/app_router.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/signed_out_reason.dart';
import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/tryon.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SewlectApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(sessionControllerProvider, (_, next) {
      final message = switch (next) {
        SessionSignedOut(reason: SignedOutReason.expired) => (
          AppLocalizations l10n,
        ) => l10n.sessionExpiredToast,
        SessionSignedOut(reason: SignedOutReason.accountDeleted) => (
          AppLocalizations l10n,
        ) => l10n.accountDeletedToast,
        _ => null,
      };
      if (message != null) {
        ref.read(toastControllerProvider.notifier).show(message);
      }
      if (next is SessionSignedOut) {
        _dropSessionData(ref);
      }
    });
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildSewlectThemeData(),
      scrollBehavior: const SewlectScrollBehavior(),
      routerConfig: ref.watch(appRouterProvider),
      // Toasts and photo flights are drawn outside any page. Without a
      // Material above them, Flutter underlines their text in yellow.
      builder: (context, child) => Material(
        type: MaterialType.transparency,
        child: LightField(
          child: BackdropGroup(
            child: ToastHost(child: child ?? const SizedBox.shrink()),
          ),
        ),
      ),
    );
  }

  static void _dropSessionData(WidgetRef ref) {
    ref
      ..invalidate(currentProfileProvider)
      ..invalidate(bodyPhotosProvider)
      ..invalidate(tryonHistoryControllerProvider)
      ..read(currentProfileProvider)
      ..read(bodyPhotosProvider)
      ..read(tryonHistoryControllerProvider);
  }
}
