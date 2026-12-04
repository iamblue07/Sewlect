import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/share/share_sheet.dart';
import 'package:sewlect/l10n/app_localizations.dart';

class OutfitSharer {
  new({required this.sheet, required this.shareBaseUrl, required this.toasts});

  final ShareSheet sheet;
  final Uri shareBaseUrl;
  final ToastController toasts;

  Uri linkTo(String outfitId) => shareBaseUrl.replace(
    pathSegments: [...shareBaseUrl.pathSegments, 'o', outfitId],
  );

  ({String text, String subject}) messageFor(
    String outfitId,
    AppLocalizations l10n,
  ) => (
    text: l10n.outfitShareText('${linkTo(outfitId)}'),
    subject: l10n.outfitShareSubject,
  );

  Future<void> share(String outfitId, AppLocalizations l10n) async {
    final message = messageFor(outfitId, l10n);
    try {
      await sheet.share(text: message.text, subject: message.subject);
    } on AppFailure catch (error) {
      toasts.showFailure(error);
    }
  }
}
