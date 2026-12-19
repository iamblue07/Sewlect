import 'package:sewlect/features/feed/domain/enums/feed_source.dart';
import 'package:sewlect/features/feed/domain/models/feed_item.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';

const Engagement testEngagement = Engagement(
  likeCount: 12,
  likedByViewer: false,
  savedByViewer: false,
);

const ScoreBreakdown testScore = ScoreBreakdown(
  colorScore: 0.9,
  layeringScore: 0.8,
  structuredScore: 0.7,
  embeddingScore: 0.6,
  finalScore: 0.88,
);

const List<GarmentRole> threePieces = [
  GarmentRole.top,
  GarmentRole.bottom,
  GarmentRole.footwear,
];

const List<GarmentRole> fourPieces = [
  GarmentRole.outerwear,
  GarmentRole.top,
  GarmentRole.bottom,
  GarmentRole.footwear,
];

const List<GarmentRole> fivePieces = [
  GarmentRole.outerwear,
  GarmentRole.top,
  GarmentRole.bottom,
  GarmentRole.footwear,
  GarmentRole.accessory,
];

OutfitItem testItem(
  GarmentRole role, {
  String prefix = 'o',
  String? name,
  Uri? imageUrl,
  bool withImage = true,
}) => OutfitItem(
  itemId: '$prefix-${role.name}-item',
  productId: '$prefix-${role.name}',
  productName: name ?? 'Piece ${role.name}',
  imageUrl: withImage
      ? imageUrl ?? Uri.parse('https://img.test/$prefix-${role.name}.jpg')
      : null,
  basePrice: 40,
  role: role,
  removable: role == GarmentRole.outerwear || role == GarmentRole.accessory,
);

Outfit testOutfit(
  String id, {
  List<GarmentRole> roles = threePieces,
  ScoreBreakdown score = testScore,
  Engagement engagement = testEngagement,
  double totalPrice = 187,
  bool withImages = true,
}) => Outfit(
  outfitId: id,
  score: score,
  totalPrice: totalPrice,
  items: [
    for (final role in roles) testItem(role, prefix: id, withImage: withImages),
  ],
  engagement: engagement,
);

List<Alternative> testAlternatives(int count, {String prefix = 'alt'}) => [
  for (var index = 0; index < count; index++)
    Alternative(
      productId: '$prefix-$index',
      productName: 'Alternative $prefix $index',
      imageUrl: Uri.parse('https://img.test/$prefix-$index.jpg'),
      basePrice: 30.0 + index,
    ),
];

OutfitRails testRails(
  String id, {
  List<GarmentRole> roles = threePieces,
  int alternatives = 8,
  List<GarmentRole> emptyRoles = const [],
}) => OutfitRails(
  outfitId: id,
  rails: [
    for (final role in [...GarmentRole.values])
      if (roles.contains(role) || emptyRoles.contains(role))
        Rail(
          role: role,
          removable:
              role == GarmentRole.outerwear || role == GarmentRole.accessory,
          itemId: emptyRoles.contains(role) ? null : '$id-${role.name}-item',
          current: emptyRoles.contains(role)
              ? null
              : testItem(role, prefix: id),
          alternatives: testAlternatives(
            alternatives,
            prefix: '$id-${role.name}',
          ),
        ),
  ],
);

ProductDetail testProductDetail(String productId) => ProductDetail(
  productId: productId,
  name: 'Product $productId',
  basePrice: 40,
  role: GarmentRole.top,
  articleType: 'Shirt',
  colours: const ['Navy', 'White'],
  fit: 'Regular',
  material: 'Cotton',
  description: 'A crisp shirt.',
  styleTags: const ['classic', 'minimalist'],
);

FeedItem testFeedItem(
  String id, {
  List<GarmentRole> roles = threePieces,
  Engagement engagement = testEngagement,
  ScoreBreakdown score = testScore,
  FeedSource? source,
}) => FeedItem(
  outfit: testOutfit(id, roles: roles, engagement: engagement, score: score),
  rankScore: 0.5,
  source: source,
);
