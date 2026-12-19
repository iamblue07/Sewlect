import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/profile/presentation/controllers/season_preference.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The small switch for "match the current season". It reads like a filter
/// that is applied: selected with a check when on. It shows nothing until the
/// profile is known, so it never flashes the wrong state.
class SeasonToggleChip extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on = ref.watch(seasonPreferenceProvider);
    if (on == null) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    return SewlectChip.toggle(
      label: l10n.seasonChipLabel,
      semanticLabel: l10n.seasonChipSemantics,
      selected: on,
      onChanged: (value) => unawaited(
        ref.read(seasonPreferenceProvider.notifier).set(on: value),
      ),
    );
  }
}
