import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/measurement_kind.dart';
import 'package:sewlect/features/profile/domain/models/birth_date.dart';
import 'package:sewlect/features/profile/domain/models/body_measurement.dart';
import 'package:sewlect/features/profile/domain/models/budget_scale.dart';
import 'package:sewlect/features/profile/domain/models/display_name.dart';
import 'package:sewlect/features/profile/domain/models/style_tag.dart';
import 'package:sewlect/features/profile/presentation/state/profile_draft.dart';
import 'package:sewlect/features/profile/presentation/state/profile_issue_text.dart';
import 'package:sewlect/features/profile/presentation/widgets/birth_date_input_formatter.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class DetailsForm extends StatefulWidget {
  const new({
    required this.draft,
    required this.submitted,
    required this.onChanged,
    super.key,
  });

  final DetailsDraft draft;
  final bool submitted;
  final ValueChanged<ProfileDraft> onChanged;

  @override
  State<DetailsForm> createState() => _DetailsFormState();
}

class _DetailsFormState extends State<DetailsForm> {
  late final _name = TextEditingController(text: widget.draft.name);
  late final _birthDate = TextEditingController(text: widget.draft.birthDate);

  @override
  void initState() {
    super.initState();
    _name.addListener(_emit);
    _birthDate.addListener(_emit);
  }

  void _emit() => widget.onChanged(
    ProfileDraft.details(name: _name.text, birthDate: _birthDate.text),
  );

  @override
  void dispose() {
    _name.dispose();
    _birthDate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    final birthDate = draft.birthDate.trim();

    return SewlectSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SewlectTextField(
            label: l10n.onboardingNameLabel,
            controller: _name,
            error: widget.submitted
                ? DisplayName.validate(draft.name)?.text(l10n)
                : null,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
          ),
          SizedBox(height: context.sewlect.spacing.s8),
          SewlectTextField(
            label: l10n.onboardingBirthDateLabel,
            hint: l10n.onboardingBirthDateHint,
            controller: _birthDate,
            error: widget.submitted && birthDate.isNotEmpty
                ? BirthDate.validate(birthDate)?.text(l10n)
                : null,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [BirthDateInputFormatter()],
          ),
        ],
      ),
    );
  }
}

class MeasurementsForm extends StatefulWidget {
  const new({
    required this.draft,
    required this.submitted,
    required this.onChanged,
    super.key,
  });

  final MeasurementsDraft draft;
  final bool submitted;
  final ValueChanged<ProfileDraft> onChanged;

  @override
  State<MeasurementsForm> createState() => _MeasurementsFormState();
}

class _MeasurementsFormState extends State<MeasurementsForm> {
  late final _height = TextEditingController(text: widget.draft.height);
  late final _weight = TextEditingController(text: widget.draft.weight);
  late final _footLength = TextEditingController(text: widget.draft.footLength);

  @override
  void initState() {
    super.initState();
    for (final controller in [_height, _weight, _footLength]) {
      controller.addListener(_emit);
    }
  }

  void _emit() => widget.onChanged(
    ProfileDraft.measurements(
      height: _height.text,
      weight: _weight.text,
      footLength: _footLength.text,
    ),
  );

  @override
  void dispose() {
    for (final controller in [_height, _weight, _footLength]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final draft = widget.draft;
    final gap = SizedBox(height: context.sewlect.spacing.s8);

    Widget field(
      String label,
      TextEditingController controller,
      String input,
      MeasurementKind kind, {
      TextInputAction action = TextInputAction.next,
    }) => SewlectTextField(
      label: label,
      hint: l10n.onboardingOptional,
      controller: controller,
      error: widget.submitted
          ? BodyMeasurement.validateOptional(input, kind)?.text(l10n, kind)
          : null,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: action,
    );

    return SewlectSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field(
            l10n.onboardingHeightLabel,
            _height,
            draft.height,
            MeasurementKind.height,
          ),
          gap,
          field(
            l10n.onboardingWeightLabel,
            _weight,
            draft.weight,
            MeasurementKind.weight,
          ),
          gap,
          field(
            l10n.onboardingFootLengthLabel,
            _footLength,
            draft.footLength,
            MeasurementKind.footLength,
            action: TextInputAction.done,
          ),
        ],
      ),
    );
  }
}

class BudgetForm extends StatelessWidget {
  const new({required this.draft, required this.onChanged, super.key});

  final BudgetDraft draft;
  final ValueChanged<ProfileDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    final budget = BudgetScale.valueAt(draft.index);

    String valueLabel(int index) => switch (BudgetScale.valueAt(index)) {
      final amount? => l10n.onboardingEuroAmount(amount),
      null => l10n.onboardingNoLimit,
    };

    return SewlectSectionCard(
      title: l10n.onboardingBudgetHeading,
      trailing: budget == null
          ? Text(
              l10n.onboardingNoLimit,
              style: theme.text.title.copyWith(color: theme.colors.azure),
            )
          : SewlectPrice(budget, size: SewlectPriceSize.large),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SewlectTapeSlider(
            stops: BudgetScale.stops,
            index: draft.index,
            onChanged: (index) => onChanged(ProfileDraft.budget(index: index)),
            semanticLabel: l10n.onboardingBudgetHeading,
            valueLabelOf: valueLabel,
            startLabel: l10n.onboardingEuroAmount(BudgetScale.min),
            endLabel: l10n.onboardingNoLimit,
          ),
          SizedBox(height: theme.spacing.s4),
          ExcludeSemantics(
            excluding: budget == null,
            child: Visibility.maintain(
              visible: budget != null,
              child: Text(
                l10n.onboardingPieceCap(
                  budget == null ? 0 : BudgetScale.pieceCapFor(budget),
                ),
                style: theme.text.labelMuted,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StylesForm extends StatelessWidget {
  const new({
    required this.tags,
    required this.draft,
    required this.submitted,
    required this.onChanged,
    super.key,
  });

  final List<StyleTag> tags;
  final StylesDraft draft;
  final bool submitted;
  final ValueChanged<ProfileDraft> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final picked = draft.picked;

    void toggle(String tagId, bool selected) => onChanged(
      ProfileDraft.styles(
        picked: {
          for (final id in picked)
            if (id != tagId) id,
          if (selected) tagId,
        },
      ),
    );

    return SewlectSectionCard(
      title: l10n.onboardingStylesHeading,
      trailing: Text(
        l10n.onboardingStylesPicked(picked.length),
        style: theme.text.labelMuted,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: spacing.s4,
            children: [
              for (final tag in tags)
                SewlectChip.selectable(
                  label: tag.name,
                  selected: picked.contains(tag.id),
                  onChanged: (selected) => toggle(tag.id, selected),
                ),
            ],
          ),
          if (submitted && picked.isEmpty) ...[
            SizedBox(height: spacing.s8),
            Semantics(
              liveRegion: true,
              child: SewlectNotice(message: l10n.onboardingStylesRequired),
            ),
          ],
        ],
      ),
    );
  }
}
