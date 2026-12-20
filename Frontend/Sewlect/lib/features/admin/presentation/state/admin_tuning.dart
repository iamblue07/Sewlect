abstract final class AdminTuning {
  /// The pause in typing after which the Users section searches.
  static const searchDebounce = Duration(milliseconds: 300);

  /// The rest on a slider after which a bulk sheet asks for its preview.
  static const previewDebounce = Duration(milliseconds: 300);
}
