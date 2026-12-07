import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/painting.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/profile/domain/models/avatar.dart';

part 'avatar_image_factory.g.dart';

typedef AvatarImageFactory = ImageProvider Function(
  Avatar avatar,
  String userId,
);

/// The cache entry of a profile picture. It changes with [Avatar.updatedAt], so
/// a new picture never shows an old one from the cache.
String avatarCacheKey(String userId, DateTime updatedAt) =>
    'avatar-$userId-${updatedAt.toUtc().millisecondsSinceEpoch}';

@Riverpod(keepAlive: true)
AvatarImageFactory avatarImageFactory(Ref ref) =>
    (avatar, userId) => CachedNetworkImageProvider(
      avatar.url.toString(),
      cacheKey: avatarCacheKey(userId, avatar.updatedAt),
    );
