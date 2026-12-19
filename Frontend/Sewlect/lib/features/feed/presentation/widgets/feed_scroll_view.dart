import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';
import 'package:sewlect/features/feed/presentation/state/feed_tag_sway.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_floating_header.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_search_header.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedScrollView extends StatefulWidget {
  const new({
    required this.slivers,
    required this.onSearch,
    this.prompt,
    this.forSomeoneElse = false,
    this.busy = false,
    this.onReset,
    this.onSearchFocusChanged,
    this.seasonAction,
    this.accountAction,
    this.onRefresh,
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

  /// The season switch in the header. Only the browsing feed has one: a
  /// search's results don't follow the season.
  final Widget? seasonAction;
  final Widget? accountAction;

  /// Called when the list is pulled past the tape's threshold and let go. Null
  /// means the list can't be pulled to refresh.
  final VoidCallback? onRefresh;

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
  Widget build(BuildContext context) {
    final onRefresh = widget.onRefresh;
    final scroll = CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: onRefresh == null
          ? null
          : const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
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
            seasonAction: widget.seasonAction,
            accountAction: widget.accountAction,
          ),
        ),
        ...widget.slivers,
      ],
    );
    return FeedTagSwayScope(
      child: onRefresh == null
          ? scroll
          // A screen reader can't pull the tape, so the list offers the same
          // rebuild as an action.
          : Semantics(
              container: true,
              explicitChildNodes: true,
              label: context.l10n.feedListLabel,
              customSemanticsActions: {
                CustomSemanticsAction(label: context.l10n.feedRebuildAction):
                    onRefresh,
              },
              child: SewlectPullToRefresh(onRefresh: onRefresh, child: scroll),
            ),
    );
  }
}
