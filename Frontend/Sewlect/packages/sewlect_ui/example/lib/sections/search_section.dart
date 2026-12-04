import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/widgets/gallery_item.dart';
import 'package:sewlect_gallery/widgets/gallery_section.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class SearchSection extends StatefulWidget {
  const new({super.key});

  @override
  State<SearchSection> createState() => _SearchSectionState();
}

class _SearchSectionState extends State<SearchSection> {
  static const _prompt =
      'Black jeans, white sneakers and a denim jacket for the weekend';

  final TextEditingController _idle = TextEditingController();
  final TextEditingController _filled = TextEditingController(text: _prompt);
  final TextEditingController _busy = TextEditingController(text: _prompt);
  final FocusNode _idleFocus = FocusNode();
  final FocusNode _filledFocus = FocusNode();
  final FocusNode _busyFocus = FocusNode();

  @override
  void dispose() {
    _idle.dispose();
    _filled.dispose();
    _busy.dispose();
    _idleFocus.dispose();
    _filledFocus.dispose();
    _busyFocus.dispose();
    super.dispose();
  }

  Widget _bar(
    TextEditingController controller,
    FocusNode focusNode, {
    VoidCallback? onReset,
    bool busy = false,
  }) => SewlectSearchBar(
    controller: controller,
    focusNode: focusNode,
    hint: 'Describe an outfit',
    fieldLabel: 'Search outfits',
    maxLength: 1000,
    onSubmit: (_) => focusNode.unfocus(),
    resetLabel: 'Back to your feed',
    onReset: onReset,
    busy: busy,
    busyLabel: 'Searching outfits',
  );

  @override
  Widget build(BuildContext context) {
    final spacing = context.sewlect.spacing;
    return GallerySection(
      title: 'Search',
      children: [
        GalleryItem(
          label: 'Search bar: tap to focus',
          child: _bar(_idle, _idleFocus),
        ),
        GalleryItem(
          label: 'Search bar: filled and busy',
          child: Column(
            children: [
              _bar(_filled, _filledFocus, onReset: _filled.clear),
              SizedBox(height: spacing.s12),
              _bar(_busy, _busyFocus, onReset: _busy.clear, busy: true),
            ],
          ),
        ),
        GalleryItem(
          label: 'Tape progress: moving and holding',
          child: Column(
            children: [
              const TapeProgress(
                value: 0.35,
                caption: 'Reading your description',
                semanticLabel: 'Searching outfits',
              ),
              SizedBox(height: spacing.s16),
              const TapeProgress(
                value: 0.9,
                caption: 'Putting outfits together',
                semanticLabel: 'Searching outfits',
                holding: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
