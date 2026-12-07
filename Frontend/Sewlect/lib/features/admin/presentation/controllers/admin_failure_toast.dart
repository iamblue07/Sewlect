import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/features/admin/presentation/state/admin_labels.dart';

extension AdminFailureToast on ToastController {
  /// A failure in the console's own words, such as the server's reason for
  /// refusing to run a job.
  void showAdminFailure(AppFailure failure) => show(
    (l10n) => l10n.adminFailureText(failure),
    tone: ToastTone.error,
    correlationId: failure.correlationId,
  );
}
