import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/features/profile/data/repositories/profile_repository_provider.dart';
import 'package:sewlect/features/profile/presentation/controllers/current_profile.dart';

part 'season_preference.g.dart';

/// Whether the person's outfits follow the current season, or null while the
/// profile isn't known. It reads the profile, so everywhere that shows it
/// agrees, and it writes it back.
@Riverpod(keepAlive: true)
class SeasonPreference extends _$SeasonPreference {
  bool _saving = false;

  @override
  bool? build() =>
      ref.watch(currentProfileProvider).value?.matchCurrentSeason;

  /// Switches the setting. The value changes at once and goes back if the
  /// server refuses, with the usual error toast. Anything asked while a
  /// change is being saved is ignored.
  Future<void> set({required bool on}) async {
    final current = ref.read(currentProfileProvider).value;
    if (current == null || _saving || current.matchCurrentSeason == on) {
      return;
    }
    _saving = true;
    final profiles = ref.read(currentProfileProvider.notifier);
    final toasts = ref.read(toastControllerProvider.notifier);
    profiles.apply(current.copyWith(matchCurrentSeason: on));
    try {
      final update = await ref
          .read(profileRepositoryProvider)
          .setMatchCurrentSeason(value: on);
      final latest = ref.read(currentProfileProvider).value ?? current;
      profiles.apply(
        latest.copyWith(
          matchCurrentSeason: update.profile.matchCurrentSeason,
        ),
      );
      if (update.feedCleared) {
        ref.read(seasonFeedClearsProvider.notifier).cleared();
        toasts.show(
          (l10n) => on ? l10n.seasonToastOn : l10n.seasonToastOff,
        );
      } else {
        toasts.show((l10n) => l10n.seasonToastSaved);
      }
    } on AppFailure catch (failure) {
      final latest = ref.read(currentProfileProvider).value ?? current;
      profiles.apply(
        latest.copyWith(matchCurrentSeason: current.matchCurrentSeason),
      );
      toasts.showFailure(failure);
    } finally {
      _saving = false;
    }
  }
}

/// Counts the times a change of the season setting threw the unseen feed
/// away. The feed watches it and starts again from the top.
@Riverpod(keepAlive: true)
class SeasonFeedClears extends _$SeasonFeedClears {
  @override
  int build() => 0;

  void cleared() => state++;
}
