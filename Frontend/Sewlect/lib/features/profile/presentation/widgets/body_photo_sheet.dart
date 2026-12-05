import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/photo_source.dart';
import 'package:sewlect/features/profile/domain/enums/photo_type.dart';
import 'package:sewlect/features/profile/domain/models/default_model.dart';
import 'package:sewlect/features/profile/presentation/widgets/model_rail.dart';
import 'package:sewlect/features/profile/presentation/widgets/own_photo_panel.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

sealed class BodyPhotoChoice {
  const new();
}

class BodyPhotoFromModel extends BodyPhotoChoice {
  const new(this.model);

  final DefaultModel model;
}

class BodyPhotoFromSource extends BodyPhotoChoice {
  const new(this.source);

  final PhotoSource source;
}

Future<BodyPhotoChoice?> showBodyPhotoSheet(
  BuildContext context, {
  required PhotoType type,
  required bool warn,
  required List<DefaultModel> models,
}) => showSewlectSheet<BodyPhotoChoice>(
  context: context,
  useRootNavigator: true,
  builder: (context) => BodyPhotoSheet(type: type, warn: warn, models: models),
);

class BodyPhotoSheet extends StatefulWidget {
  const new({
    required this.type,
    required this.warn,
    required this.models,
    super.key,
  });

  final PhotoType type;
  final bool warn;
  final List<DefaultModel> models;

  @override
  State<BodyPhotoSheet> createState() => _BodyPhotoSheetState();
}

class _BodyPhotoSheetState extends State<BodyPhotoSheet> {
  late bool _warning = widget.warn;

  void _choose(BodyPhotoChoice choice) => Navigator.of(context).pop(choice);

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final title = switch (widget.type) {
      PhotoType.front => l10n.profileFrontPhotoLabel,
      PhotoType.back => l10n.profileBackPhotoLabel,
    };
    final heading = Semantics(
      header: true,
      child: Text(
        title,
        style: theme.text.titleSmall,
        textAlign: TextAlign.center,
      ),
    );

    if (_warning) {
      return SewlectSheet(
        primary: SewlectSheetAction(
          label: l10n.profileReplace,
          onPressed: () => setState(() => _warning = false),
        ),
        secondary: SewlectSheetAction(
          label: l10n.profileCancel,
          onPressed: () => Navigator.of(context).pop(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            heading,
            SizedBox(height: spacing.s12),
            SewlectNotice(message: l10n.profileFrontWarning),
          ],
        ),
      );
    }

    return SewlectSheet(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          heading,
          SizedBox(height: spacing.s12),
          if (widget.models.isNotEmpty) ...[
            ModelRail(
              models: widget.models,
              selectedModel: null,
              ownPhoto: null,
              ownPhotoSelected: false,
              onModelSelected: (model) => _choose(BodyPhotoFromModel(model)),
              onOwnPhotoSelected: () {},
            ),
            SizedBox(height: spacing.s16),
          ],
          OwnPhotoPanel(
            preparing: false,
            onPick: (source) => _choose(BodyPhotoFromSource(source)),
          ),
        ],
      ),
    );
  }
}
