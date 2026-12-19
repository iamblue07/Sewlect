import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/riverpod/provider_retry.dart';
import 'package:sewlect/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:sewlect/features/profile/domain/enums/profile_section.dart';
import 'package:sewlect/features/profile/domain/models/style_tag.dart';
import 'package:sewlect/features/profile/domain/models/user_profile.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_account.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';
import 'package:sewlect/features/profile/presentation/controllers/season_preference.dart';
import 'package:sewlect/features/profile/presentation/state/profile_draft.dart';
import 'package:sewlect/features/profile/presentation/state/profile_edit_state.dart';

part 'profile_edit_controller.g.dart';

@Riverpod(retry: noAutomaticRetry)
class ProfileEditController extends _$ProfileEditController {
  @override
  Future<ProfileEditState> build(ProfileSection section) async {
    final repository = ref.watch(profileRepositoryProvider);
    final profile = await ref.read(currentProfileProvider.future);
    if (profile == null) {
      throw const AppFailure.unauthenticated();
    }
    final tags = section == ProfileSection.styles
        ? await repository.getStyleTags()
        : const <StyleTag>[];
    final draft = ProfileDraft.of(section, profile);
    return ProfileEditState(
      profile: profile,
      saved: draft,
      draft: draft,
      tags: tags,
    );
  }

  void change(ProfileDraft draft) {
    final current = state.value;
    if (current == null || current.saving || current.draft == draft) {
      return;
    }
    state = AsyncData(current.copyWith(draft: draft, failure: null));
  }

  Future<bool> save() async {
    final current = state.value;
    if (current == null || current.saving || !current.changed) {
      return false;
    }
    final draft = current.draft;
    if (!draft.isValid) {
      state = AsyncData(current.copyWith(submitted: true));
      return false;
    }
    final saving = current.copyWith(
      submitted: true,
      saving: true,
      failure: null,
    );
    state = AsyncData(saving);
    final repository = ref.read(profileRepositoryProvider);
    final profiles = ref.read(currentProfileProvider.notifier);
    final account = ref.read(currentAccountProvider.notifier);
    final toasts = ref.read(toastControllerProvider.notifier);
    final restarts = ref.read(feedRestartsProvider.notifier);
    try {
      final UserProfile updated;
      var feedCleared = false;
      if (draft is StylesDraft) {
        updated = current.profile.copyWith(
          styleTags: await repository.replaceStylePreferences(
            draft.picked.toList(),
          ),
        );
        // Against what the profile holds now, which another screen may have
        // changed since this one opened.
        final latest = ref.read(currentProfileProvider).value;
        feedCleared = !_sameStyles(latest ?? current.profile, draft.picked);
      } else {
        final update = await repository.updateProfile(
          draft.changesFrom(current.profile),
        );
        updated = update.profile;
        feedCleared = update.feedCleared;
      }
      profiles.apply(updated);
      if (draft is DetailsDraft) {
        unawaited(account.refresh());
      }
      switch (draft) {
        case BudgetDraft() when feedCleared:
          restarts.restarted();
          toasts.show((l10n) => l10n.profileBudgetFeedRestarted);
        case BudgetDraft():
          toasts.show((l10n) => l10n.profileBudgetFeedLater);
        case StylesDraft() when feedCleared:
          restarts.restarted();
          toasts.show((l10n) => l10n.profileStylesFeedRestarted);
        case _:
          toasts.show((l10n) => l10n.profileSaved);
      }
      if (ref.mounted) {
        state = AsyncData(
          saving.copyWith(profile: updated, saved: draft, saving: false),
        );
      }
      return true;
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        state = AsyncData(saving.copyWith(saving: false, failure: failure));
      }
      return false;
    }
  }

  static bool _sameStyles(UserProfile profile, Set<String> picked) {
    final before = {for (final tag in profile.styleTags) tag.id};
    return before.length == picked.length && before.containsAll(picked);
  }
}
