import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entry.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tag_sway.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_sliver_list.dart';

class FeedList extends StatelessWidget {
  const new({
    required this.entries,
    required this.onNearEnd,
    required this.onOpen,
    required this.hasSwung,
    required this.onSwung,
    required this.onToggleLike,
    required this.onToggleSave,
    required this.onShare,
    this.header,
    this.footer,
    super.key,
  });

  final List<FeedEntry> entries;
  final VoidCallback onNearEnd;
  final ValueChanged<FeedEntry> onOpen;
  final bool Function(String outfitId) hasSwung;
  final ValueChanged<String> onSwung;
  final ValueChanged<String> onToggleLike;
  final ValueChanged<String> onToggleSave;
  final ValueChanged<String> onShare;
  final Widget? header;
  final Widget? footer;

  @override
  Widget build(BuildContext context) => FeedTagSwayScope(
    child: CustomScrollView(
      slivers: [
        FeedSliverList(
          entries: entries,
          onNearEnd: onNearEnd,
          onOpen: onOpen,
          hasSwung: hasSwung,
          onSwung: onSwung,
          onToggleLike: onToggleLike,
          onToggleSave: onToggleSave,
          onShare: onShare,
          header: header,
          footer: footer,
        ),
      ],
    ),
  );
}
