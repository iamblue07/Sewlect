abstract final class MessageDraft {
  static const maxLength = 1000;

  static String? sendable(String raw) {
    final text = raw.trim();
    return text.isEmpty || text.length > maxLength ? null : text;
  }
}
