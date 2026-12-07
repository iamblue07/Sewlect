import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

enum AvatarChoice { camera, gallery, remove }

Future<AvatarChoice?> showAvatarSheet(
  BuildContext context, {
  required bool hasPicture,
}) => showSewlectSheet<AvatarChoice>(
  context: context,
  useRootNavigator: true,
  builder: (context) => AvatarSheet(hasPicture: hasPicture),
);

class AvatarSheet extends StatefulWidget {
  const new({required this.hasPicture, super.key});

  final bool hasPicture;

  @override
  State<AvatarSheet> createState() => _AvatarSheetState();
}

class _AvatarSheetState extends State<AvatarSheet> {
  bool _confirmingRemove = false;

  void _choose(AvatarChoice choice) => Navigator.of(context).pop(choice);

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;

    Widget heading(String text) => Semantics(
      header: true,
      child: Text(
        text,
        style: theme.text.titleSmall,
        textAlign: TextAlign.center,
      ),
    );

    if (_confirmingRemove) {
      return SewlectSheet(
        primary: SewlectSheetAction(
          label: l10n.avatarRemoveConfirm,
          danger: true,
          onPressed: () => _choose(AvatarChoice.remove),
        ),
        secondary: SewlectSheetAction(
          label: l10n.profileCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        child: heading(l10n.avatarRemoveTitle),
      );
    }

    return SewlectSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading(l10n.avatarSheetTitle),
          SizedBox(height: spacing.s12),
          SewlectButton.secondary(
            label: l10n.avatarTakePhoto,
            icon: SewlectIconName.cam,
            expand: true,
            onPressed: () => _choose(AvatarChoice.camera),
          ),
          SizedBox(height: spacing.s8),
          SewlectButton.secondary(
            label: l10n.avatarChoosePhoto,
            expand: true,
            onPressed: () => _choose(AvatarChoice.gallery),
          ),
          if (widget.hasPicture) ...[
            SizedBox(height: spacing.s8),
            SewlectButton.text(
              label: l10n.avatarRemove,
              icon: SewlectIconName.trash,
              expand: true,
              onPressed: () => setState(() => _confirmingRemove = true),
            ),
          ],
        ],
      ),
    );
  }
}
