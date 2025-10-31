class ChatMessage {
  final String sender;
  final String text;
  final bool isSystem;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.isSystem,
  });
}