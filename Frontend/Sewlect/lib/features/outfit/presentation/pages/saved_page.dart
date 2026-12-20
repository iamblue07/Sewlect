import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/outfit/domain/enums/saved_segment.dart';
import 'package:sewlect/features/outfit/domain/models/outfit.dart';
import 'package:sewlect/features/outfit/presentation/controllers/saved_list_controller.dart';
import 'package:sewlect/features/outfit/presentation/widgets/saved_header.dart';
import 'package:sewlect/features/outfit/presentation/widgets/saved_segment_view.dart';

class SavedPage extends ConsumerStatefulWidget {
  const new({
    required this.selected,
    required this.onOpenOutfit,
    required this.onBrowseFeed,
    super.key,
  });

  final bool selected;
  final ValueChanged<Outfit> onOpenOutfit;
  final VoidCallback onBrowseFeed;

  @override
  ConsumerState<SavedPage> createState() => _SavedPageState();
}

class _SavedPageState extends ConsumerState<SavedPage> {
  SavedSegment _segment = SavedSegment.saved;
  final Set<SavedSegment> _visited = {SavedSegment.saved};

  @override
  void didUpdateWidget(SavedPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected) {
      _refreshShown();
    }
  }

  void _show(SavedSegment segment) {
    final revisited = !_visited.add(segment);
    setState(() => _segment = segment);
    if (revisited) {
      _refreshShown();
    }
  }

  void _refreshShown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(
          ref
              .read(savedListControllerProvider(_segment).notifier)
              .refreshWhenShown(),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(savedListControllerProvider(_segment));

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SavedHeader(
            segment: _segment,
            count: list.value?.outfits.totalCount,
            onSegment: _show,
          ),
          Expanded(
            child: IndexedStack(
              index: _segment.index,
              sizing: StackFit.expand,
              children: [
                for (final segment in SavedSegment.values)
                  if (_visited.contains(segment))
                    SavedSegmentView(
                      key: ValueKey(segment),
                      segment: segment,
                      onOpenOutfit: widget.onOpenOutfit,
                      onBrowseFeed: widget.onBrowseFeed,
                    )
                  else
                    const SizedBox.shrink(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
