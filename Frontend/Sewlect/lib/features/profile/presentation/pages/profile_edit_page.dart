import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure_messages.dart';
import 'package:sewlect/core/error/failure_error_state.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/domain/enums/profile_section.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';
import 'package:sewlect/features/profile/presentation/controllers/profile_edit_controller.dart';
import 'package:sewlect/features/profile/presentation/state/profile_draft.dart';
import 'package:sewlect/features/profile/presentation/state/profile_edit_state.dart';
import 'package:sewlect/features/profile/presentation/widgets/profile_edit_forms.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class ProfileEditPage extends ConsumerWidget {
  const new({required this.section, required this.onDone, super.key});

  final ProfileSection section;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;
    final provider = profileEditControllerProvider(section);
    final edit = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final value = edit.value;
    final changed = value?.changed ?? false;
    final saving = value?.saving ?? false;

    Future<void> save() async {
      FocusManager.instance.primaryFocus?.unfocus();
      if (await controller.save() && context.mounted) {
        onDone();
      }
    }

    void back() {
      if (saving) {
        return;
      }
      if (changed) {
        unawaited(_confirmDiscard(context));
      } else {
        onDone();
      }
    }

    Widget centered(Widget child) => Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(spacing.screenGutter),
        child: child,
      ),
    );

    return PopScope(
      canPop: !changed && !saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          back();
        }
      },
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SewlectPageHeader(
              title: switch (section) {
                ProfileSection.details => l10n.profileDetailsTitle,
                ProfileSection.measurements => l10n.profileMeasurementsTitle,
                ProfileSection.budget => l10n.profileBudgetTitle,
                ProfileSection.styles => l10n.profileStylesTitle,
              },
              backLabel: l10n.profileBack,
              onBack: back,
            ),
            Expanded(
              child: switch (edit) {
                AsyncValue(:final value?) => SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    spacing.screenGutter,
                    spacing.s12,
                    spacing.screenGutter,
                    spacing.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _form(value, controller.change),
                      if (value.failure case final failure?) ...[
                        SizedBox(height: spacing.s12),
                        Semantics(
                          liveRegion: true,
                          child: SewlectNotice(
                            message: failure.userMessage(l10n),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                AsyncValue(:final error?) => centered(
                  FailureErrorState(
                    error: error,
                    retrying: edit.isLoading,
                    onRetry: () {
                      ref
                        ..invalidate(currentProfileProvider)
                        ..invalidate(provider);
                    },
                  ),
                ),
                _ => centered(
                  SewlectProgressBar(
                    value: null,
                    semanticLabel: l10n.profileLoading,
                  ),
                ),
              },
            ),
            if (value != null)
              Padding(
                padding: EdgeInsets.fromLTRB(
                  spacing.screenGutter,
                  spacing.s8,
                  spacing.screenGutter,
                  spacing.s16 + MediaQuery.paddingOf(context).bottom,
                ),
                child: SewlectButton.primary(
                  label: l10n.profileSave,
                  busy: saving,
                  busyLabel: l10n.profileSaving,
                  expand: true,
                  onPressed: changed ? () => unawaited(save()) : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _form(ProfileEditState state, ValueChanged<ProfileDraft> onChanged) =>
      switch (state.draft) {
        final DetailsDraft draft => DetailsForm(
          draft: draft,
          submitted: state.submitted,
          onChanged: onChanged,
        ),
        final MeasurementsDraft draft => MeasurementsForm(
          draft: draft,
          submitted: state.submitted,
          onChanged: onChanged,
        ),
        final BudgetDraft draft => BudgetForm(
          draft: draft,
          onChanged: onChanged,
        ),
        final StylesDraft draft => StylesForm(
          tags: state.tags,
          draft: draft,
          submitted: state.submitted,
          onChanged: onChanged,
        ),
      };

  Future<void> _confirmDiscard(BuildContext context) async {
    final l10n = context.l10n;
    final discard = await showSewlectSheet<bool>(
      context: context,
      useRootNavigator: true,
      builder: (sheet) => SewlectSheet(
        primary: SewlectSheetAction(
          label: l10n.profileDiscard,
          danger: true,
          onPressed: () => Navigator.of(sheet).pop(true),
        ),
        secondary: SewlectSheetAction(
          label: l10n.profileKeepEditing,
          onPressed: () => Navigator.of(sheet).pop(false),
        ),
        child: Text(
          l10n.profileDiscardTitle,
          style: sheet.sewlect.text.titleSmall,
          textAlign: TextAlign.center,
        ),
      ),
    );
    if ((discard ?? false) && context.mounted) {
      onDone();
    }
  }
}
