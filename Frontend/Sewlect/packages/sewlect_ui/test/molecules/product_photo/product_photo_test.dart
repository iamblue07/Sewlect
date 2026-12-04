import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/sewlect_ui.dart';
import 'package:sewlect_ui/testing.dart';

import '../../helpers/golden_harness.dart';

void main() {
  Widget photo({
    ImageProvider? image,
    ProductPhotoFit fit = ProductPhotoFit.cover,
    String? label,
    ProductPhotoSize size = ProductPhotoSize.tile,
  }) => ProductPhoto(
    image: image,
    fit: fit,
    fallbackIcon: SewlectIconName.footwear,
    fallbackLabel: label,
    size: size,
  );

  Widget row(List<Widget> photos) => Padding(
    padding: const EdgeInsets.all(12),
    child: SizedBox(
      height: 150,
      child: Row(
        children: [
          for (final photo in photos) ...[
            Expanded(child: photo),
            const SizedBox(width: 8),
          ],
        ],
      ),
    ),
  );

  Widget single(Widget child) =>
      Center(child: SizedBox(width: 120, height: 120, child: child));

  testWidgets('cover, contain and the fallbacks', tags: goldenTag, (
    tester,
  ) async {
    await pumpGolden(
      tester,
      row([
        photo(image: const SwatchImage(color: Color(0xFFC9DBFF))),
        photo(
          image: const SwatchImage(color: Color(0xFF6FD3FF), width: 300),
          fit: ProductPhotoFit.contain,
        ),
        photo(label: 'Relaxed linen shirt in a very long name'),
        photo(),
        photo(
          image: const FailingImage(),
          label: 'Leather derby shoes',
          size: ProductPhotoSize.smallTile,
        ),
      ]),
      size: const Size(420, 180),
      disableAnimations: true,
    );

    await expectGolden('product_photo');
  });

  testWidgets('no image shows the glyph above the label', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        single(photo(label: 'Derby shoes')),
        disableAnimations: true,
      ),
    );

    expect(find.byType(SewlectIcon), findsOneWidget);
    expect(find.text('Derby shoes'), findsOneWidget);
  });

  testWidgets('no label shows the glyph alone', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(single(photo()), disableAnimations: true),
    );

    expect(find.byType(SewlectIcon), findsOneWidget);
    expect(find.byType(Text), findsNothing);
  });

  testWidgets('a long label stops at two lines', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        single(photo(label: 'A very long product name that cannot fit')),
        disableAnimations: true,
      ),
    );

    expect(tester.widget<Text>(find.byType(Text)).maxLines, 2);
  });

  testWidgets('a skeleton shows while the image loads', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        single(photo(image: const SwatchImage(color: Color(0xFF123456)))),
      ),
    );

    expect(find.byType(SewlectSkeleton), findsOneWidget);
    expect(find.byType(SewlectIcon), findsNothing);
  });

  testWidgets('a failed image falls back and is not retried', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        single(photo(image: const FailingImage(), label: 'Derby shoes')),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);

    expect(find.byType(SewlectIcon), findsOneWidget);
    expect(find.text('Derby shoes'), findsOneWidget);
    expect(find.byType(SewlectSkeleton), findsNothing);
  });

  testWidgets('apparel is top-anchored, packshots are centred', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        Column(
          children: [
            SizedBox(
              width: 100,
              height: 100,
              child: photo(image: const SwatchImage(color: Color(0xFFC9DBFF))),
            ),
            SizedBox(
              width: 100,
              height: 100,
              child: photo(
                image: const SwatchImage(color: Color(0xFFC9DBFF)),
                fit: ProductPhotoFit.contain,
              ),
            ),
          ],
        ),
        disableAnimations: true,
      ),
    );
    await settleAssets(tester);

    final images = tester.widgetList<Image>(find.byType(Image)).toList();
    expect(images[0].fit, BoxFit.cover);
    expect(images[0].alignment, Alignment.topCenter);
    expect(images[1].fit, BoxFit.contain);
    expect(images[1].alignment, Alignment.center);
  });

  testWidgets('the photo is excluded from semantics', (tester) async {
    await tester.pumpWidget(
      sewlectTestApp(
        single(photo(label: 'Derby shoes')),
        disableAnimations: true,
      ),
    );

    expect(
      find.descendant(
        of: find.byType(ProductPhoto),
        matching: find.byType(ExcludeSemantics),
      ),
      findsWidgets,
    );
  });
}
