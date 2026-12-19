import 'package:sewlect/features/feed/domain/enums/feed_source.dart';
import 'package:sewlect/features/feed/presentation/state/feed_entry.dart';
import 'package:sewlect/features/feed/presentation/state/grid_variant.dart';
import 'package:sewlect/features/outfit/outfit.dart';
import 'package:sewlect/features/social/social.dart';

abstract final class FeedEntries {
  /// Adds [outfits] after [existing]. [sources] says where each came from, by
  /// outfit id; an outfit with none (a search result) has no source.
  static List<FeedEntry> append(
    List<FeedEntry> existing,
    Iterable<Outfit> outfits, {
    Map<String, FeedSource> sources = const {},
  }) {
    final entries = [...existing];
    for (final outfit in outfits) {
      entries.add(
        _placed(
          outfit,
          previous: entries.lastOrNull,
          source: sources[outfit.outfitId],
        ),
      );
    }
    return entries;
  }

  static List<FeedEntry>? replace(
    List<FeedEntry> entries,
    OutfitReplacement replacement,
  ) {
    final index = entries.indexWhere(
      (entry) => entry.outfit.outfitId == replacement.previousId,
    );
    if (index < 0) {
      return null;
    }
    final entry = entries[index];
    final next = replacement.next;
    return [...entries]
      ..[index] = entry.outfit.items.length == next.items.length
          ? entry.copyWith(outfit: next)
          : _placed(
              next,
              previous: index == 0 ? null : entries[index - 1],
              source: entry.source,
            );
  }

  static Outfit? outfitOf(List<FeedEntry> entries, String outfitId) {
    for (final entry in entries) {
      if (entry.outfit.outfitId == outfitId) {
        return entry.outfit;
      }
    }
    return null;
  }

  static List<FeedEntry> withEngagement(
    List<FeedEntry> entries,
    String outfitId,
    Engagement Function(Engagement) change,
  ) => [
    for (final entry in entries)
      if (entry.outfit.outfitId == outfitId)
        entry.copyWith(
          outfit: entry.outfit.copyWith(
            engagement: change(entry.outfit.engagement),
          ),
        )
      else
        entry,
  ];

  static FeedEntry _placed(
    Outfit outfit, {
    required FeedEntry? previous,
    FeedSource? source,
  }) {
    final candidate = FeedEntry(
      outfit: outfit,
      variant: GridVariant.a,
      source: source,
    );
    return previous != null && previous.layoutBucket == candidate.layoutBucket
        ? candidate.copyWith(variant: previous.variant.other)
        : candidate;
  }
}
