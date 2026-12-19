/// Why an outfit is in someone's feed. The server fills each refill with all
/// three.
enum FeedSource {
  /// From the styles the person picked.
  forYou,

  /// From styles the person didn't pick.
  newStyles,

  /// Outfits other people liked.
  likedByOthers,
}
