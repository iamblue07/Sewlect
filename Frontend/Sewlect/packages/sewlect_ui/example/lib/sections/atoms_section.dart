import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/gallery_controls.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class AtomsSection extends StatefulWidget {
  const new({required this.controls, super.key});

  final GalleryControls controls;

  @override
  State<AtomsSection> createState() => _AtomsSectionState();
}

class _AtomsSectionState extends State<AtomsSection> {
  static const _styles = [
    'Minimalist',
    'Streetwear',
    'Preppy',
    'Casual',
    'Classic',
  ];

  final Set<String> _picked = {'Minimalist'};
  bool _liked = false;
  int _likes = 132;
  bool _saved = false;
  int _segment = 0;
  int _budgetStop = 38;
  int _presses = 0;
  bool _toastDetails = true;
  bool _copied = false;

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    final spacing = theme.spacing;
    final c = widget.controls;
    final onPressed = c.enabled ? () => setState(() => _presses++) : null;
    final liked = _liked || c.selected;
    final saved = _saved || c.selected;

    return GallerySection(
      title: 'Atoms',
      children: [
        GalleryItem(
          label: 'Buttons (pressed $_presses times)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SewlectButton.primary(
                label: 'Sign in',
                onPressed: onPressed,
                busy: c.busy,
                busyLabel: 'Signing in',
                expand: true,
              ),
              SizedBox(height: spacing.s12),
              SewlectButton.secondary(
                label: 'Keep talking',
                icon: SewlectIconName.spark,
                onPressed: onPressed,
                busy: c.busy,
                busyLabel: 'Sending',
                expand: true,
              ),
              SewlectButton.text(
                label: 'Create an account',
                onPressed: onPressed,
              ),
              Wrap(
                spacing: spacing.s8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SewlectButton.primary(
                    label: 'Try on',
                    icon: SewlectIconName.hanger,
                    size: SewlectButtonSize.compact,
                    onPressed: onPressed,
                    busy: c.busy,
                    busyLabel: 'Rendering',
                  ),
                  SewlectButton.secondary(
                    label: 'Later',
                    size: SewlectButtonSize.compact,
                    onPressed: onPressed,
                  ),
                  SewlectButton.text(
                    label: 'Skip',
                    size: SewlectButtonSize.compact,
                    onPressed: onPressed,
                  ),
                ],
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Icon buttons',
          child: Wrap(
            spacing: spacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SewlectIconButton.glass(
                icon: SewlectIconName.back,
                semanticLabel: 'Back',
                onPressed: onPressed,
              ),
              SewlectIconButton.glass(
                icon: SewlectIconName.share,
                semanticLabel: 'Share',
                onPressed: onPressed,
              ),
              SewlectIconButton.plain(
                icon: SewlectIconName.heart,
                selectedIcon: SewlectIconName.heart,
                selected: liked,
                count: _likes,
                semanticLabel: 'Like',
                onPressed: c.enabled
                    ? () => setState(() {
                        _liked = !_liked;
                        _likes += _liked ? 1 : -1;
                      })
                    : null,
              ),
              SewlectIconButton.plain(
                icon: SewlectIconName.bookmark,
                selectedIcon: SewlectIconName.bookmark,
                selected: saved,
                semanticLabel: 'Save',
                onPressed: c.enabled
                    ? () => setState(() => _saved = !_saved)
                    : null,
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Chips',
          child: Wrap(
            spacing: spacing.s4,
            children: [
              for (final style in _styles)
                SewlectChip.selectable(
                  label: style,
                  selected: _picked.contains(style) || c.selected,
                  onChanged: c.enabled
                      ? (selected) => setState(
                          () => selected
                              ? _picked.add(style)
                              : _picked.remove(style),
                        )
                      : null,
                ),
              SewlectChip.action(label: 'More formal', onPressed: onPressed),
              const SewlectChip.display(label: 'classic'),
              const SewlectChip.display(label: 'minimalist', selected: true),
              SewlectChip.removable(
                label: '“Darker”',
                semanticLabel: 'Clear refinement: Darker',
                onPressed: onPressed,
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Segmented control',
          child: SewlectSegmentedControl(
            segments: const ['Pieces', 'On you'],
            selectedIndex: _segment,
            onChanged: (index) => setState(() => _segment = index),
          ),
        ),
        GalleryItem(
          label: 'Tape slider',
          child: SewlectTapeSlider(
            stops: 39,
            index: _budgetStop,
            onChanged: (index) => setState(() => _budgetStop = index),
            semanticLabel: 'Budget per outfit',
            valueLabelOf: (index) =>
                index == 38 ? 'No limit' : '€${30 + index * 10}',
            startLabel: '€30',
            endLabel: 'No limit',
          ),
        ),
        GalleryItem(
          label: 'Text fields',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SewlectTextField(
                label: 'Email',
                hint: 'you@example.com',
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                enabled: c.enabled,
                error: c.fieldError ? 'Enter a full email address.' : null,
              ),
              SizedBox(height: spacing.s8),
              SewlectTextField.password(
                label: 'Password',
                showPasswordLabel: 'Show password',
                hidePasswordLabel: 'Hide password',
                autofillHints: const [AutofillHints.password],
                enabled: c.enabled,
              ),
            ],
          ),
        ),
        const GalleryItem(
          label: 'Notice',
          child: SewlectNotice(
            message: "That email and password don't match. Try again.",
          ),
        ),
        GalleryItem(
          label: 'Progress',
          child: Column(
            children: [
              const SewlectStepProgress(
                total: 5,
                completed: 3,
                semanticLabel: 'Step 3 of 5',
              ),
              SizedBox(height: spacing.s16),
              const SewlectProgressBar(value: 0.4, semanticLabel: '40 %'),
              SizedBox(height: spacing.s16),
              const SewlectProgressBar(value: null, semanticLabel: 'Loading'),
            ],
          ),
        ),
        GalleryItem(
          label: 'Prices',
          child: Wrap(
            spacing: spacing.s16,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: const [
              SewlectPrice(119, size: SewlectPriceSize.large),
              SewlectPrice(24.5, tone: SewlectPriceTone.accent),
              SewlectPrice(15, size: SewlectPriceSize.small),
            ],
          ),
        ),
        GalleryItem(
          label: 'Toasts',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SewlectToast(message: 'Saved to your looks.'),
              SizedBox(height: spacing.s12),
              SewlectToast(
                message: 'Outfit updated',
                action: SewlectToastAction(label: 'Undo', onPressed: () {}),
              ),
              SizedBox(height: spacing.s12),
              SewlectToast(
                message: "We couldn't reach Sewlect. Check your connection.",
                tone: SewlectToastTone.error,
                action: SewlectToastAction(
                  label: _toastDetails ? 'Hide' : 'Details',
                  onPressed: () =>
                      setState(() => _toastDetails = !_toastDetails),
                ),
                detail: _toastDetails
                    ? 'Reference 3a445b1f-2e53-4d56-9a4c-19613a7bfbc5'
                    : null,
                detailAction: SewlectToastAction(
                  label: _copied ? 'Copied' : 'Copy',
                  onPressed: () => setState(() => _copied = true),
                ),
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Skeletons',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SewlectSkeleton.box(
                width: spacing.s32 * 3,
                height: spacing.s32 * 4,
                radius: theme.radii.tile,
              ),
              SizedBox(width: spacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SewlectSkeleton.circle(size: spacing.s32 + spacing.s16),
                    SizedBox(height: spacing.s12),
                    SewlectSkeleton.text(style: theme.text.title),
                    SizedBox(height: spacing.s12),
                    SewlectSkeleton.text(style: theme.text.body, lines: 3),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
