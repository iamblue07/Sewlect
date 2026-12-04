import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';

enum QuickRefinement {
  moreFormal('more formal than: {piece}', 'a formal {role} piece'),
  moreCasual('more casual than: {piece}', 'a casual {role} piece'),
  darker('darker than: {piece}', 'a dark {role} piece'),
  lighter('lighter than: {piece}', 'a light {role} piece'),
  warmer('warmer than: {piece}', 'a warm {role} piece'),
  longSleeves(
    'similar to: {piece}, but with long sleeves',
    'a long-sleeved {role} piece',
  ),
  longer('longer than: {piece}', 'a longer {role} piece'),
  shorter('shorter than: {piece}', 'a shorter {role} piece'),
  widerLeg(
    'similar to: {piece}, but with a wider leg',
    'a wide-leg {role} piece',
  ),
  slimmer('slimmer than: {piece}', 'a slim {role} piece'),
  dressier('dressier than: {piece}', 'a dressy {role} piece'),
  sneakers('sneakers in the style of: {piece}', 'sneakers'),
  boots('boots in the style of: {piece}', 'boots'),
  smaller('smaller than: {piece}', 'a small {role} piece'),
  cheaper(null, null);

  new(this._filledTemplate, this._emptyTemplate);

  final String? _filledTemplate;
  final String? _emptyTemplate;

  static const int _maxPieceNameLength = 200;

  static const Map<GarmentRole, List<QuickRefinement>> _byRole = {
    GarmentRole.outerwear: [
      moreFormal,
      moreCasual,
      darker,
      lighter,
      warmer,
      cheaper,
    ],
    GarmentRole.top: [
      moreFormal,
      moreCasual,
      darker,
      lighter,
      longSleeves,
      cheaper,
    ],
    GarmentRole.fullBody: [
      moreFormal,
      moreCasual,
      darker,
      longer,
      shorter,
      cheaper,
    ],
    GarmentRole.bottom: [
      moreFormal,
      moreCasual,
      darker,
      widerLeg,
      slimmer,
      cheaper,
    ],
    GarmentRole.footwear: [dressier, sneakers, boots, darker, cheaper],
    GarmentRole.accessory: [dressier, moreCasual, darker, smaller, cheaper],
  };

  static List<QuickRefinement> forRole(GarmentRole role) => _byRole[role]!;

  bool get isLocal => _filledTemplate == null;

  String? prompt({required GarmentRole role, String? pieceName}) {
    final filled = _filledTemplate;
    final empty = _emptyTemplate;
    if (filled == null || empty == null) {
      return null;
    }
    final name = pieceName?.trim();
    if (name == null || name.isEmpty) {
      return empty.replaceAll('{role}', _noun(role));
    }
    final shortened = name.length > _maxPieceNameLength
        ? name.substring(0, _maxPieceNameLength)
        : name;
    return filled.replaceAll('{piece}', shortened);
  }

  static String _noun(GarmentRole role) => switch (role) {
    GarmentRole.outerwear => 'outerwear',
    GarmentRole.top => 'top',
    GarmentRole.fullBody => 'dress',
    GarmentRole.bottom => 'bottom',
    GarmentRole.footwear => 'shoe',
    GarmentRole.accessory => 'accessory',
  };
}
