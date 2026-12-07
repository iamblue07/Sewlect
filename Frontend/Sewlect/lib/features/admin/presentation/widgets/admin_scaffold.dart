import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

/// The frame every admin page shares: a header, then the page under it.
class AdminScaffold extends StatelessWidget {
  const new({
    required this.title,
    required this.onBack,
    required this.child,
    this.action,
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final Widget child;

  /// A small action in the header's trailing corner.
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            alignment: Alignment.centerRight,
            children: [
              SewlectPageHeader(
                title: title,
                backLabel: context.l10n.adminBack,
                onBack: onBack,
              ),
              if (action case final action?)
                Padding(
                  padding: EdgeInsets.only(right: spacing.screenGutter),
                  child: action,
                ),
            ],
          ),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A scrolling column with the page gutters, optionally pull to refresh.
class AdminScroll extends StatelessWidget {
  const new({required this.children, this.onRefresh, super.key});

  final List<Widget> children;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    final list = ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        spacing.screenGutter,
        spacing.s12,
        spacing.screenGutter,
        spacing.s16 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        for (final (index, child) in children.indexed) ...[
          if (index > 0) SizedBox(height: spacing.s16),
          child,
        ],
      ],
    );
    final refresh = onRefresh;
    return refresh == null
        ? list
        : RefreshIndicator(onRefresh: refresh, child: list);
  }
}
