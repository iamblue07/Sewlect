import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/l10n/l10n_context.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/features/outfit/domain/models/alternative.dart';
import 'package:sewlect/features/outfit/domain/models/outfit_item.dart';
import 'package:sewlect/features/outfit/domain/models/rail.dart';
import 'package:sewlect/features/outfit/domain/models/refine_prompt.dart';
import 'package:sewlect/features/outfit/presentation/state/piece_target.dart';
import 'package:sewlect/features/outfit/presentation/state/quick_refinement.dart';
import 'package:sewlect/features/outfit/presentation/state/rail_refinement.dart';
import 'package:sewlect/features/outfit/presentation/widgets/garment_role_presentation.dart';
import 'package:sewlect/features/outfit/presentation/widgets/piece_image.dart';
import 'package:sewlect/features/outfit/presentation/widgets/quick_refinement_presentation.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class OutfitRailView extends StatefulWidget {
  const new({
    required this.rail,
    required this.rowHeight,
    required this.railWidth,
    required this.pieceWidth,
    required this.tinted,
    required this.railsLoaded,
    required this.railsFailure,
    required this.expanded,
    required this.loadingMore,
    required this.menuOpen,
    required this.refinement,
    required this.onOpenPiece,
    required this.onSeeMore,
    required this.onRetryRails,
    required this.onOpenMenu,
    required this.onCloseMenu,
    required this.onQuickRefinement,
    required this.onDescribe,
    required this.onClearRefinement,
    super.key,
  });

  final Rail rail;
  final double rowHeight;
  final double railWidth;
  final double pieceWidth;
  final bool tinted;
  final bool railsLoaded;
  final AppFailure? railsFailure;
  final bool expanded;
  final bool loadingMore;
  final bool menuOpen;
  final RailRefinement? refinement;
  final ValueChanged<PieceTarget> onOpenPiece;
  final VoidCallback onSeeMore;
  final VoidCallback onRetryRails;
  final VoidCallback onOpenMenu;
  final VoidCallback onCloseMenu;
  final ValueChanged<QuickRefinement> onQuickRefinement;
  final ValueChanged<RefinePrompt> onDescribe;
  final VoidCallback onClearRefinement;

  @override
  State<OutfitRailView> createState() => _OutfitRailViewState();
}

class _OutfitRailViewState extends State<OutfitRailView>
    with WidgetsBindingObserver {
  final ScrollController _scroll = ScrollController();
  final TextEditingController _text = TextEditingController();
  final FocusNode _focus = FocusNode();
  final GlobalKey _panelKey = GlobalKey();
  Timer? _settle;
  bool _instantClose = false;

  bool get _refining => widget.refinement?.loading ?? false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChanged);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _settle?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _focus
      ..removeListener(_onFocusChanged)
      ..dispose();
    _text.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (_focus.hasFocus) {
      _scheduleReveal();
    }
  }

  @override
  void didUpdateWidget(OutfitRailView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.menuOpen && widget.menuOpen) {
      _instantClose = false;
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToStart());
    } else if (oldWidget.menuOpen && !widget.menuOpen) {
      _focus.unfocus();
      final spec = context.sewlect.rail;
      final panelWidth = spec.panelWidthFor(oldWidget.railWidth);
      final scrolledPast =
          _scroll.hasClients &&
          _scroll.offset >=
              spec.settledOffsetFor(panelWidth) - spec.snapTolerance;
      _instantClose = scrolledPast;
      if (scrolledPast) {
        _scroll.position.correctBy(-(panelWidth - spec.bubbleWidth));
      }
    }
  }

  void _onFocusChanged() {
    if (_focus.hasFocus) {
      _scheduleReveal();
    }
  }

  void _scheduleReveal() {
    _settle?.cancel();
    _settle = Timer(context.sewlect.rail.keyboardSettleDelay, _reveal);
  }

  void _reveal() {
    if (!mounted || !_focus.hasFocus) {
      return;
    }
    final panel = _panelKey.currentContext?.findRenderObject();
    if (panel is! RenderBox || !panel.attached || !panel.hasSize) {
      return;
    }
    final motion = context.sewlectMotion;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    panel.showOnScreen(
      rect: Rect.fromLTWH(0, 0, panel.size.width, panel.size.height + keyboard),
      duration: motion.duration(SewlectDuration.medium),
      curve: motion.curve,
    );
  }

  void _scrollToStart() {
    if (!mounted || !_scroll.hasClients || _scroll.offset == 0) {
      return;
    }
    final motion = context.sewlectMotion;
    _scroll.animateTo(
      0,
      duration: motion.duration(SewlectDuration.medium),
      curve: motion.curve,
    );
  }

  bool _onScrollEnd(ScrollEndNotification notification) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.horizontal ||
        !widget.menuOpen) {
      return false;
    }
    final spec = context.sewlect.rail;
    final settled = spec.settledOffsetFor(spec.panelWidthFor(widget.railWidth));
    if (notification.metrics.pixels >= settled - spec.snapTolerance) {
      widget.onCloseMenu();
    }
    return false;
  }

  void _send() {
    if (_refining || RefinePrompt.validate(_text.text) != null) {
      return;
    }
    _focus.unfocus();
    widget.onDescribe(RefinePrompt(_text.text));
  }

  String _refinementText(AppLocalizations l10n, RefinementSource source) =>
      switch (source) {
        QuickRefinementSource(:final refinement) => refinement.label(l10n),
        DescribedRefinementSource(:final text) => text,
      };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spec = context.sewlect.rail;
    final rail = widget.rail;
    final role = rail.role;
    final current = rail.current;
    final refinement = widget.refinement;
    final emptyTitle = switch (role) {
      GarmentRole.outerwear => l10n.outfitAddOuterwear,
      _ => l10n.outfitAddAccessory,
    };
    final roleTitle = current == null ? emptyTitle : role.title(l10n);

    return NotificationListener<ScrollEndNotification>(
      onNotification: _onScrollEnd,
      child: RailRow(
        height: widget.rowHeight,
        title: widget.menuOpen
            ? l10n.outfitMenuTitle(role.title(l10n).toLowerCase())
            : roleTitle,
        subtitle: widget.menuOpen ? null : current?.productName,
        priceLabel: current == null || widget.menuOpen
            ? null
            : SewlectPrice.format(current.basePrice),
        trailing: refinement == null ? null : _refinementChip(l10n, refinement),
        tinted: widget.tinted,
        controller: _scroll,
        onOverscrollAtStart: widget.railsLoaded ? widget.onOpenMenu : null,
        children: [
          RailMenuSlot(
            open: widget.menuOpen,
            panelWidth: spec.panelWidthFor(widget.railWidth),
            instant: _instantClose,
            bubble: RailBubble(
              label: l10n.outfitAiBubble,
              semanticLabel: l10n.outfitRefineWithAi,
              onPressed: widget.railsLoaded ? widget.onOpenMenu : null,
            ),
            panel: KeyedSubtree(key: _panelKey, child: _panel(l10n, role)),
          ),
          if (current == null)
            RailEmptyTile(
              icon: role.icon,
              label: emptyTitle,
              width: widget.pieceWidth,
            )
          else
            _CurrentTile(
              item: current,
              rail: rail,
              width: widget.pieceWidth,
              onOpen: widget.onOpenPiece,
            ),
          ..._alternativeTiles(l10n),
        ],
      ),
    );
  }

  Widget _refinementChip(AppLocalizations l10n, RailRefinement refinement) {
    final text = _refinementText(l10n, refinement.source);
    return SewlectChip.removable(
      label: l10n.outfitRefinementLabel(text),
      semanticLabel: l10n.outfitRefinementClear(text),
      onPressed: widget.onClearRefinement,
    );
  }

  Widget _panel(AppLocalizations l10n, GarmentRole role) {
    final refining = _refining;
    return RailAiPanel(
      chips: [
        for (final quick in QuickRefinement.forRole(role))
          SewlectChip.action(
            label: quick.label(l10n),
            onPressed: refining ? null : () => widget.onQuickRefinement(quick),
          ),
      ],
      field: SewlectTextField(
        label: l10n.outfitRefineDescribe,
        controller: _text,
        focusNode: _focus,
        enabled: !refining,
        textInputAction: TextInputAction.send,
        inputFormatters: [
          LengthLimitingTextInputFormatter(RefinePrompt.maxLength),
        ],
        onSubmitted: (_) => _send(),
      ),
      send: ValueListenableBuilder<TextEditingValue>(
        valueListenable: _text,
        builder: (context, value, _) => RailSendButton(
          semanticLabel: l10n.outfitRefineSend,
          onPressed: refining || RefinePrompt.validate(value.text) != null
              ? null
              : _send,
        ),
      ),
    );
  }

  List<Widget> _alternativeTiles(AppLocalizations l10n) {
    final spec = context.sewlect.rail;
    final rail = widget.rail;
    final refinement = widget.refinement;
    final width = widget.pieceWidth;

    if (widget.railsFailure != null) {
      return [_RailsFailure(width: width * 1.5, onRetry: widget.onRetryRails)];
    }
    if (refinement != null) {
      if (refinement.loading) {
        return [
          for (var index = 0; index < spec.placeholderCount; index++)
            RailSkeletonTile(
              width: width,
              busyLabel: index == 0 ? l10n.outfitRefining : null,
            ),
        ];
      }
      if (refinement.alternatives.isEmpty) {
        return [
          RailMessageTile(
            message: l10n.outfitRefineNothing,
            width: width * spec.messageWidthFactor,
          ),
        ];
      }
      return [
        for (final alternative in refinement.alternatives)
          _AlternativeTile(
            alternative: alternative,
            rail: rail,
            width: width,
            onOpen: widget.onOpenPiece,
          ),
      ];
    }
    if (!widget.railsLoaded) {
      return [
        for (var index = 0; index < spec.placeholderCount; index++)
          SizedBox(
            width: width,
            child: const SewlectSkeleton.box(height: double.infinity),
          ),
      ];
    }
    return [
      for (final alternative in rail.alternatives)
        _AlternativeTile(
          alternative: alternative,
          rail: rail,
          width: width,
          onOpen: widget.onOpenPiece,
        ),
      if (!widget.expanded && rail.alternatives.isNotEmpty)
        Center(
          child: SewlectChip.action(
            label: widget.loadingMore
                ? l10n.outfitSeeingMore
                : l10n.outfitSeeMore,
            onPressed: widget.loadingMore ? null : widget.onSeeMore,
          ),
        ),
    ];
  }
}

class _CurrentTile extends StatelessWidget {
  const new({
    required this.item,
    required this.rail,
    required this.width,
    required this.onOpen,
  });

  final OutfitItem item;
  final Rail rail;
  final double width;
  final ValueChanged<PieceTarget> onOpen;

  static const Set<GarmentRole> _removable = {
    GarmentRole.outerwear,
    GarmentRole.accessory,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = SewlectPrice.format(item.basePrice);
    final name = item.productName ?? l10n.outfitUnnamedPiece;
    return RailTile(
      photo: PieceImage(
        role: item.role,
        productId: item.productId,
        imageUrl: item.imageUrl,
        name: item.productName,
      ),
      priceLabel: price,
      semanticLabel: l10n.outfitCurrentPieceLabel(name, price),
      currentLabel: l10n.outfitOnLook,
      unavailableLabel: item.available ? null : l10n.outfitPieceUnavailable,
      width: width,
      onPressed: () => onOpen(
        PieceTarget(
          productId: item.productId,
          role: item.role,
          itemId: item.itemId,
          productName: item.productName,
          imageUrl: item.imageUrl,
          basePrice: item.basePrice,
          available: item.available,
          action: rail.removable && _removable.contains(item.role)
              ? PieceAction.remove
              : PieceAction.none,
        ),
      ),
    );
  }
}

class _AlternativeTile extends StatelessWidget {
  const new({
    required this.alternative,
    required this.rail,
    required this.width,
    required this.onOpen,
  });

  final Alternative alternative;
  final Rail rail;
  final double width;
  final ValueChanged<PieceTarget> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final price = SewlectPrice.format(alternative.basePrice);
    final name = alternative.productName ?? l10n.outfitUnnamedPiece;
    return RailTile(
      photo: PieceImage(
        role: rail.role,
        productId: alternative.productId,
        imageUrl: alternative.imageUrl,
        name: alternative.productName,
      ),
      priceLabel: price,
      semanticLabel: l10n.outfitPieceLabel(name, price),
      width: width,
      onPressed: () => onOpen(
        PieceTarget(
          productId: alternative.productId,
          role: rail.role,
          itemId: rail.itemId,
          productName: alternative.productName,
          imageUrl: alternative.imageUrl,
          basePrice: alternative.basePrice,
          action: rail.current == null
              ? PieceAction.addToOutfit
              : PieceAction.swapIn,
        ),
      ),
    );
  }
}

class _RailsFailure extends StatelessWidget {
  const new({required this.width, required this.onRetry});

  final double width;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final l10n = context.l10n;
    return SizedBox(
      width: width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.outfitRailsFailed,
            style: theme.text.labelMuted,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: theme.spacing.s8),
          SewlectChip.action(label: l10n.failureRetry, onPressed: onRetry),
        ],
      ),
    );
  }
}
