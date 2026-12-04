enum ConversationStatus {
  open,
  executing,
  complete,
  failed;

  bool get resumable => this == open || this == executing;
}
