import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tuning.dart';
import 'package:sewlect/features/feed/presentation/widgets/building_feed_view.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_skeleton.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedLoadingView extends StatefulWidget {
  /// [building] starts on the building view, for a feed that was reset on
  /// purpose and will take a while.
  const new({this.building = false, super.key});

  final bool building;

  @override
  State<FeedLoadingView> createState() => _FeedLoadingViewState();
}

class _FeedLoadingViewState extends State<FeedLoadingView> {
  Timer? _timer;
  late bool _building = widget.building;

  @override
  void initState() {
    super.initState();
    if (!_building) {
      _timer = Timer(FeedTuning.buildingDelay, () {
        if (mounted) {
          setState(() => _building = true);
        }
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: context.sewlectMotion.duration(SewlectDuration.medium),
      child: _building
          ? const BuildingFeedView(key: ValueKey('building'))
          : const FeedSkeleton(key: ValueKey('skeleton')),
    );
  }
}
