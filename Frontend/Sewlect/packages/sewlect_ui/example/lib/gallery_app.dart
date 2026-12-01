import 'package:material_ui/material_ui.dart';
import 'package:sewlect_gallery/gallery_controls.dart';
import 'package:sewlect_gallery/gallery_page.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

class GalleryApp extends StatefulWidget {
  const new({super.key});

  @override
  State<GalleryApp> createState() => _GalleryAppState();
}

class _GalleryAppState extends State<GalleryApp> {
  GalleryControls _controls = defaultGalleryControls;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sewlect Gallery',
      debugShowCheckedModeBanner: false,
      theme: buildSewlectThemeData(blurEnabled: _controls.blur),
      scrollBehavior: const SewlectScrollBehavior(),
      builder: (context, child) {
        final mediaQuery = MediaQuery.of(context);
        return MediaQuery(
          data: mediaQuery.copyWith(
            disableAnimations:
                mediaQuery.disableAnimations || _controls.reducedMotion,
          ),
          child: LightField(
            child: BackdropGroup(child: child ?? const SizedBox.shrink()),
          ),
        );
      },
      home: GalleryPage(
        controls: _controls,
        onControlsChanged: (controls) => setState(() => _controls = controls),
      ),
    );
  }
}
