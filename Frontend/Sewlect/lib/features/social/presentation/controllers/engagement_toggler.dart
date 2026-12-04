import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/features/social/data/repositories/interaction_repository_provider.dart';
import 'package:sewlect/features/social/domain/models/engagement.dart';
import 'package:sewlect/features/social/presentation/controllers/engagement_toggle.dart';

typedef EngagementReader = Engagement? Function(String outfitId);
typedef EngagementWriter = void Function(
  String outfitId,
  Engagement Function(Engagement) change,
);

class EngagementToggler {
  new({required this.ref, required this.read, required this.write});

  final Ref ref;
  final EngagementReader read;
  final EngagementWriter write;
  final Set<(String, EngagementToggle)> _inFlight = {};

  Future<void> toggle(String outfitId, EngagementToggle toggle) async {
    final key = (outfitId, toggle);
    if (_inFlight.contains(key)) {
      return;
    }
    final before = read(outfitId);
    if (before == null) {
      return;
    }
    _inFlight.add(key);
    final target = !toggle.isOn(before);
    write(outfitId, (engagement) => toggle.apply(engagement, on: target));
    try {
      final repository = ref.read(interactionRepositoryProvider);
      final server = await switch (toggle) {
        EngagementToggle.like => repository.setLiked(outfitId, liked: target),
        EngagementToggle.save => repository.setSaved(outfitId, saved: target),
      };
      if (ref.mounted) {
        write(outfitId, (engagement) => toggle.merge(engagement, server));
      }
    } on AppFailure catch (error) {
      if (ref.mounted) {
        write(outfitId, (engagement) => toggle.revert(engagement, before));
        ref.read(toastControllerProvider.notifier).showFailure(error);
      }
    } finally {
      _inFlight.remove(key);
    }
  }
}
