import 'package:material_ui/material_ui.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_floating_header.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_search_header.dart';

class FeedScrollView extends StatefulWidget {
  const new({
    required this.slivers,
    required this.onSearch,
    this.prompt,
    this.forSomeoneElse = false,
    this.busy = false,
    this.onReset,
    this.onSearchFocusChanged,
    super.key,
  });

  final List<Widget> slivers;
  final void Function(SearchPrompt prompt, {required bool forSomeoneElse})
  onSearch;
  final SearchPrompt? prompt;
  final bool forSomeoneElse;
  final bool busy;
  final VoidCallback? onReset;
  final ValueChanged<bool>? onSearchFocusChanged;

  @override
  State<FeedScrollView> createState() => _FeedScrollViewState();
}

class _FeedScrollViewState extends State<FeedScrollView> {
  bool _searchFocused = false;

  void _onSearchFocusChanged(bool focused) {
    setState(() => _searchFocused = focused);
    widget.onSearchFocusChanged?.call(focused);
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      FeedFloatingHeader(
        pinned: _searchFocused,
        child: FeedSearchHeader(
          onSearch: widget.onSearch,
          onFocusChanged: _onSearchFocusChanged,
          prompt: widget.prompt,
          forSomeoneElse: widget.forSomeoneElse,
          busy: widget.busy,
          onReset: widget.onReset,
        ),
      ),
      ...widget.slivers,
    ],
  );
}
