import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/onboarding/domain/enums/onboarding_step.dart';
import 'package:sewlect/features/onboarding/presentation/controllers/profile_step_controller.dart';
import 'package:sewlect/features/onboarding/presentation/state/onboarding_message_text.dart';
import 'package:sewlect/features/onboarding/presentation/state/photo_candidate.dart';
import 'package:sewlect/features/onboarding/presentation/state/profile_step_state.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/birth_date_input_formatter.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/catalog_picker.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/model_rail.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/onboarding_block.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/onboarding_scaffold.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/own_photo_panel.dart';
import 'package:sewlect/features/onboarding/presentation/widgets/step_load_failure.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OnboardingProfilePage extends ConsumerWidget {
  const new({required this.onContinue, super.key});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final step = ref.watch(profileStepControllerProvider);
    final controller = ref.read(profileStepControllerProvider.notifier);
    final value = step.value;

    Future<void> submit() async {
      if (await controller.submit() && context.mounted) {
        onContinue();
      }
    }

    return OnboardingScaffold(
      step: OnboardingStep.profile,
      title: l10n.onboardingProfileTitle,
      lead: l10n.onboardingProfileLead,
      body: switch (step) {
        AsyncValue(:final value?) => _ProfileForm(state: value),
        AsyncValue(:final error?) => StepLoadFailure(
          error: error,
          retrying: step.isLoading,
          onRetry: () => ref.invalidate(profileStepControllerProvider),
        ),
        _ => SewlectProgressBar(
          value: null,
          semanticLabel: l10n.onboardingLoading,
        ),
      },
      footer: value == null
          ? null
          : SewlectButton.primary(
              label: l10n.onboardingContinue,
              busy: value.saving,
              busyLabel: l10n.onboardingSaving,
              expand: true,
              onPressed: () => unawaited(submit()),
            ),
    );
  }
}

class _ProfileForm extends ConsumerStatefulWidget {
  const new({required this.state});

  final ProfileStepState state;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  late final TextEditingController _name;
  late final TextEditingController _birthDate;
  late final TextEditingController _height;
  late final TextEditingController _weight;
  late final TextEditingController _footLength;

  ProfileStepController get _controller =>
      ref.read(profileStepControllerProvider.notifier);

  @override
  void initState() {
    super.initState();
    final details = widget.state.details;
    _name = _field(details.name, (text) => _controller.changeName(text));
    _birthDate = _field(
      details.birthDate,
      (text) => _controller.changeBirthDate(text),
    );
    _height = _field(details.height, (text) => _controller.changeHeight(text));
    _weight = _field(details.weight, (text) => _controller.changeWeight(text));
    _footLength = _field(
      details.footLength,
      (text) => _controller.changeFootLength(text),
    );
  }

  TextEditingController _field(String initial, ValueChanged<String> onChanged) {
    final controller = TextEditingController(text: initial);
    controller.addListener(() => onChanged(controller.text));
    return controller;
  }

  @override
  void dispose() {
    for (final controller in [
      _name,
      _birthDate,
      _height,
      _weight,
      _footLength,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final details = state.details;
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    const decimal = TextInputType.numberWithOptions(decimal: true);
    final formMessage = details.formMessage;
    final saving = state.saving;

    Widget gap() => SizedBox(height: spacing.s8);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OnboardingBlock(
          heading: l10n.onboardingAboutTitle,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SewlectTextField(
                label: l10n.onboardingNameLabel,
                controller: _name,
                error: details.nameMessage?.text(l10n),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
              ),
              gap(),
              SewlectTextField(
                label: l10n.onboardingBirthDateLabel,
                hint: l10n.onboardingBirthDateHint,
                controller: _birthDate,
                error: details.birthDateMessage?.text(l10n),
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                inputFormatters: [BirthDateInputFormatter()],
              ),
              SizedBox(height: spacing.s16),
              CatalogPicker(
                selected: state.selectedSex,
                locked: state.sexLocked,
                missing: state.catalogMissing,
                onChanged: saving ? null : _controller.chooseSex,
              ),
              SizedBox(height: spacing.s16),
              SewlectTextField(
                label: l10n.onboardingHeightLabel,
                hint: l10n.onboardingOptional,
                controller: _height,
                error: details.heightMessage?.text(l10n),
                keyboardType: decimal,
                textInputAction: TextInputAction.next,
              ),
              gap(),
              SewlectTextField(
                label: l10n.onboardingWeightLabel,
                hint: l10n.onboardingOptional,
                controller: _weight,
                error: details.weightMessage?.text(l10n),
                keyboardType: decimal,
                textInputAction: TextInputAction.next,
              ),
              gap(),
              SewlectTextField(
                label: l10n.onboardingFootLengthLabel,
                hint: l10n.onboardingOptional,
                controller: _footLength,
                error: details.footLengthMessage?.text(l10n),
                keyboardType: decimal,
                textInputAction: TextInputAction.done,
              ),
              if (formMessage != null) ...[
                gap(),
                Semantics(
                  liveRegion: true,
                  child: SewlectNotice(message: formMessage.text(l10n)),
                ),
              ],
            ],
          ),
        ),
        OnboardingBlock(
          heading: l10n.onboardingPhotoHeading,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                state.selectedSex == null
                    ? l10n.onboardingPhotoNeedsCatalog
                    : l10n.onboardingPhotoExplanation,
                style: theme.text.bodyMuted,
              ),
              if (state.selectedSex != null || state.ownPhoto != null) ...[
                SizedBox(height: spacing.s12),
                ModelRail(
                  models: state.models,
                  selectedModel: switch (state.candidate) {
                    ModelPhotoCandidate(:final model) => model,
                    _ => null,
                  },
                  ownPhoto: state.ownPhoto,
                  ownPhotoSelected: state.candidate is OwnPhotoCandidate,
                  onModelSelected: _controller.selectModel,
                  onOwnPhotoSelected: _controller.selectOwnPhoto,
                ),
              ],
              if (state.photoMissing) ...[
                gap(),
                Semantics(
                  liveRegion: true,
                  child: SewlectNotice(message: l10n.onboardingPhotoRequired),
                ),
              ],
            ],
          ),
        ),
        OnboardingBlock(
          heading: l10n.onboardingUploadHeading,
          child: OwnPhotoPanel(
            preparing: state.preparingPhoto,
            onPick: saving
                ? null
                : (source) => unawaited(_controller.pickOwnPhoto(source)),
          ),
        ),
      ],
    );
  }
}
