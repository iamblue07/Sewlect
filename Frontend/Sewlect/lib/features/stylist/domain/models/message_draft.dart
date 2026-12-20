abstract final class MessageDraft {
  /// Mirrors `SendMessageRequest.content` and
  /// `StartConversationRequest.message` in the API.
  static const maxLength = 1000;

  static String? sendable(String raw) {
    final text = raw.trim();
    return text.isEmpty || text.length > maxLength ? null : text;
  }
}
