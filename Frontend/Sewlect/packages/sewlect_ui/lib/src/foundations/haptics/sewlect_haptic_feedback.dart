/// How strong a haptic is.
enum SewlectHapticFeedback { none, selection, lightImpact, mediumImpact, error }

/// What the user just did. Every haptic in the app is chosen by what happened
/// (through [SewlectHapticAction.feedback]), never by picking a strength in
/// place.
///
/// The map:
/// - selection ticks for segment changes and chips;
/// - light for like, save, toggles and swipe commits;
/// - medium for swap, add, remove, apply and retire;
/// - a heavier single pulse on errors.
enum SewlectHapticAction {
  /// A segment, a chip, a tab or a tile was chosen.
  select(SewlectHapticFeedback.selection),

  /// A primary button was pressed and it has no more specific action.
  press(SewlectHapticFeedback.lightImpact),
  like(SewlectHapticFeedback.lightImpact),
  save(SewlectHapticFeedback.lightImpact),
  toggle(SewlectHapticFeedback.lightImpact),
  swipeCommit(SewlectHapticFeedback.lightImpact),
  swap(SewlectHapticFeedback.mediumImpact),
  add(SewlectHapticFeedback.mediumImpact),
  remove(SewlectHapticFeedback.mediumImpact),
  apply(SewlectHapticFeedback.mediumImpact),
  retire(SewlectHapticFeedback.mediumImpact),
  error(SewlectHapticFeedback.error);

  new(this.feedback);

  final SewlectHapticFeedback feedback;
}
