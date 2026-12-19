import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/feed/domain/models/search_prompt.dart';
import 'package:sewlect/features/feed/presentation/widgets/feed_header.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class FeedSearchHeader extends StatefulWidget {
  const new({
    required this.onSearch,
    required this.onFocusChanged,
    this.prompt,
    this.forSomeoneElse = false,
    this.busy = false,
    this.onReset,
    this.seasonAction,
    this.accountAction,
    super.key,
  });

  final void Function(SearchPrompt prompt, {required bool forSomeoneElse})
  onSearch;
  final ValueChanged<bool> onFocusChanged;
  final SearchPrompt? prompt;
  final bool forSomeoneElse;
  final bool busy;
  final VoidCallback? onReset;
  final Widget? seasonAction;
  final Widget? accountAction;

  @override
  State<FeedSearchHeader> createState() => _FeedSearchHeaderState();
}

class _FeedSearchHeaderState extends State<FeedSearchHeader>
    with WidgetsBindingObserver {
  late final TextEditingController _text = TextEditingController(
    text: widget.prompt?.value,
  );
  final FocusNode _field = FocusNode();
  late bool _forSomeoneElse = widget.forSomeoneElse;
  bool _focused = false;
  double _keyboardInset = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _text.dispose();
    _field.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    final inset = View.maybeOf(context)?.viewInsets.bottom ?? 0;
    final closed = _keyboardInset > 0 && inset == 0;
    _keyboardInset = inset;
    if (closed && _field.hasFocus) {
      _field.unfocus();
    }
  }

  void _onFocusChange(bool focused) {
    setState(() {
      _focused = focused;
      final prompt = widget.prompt;
      if (!focused && prompt != null) {
        _text.text = prompt.value;
        _forSomeoneElse = widget.forSomeoneElse;
      }
    });
    widget.onFocusChanged(focused);
  }

  void _submit(String input) {
    final prompt = SearchPrompt.tryParse(input);
    if (prompt == null) {
      return;
    }
    final forSomeoneElse = _forSomeoneElse;
    _field.unfocus();
    if (widget.prompt == null) {
      _text.clear();
      setState(() => _forSomeoneElse = false);
    }
    widget.onSearch(prompt, forSomeoneElse: forSomeoneElse);
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final l10n = context.l10n;

    Widget choice(String label, {required bool forSomeoneElse}) =>
        SewlectChip.selectable(
          label: label,
          selected: _forSomeoneElse == forSomeoneElse,
          onChanged: (_) => setState(() => _forSomeoneElse = forSomeoneElse),
        );

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: _onFocusChange,
      child: TextFieldTapRegion(
        child: GlassSurface(
          tier: GlassTier.floating,
          outline: BottomRoundedOutline(theme.radii.panel),
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            bottom: spacing.s12,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FeedHeader(
                showTitle: widget.prompt == null,
                seasonAction: widget.seasonAction,
                accountAction: widget.accountAction,
              ),
              SizedBox(height: spacing.s12),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: spacing.screenGutter),
                child: SewlectSearchBar(
                  controller: _text,
                  focusNode: _field,
                  hint: _forSomeoneElse
                      ? l10n.feedSearchHintSomeoneElse
                      : l10n.feedSearchHint,
                  fieldLabel: l10n.feedSearchField,
                  maxLength: SearchPrompt.maxLength,
                  onSubmit: _submit,
                  resetLabel: l10n.feedSearchBackToFeed,
                  onReset: widget.onReset,
                  busy: widget.busy,
                  busyLabel: l10n.feedSearching,
                ),
              ),
              if (_focused)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    spacing.screenGutter,
                    spacing.s4,
                    spacing.screenGutter,
                    0,
                  ),
                  child: Wrap(
                    spacing: spacing.s8,
                    children: [
                      choice(l10n.feedSearchForMe, forSomeoneElse: false),
                      choice(
                        l10n.feedSearchForSomeoneElse,
                        forSomeoneElse: true,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
