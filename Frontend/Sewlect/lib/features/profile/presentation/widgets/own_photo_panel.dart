import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/photo_source.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OwnPhotoPanel extends StatelessWidget {
  const new({required this.preparing, required this.onPick, super.key});

  final bool preparing;
  final ValueChanged<PhotoSource>? onPick;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final onPick = this.onPick;
    final tips = [
      l10n.onboardingGuidanceFullBody,
      l10n.onboardingGuidanceFacing,
      l10n.onboardingGuidanceBackground,
      l10n.onboardingGuidanceClothes,
      l10n.onboardingGuidanceLight,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.onboardingUploadLead, style: theme.text.bodyMuted),
        SizedBox(height: spacing.s8),
        for (final tip in tips)
          Padding(
            padding: EdgeInsets.only(bottom: spacing.s4),
            child: Row(
              children: [
                SewlectIcon(
                  SewlectIconName.check,
                  size: theme.icon.inlineSize,
                  color: theme.colors.azure,
                ),
                SizedBox(width: spacing.s8),
                Expanded(child: Text(tip, style: theme.text.body)),
              ],
            ),
          ),
        SizedBox(height: spacing.s12),
        SewlectButton.secondary(
          label: l10n.onboardingTakePhoto,
          icon: SewlectIconName.cam,
          busy: preparing,
          busyLabel: l10n.onboardingPreparingPhoto,
          expand: true,
          onPressed: onPick == null ? null : () => onPick(PhotoSource.camera),
        ),
        SizedBox(height: spacing.s8),
        SewlectButton.secondary(
          label: l10n.onboardingChooseFromGallery,
          busy: preparing,
          busyLabel: l10n.onboardingPreparingPhoto,
          expand: true,
          onPressed: onPick == null ? null : () => onPick(PhotoSource.gallery),
        ),
      ],
    );
  }
}
