import 'package:flutter/painting.dart';
import 'package:sewlect/features/outfit/domain/enums/garment_colour.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

extension GarmentColourPresentation on GarmentColour {
  Color shade(SwatchShades shades) => switch (this) {
    GarmentColour.black => shades.black,
    GarmentColour.white => shades.white,
    GarmentColour.grey => shades.grey,
    GarmentColour.charcoal => shades.charcoal,
    GarmentColour.navy => shades.navy,
    GarmentColour.blue => shades.blue,
    GarmentColour.teal => shades.teal,
    GarmentColour.denim => shades.denim,
    GarmentColour.beige => shades.beige,
    GarmentColour.cream => shades.cream,
    GarmentColour.tan => shades.tan,
    GarmentColour.brown => shades.brown,
    GarmentColour.khaki => shades.khaki,
    GarmentColour.olive => shades.olive,
    GarmentColour.green => shades.green,
    GarmentColour.red => shades.red,
    GarmentColour.burgundy => shades.burgundy,
    GarmentColour.orange => shades.orange,
    GarmentColour.rust => shades.rust,
    GarmentColour.yellow => shades.yellow,
    GarmentColour.mustard => shades.mustard,
    GarmentColour.purple => shades.purple,
    GarmentColour.pink => shades.pink,
    GarmentColour.gold => shades.gold,
    GarmentColour.silver => shades.silver,
  };
}
