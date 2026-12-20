import 'package:material_ui/material_ui.dart';
import 'package:sewlect_ui/src/foundations/tokens/acrylic_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/admin_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/brand_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/button_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/chip_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/empty_state_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/field_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/glass_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/hang_tag_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/icon_button_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/icon_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/light_field_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/look_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/match_ring_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/motion_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/nav_bar_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/outfit_grid_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/pin_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/press_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/profile_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/progress_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/rail_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/saved_tile_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/search_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/segmented_control_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_colors.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_gradients.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_radii.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_shadows.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_spacing.dart';
import 'package:sewlect_ui/src/foundations/tokens/sewlect_text_styles.dart';
import 'package:sewlect_ui/src/foundations/tokens/sheet_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/skeleton_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/stitch_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/stylist_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/swatch_shades.dart';
import 'package:sewlect_ui/src/foundations/tokens/tape_slider_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/tape_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/thread_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/toast_spec.dart';
import 'package:sewlect_ui/src/foundations/tokens/tryon_spec.dart';

final class SewlectTheme extends ThemeExtension<SewlectTheme> {
  const new({this.blurEnabled = true});

  factory of(BuildContext context) {
    final theme =
        Theme.of(context).extension<SewlectTheme>() ?? const SewlectTheme();
    return MediaQuery.highContrastOf(context)
        ? theme.copyWith(blurEnabled: false)
        : theme;
  }

  final bool blurEnabled;

  SewlectColors get colors => const SewlectColors();
  SewlectGradients get gradients => const SewlectGradients();
  SewlectTextStyles get text => const SewlectTextStyles();
  SewlectSpacing get spacing => const SewlectSpacing();
  SewlectRadii get radii => const SewlectRadii();
  SewlectShadows get shadows => const SewlectShadows();
  MotionSpec get motion => const MotionSpec();
  StitchSpec get stitch => const StitchSpec();
  GlassSpec get glass => const GlassSpec();
  TapeSpec get tape => const TapeSpec();
  TapeSliderSpec get tapeSlider => const TapeSliderSpec();
  ThreadSpec get thread => const ThreadSpec();
  PinSpec get pin => const PinSpec();
  AcrylicSpec get acrylic => const AcrylicSpec();
  LightFieldSpec get lightField => const LightFieldSpec();
  NavBarSpec get navBar => const NavBarSpec();
  IconSpec get icon => const IconSpec();
  BrandSpec get brand => const BrandSpec();
  PressSpec get press => const PressSpec();
  ButtonSpec get button => const ButtonSpec();
  IconButtonSpec get iconButton => const IconButtonSpec();
  ChipSpec get chip => const ChipSpec();
  SegmentedControlSpec get segmentedControl => const SegmentedControlSpec();
  FieldSpec get field => const FieldSpec();
  ProgressSpec get progress => const ProgressSpec();
  RailSpec get rail => const RailSpec();
  SkeletonSpec get skeleton => const SkeletonSpec();
  ToastSpec get toast => const ToastSpec();
  OutfitGridSpec get outfitGrid => const OutfitGridSpec();
  MatchRingSpec get matchRing => const MatchRingSpec();
  HangTagSpec get hangTag => const HangTagSpec();
  SheetSpec get sheet => const SheetSpec();
  SavedTileSpec get savedTile => const SavedTileSpec();
  EmptyStateSpec get emptyState => const EmptyStateSpec();
  TryonSpec get tryon => const TryonSpec();
  LookSpec get look => const LookSpec();
  StylistSpec get stylist => const StylistSpec();
  SearchSpec get search => const SearchSpec();
  ProfileSpec get profile => const ProfileSpec();
  AdminSpec get admin => const AdminSpec();
  SwatchShades get swatches => const SwatchShades();

  @override
  SewlectTheme copyWith({bool? blurEnabled}) =>
      SewlectTheme(blurEnabled: blurEnabled ?? this.blurEnabled);

  @override
  SewlectTheme lerp(covariant SewlectTheme? other, double t) =>
      t < 0.5 || other == null ? this : other;
}
