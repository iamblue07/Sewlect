import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

class StylistSection extends StatefulWidget {
  const new({super.key});

  @override
  State<StylistSection> createState() => _StylistSectionState();
}

class _StylistSectionState extends State<StylistSection> {
  final TextEditingController _message = TextEditingController();

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.sewlect;
    const planTitle = 'Garden wedding in June';
    const planBody =
        'A light, relaxed look for an outdoor wedding, around €200, in soft '
        'blues and neutrals.';

    return GallerySection(
      title: 'Stylist',
      children: [
        const GalleryItem(
          label: 'Chat bubbles',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ChatBubble.assistant(text: 'Is it indoors or outdoors?'),
              ChatBubble.user(text: 'Outdoors, in a garden.'),
              ChatBubble.user(text: 'Around €200.', sending: true),
              ChatBubble.user(
                text: 'Nothing too formal.',
                failedMessage: 'Not sent.',
                retryLabel: 'Try again',
              ),
            ],
          ),
        ),
        const GalleryItem(
          label: 'Thread rail',
          child: Column(
            children: [
              ThreadRail(
                anchor: ThreadAnchor.orb,
                connectAbove: false,
                child: ChatBubble.assistant(text: 'What is the occasion?'),
              ),
              ThreadRail(child: ChatBubble.user(text: 'A summer wedding.')),
              ThreadRail(
                anchor: ThreadAnchor.thinking,
                connectBelow: false,
                semanticLabel: 'Stylist is typing',
                child: SizedBox.shrink(),
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Plan card',
          child: PlanCard(
            overline: 'Search plan',
            title: planTitle,
            body: planBody,
            primaryLabel: 'Find outfits',
            onPrimary: () {},
            secondaryLabel: 'Keep talking',
            onSecondary: () {},
          ),
        ),
        const GalleryItem(
          label: 'Plan card, confirmed and replaced',
          child: Column(
            children: [
              PlanCard.confirmed(
                overline: 'Search plan',
                title: planTitle,
                body: planBody,
                markLabel: 'Confirmed',
              ),
              PlanCard.superseded(
                overline: 'Search plan',
                title: planTitle,
                body: planBody,
                note: 'Replaced by a newer plan',
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Results card',
          child: Column(
            children: [
              const ResultsCard.searching(
                message: "Finding outfits… You can leave; they'll be here.",
              ),
              SizedBox(height: theme.spacing.s12),
              ResultsCard.done(
                message: 'Your outfits are ready',
                images: [
                  SwatchImage(color: theme.colors.mist),
                  SwatchImage(color: theme.swatches.navy),
                  null,
                ],
                actionLabel: 'View 24 outfits',
                onAction: () {},
              ),
              SizedBox(height: theme.spacing.s12),
              ResultsCard.message(
                message: "That search didn't work out.",
                actionLabel: 'Start a new chat',
                onAction: () {},
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Composer',
          child: Column(
            children: [
              SewlectComposer(
                controller: _message,
                hint: 'Message your stylist…',
                fieldLabel: 'Message',
                sendLabel: 'Send message',
                maxLength: 1000,
                onSend: (_) => _message.clear(),
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'Orb button',
          child: Wrap(
            spacing: theme.spacing.s12,
            children: [
              SewlectOrbButton(
                icon: SewlectIconName.send,
                semanticLabel: 'Send',
                onPressed: () {},
                size: theme.stylist.composerOrbSize,
                iconSize: theme.stylist.composerSendIconSize,
              ),
              SewlectOrbButton(
                icon: SewlectIconName.send,
                semanticLabel: 'Send',
                onPressed: () {},
                size: theme.stylist.composerOrbSize,
                iconSize: theme.stylist.composerSendIconSize,
                busy: true,
                busyLabel: 'Sending',
              ),
              ShimmeringOrb(
                size: theme.stylist.composerOrbSize,
                shimmering: true,
              ),
            ],
          ),
        ),
        GalleryItem(
          label: 'History rows',
          child: Column(
            children: [
              HistoryRow(
                title: planTitle,
                statusLabel: 'Searching',
                date: 'Today',
                active: true,
                onPressed: () {},
                deleteLabel: 'Delete chat',
                onDelete: () {},
              ),
              SizedBox(height: theme.spacing.s12),
              HistoryRow(
                title: 'Office, smart casual',
                statusLabel: 'Done',
                date: 'Nov 20',
                onPressed: () {},
                deleteLabel: 'Delete chat',
                onDelete: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}
