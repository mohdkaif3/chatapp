class MessageEntity {
  final String id;
  final String chatId;
  final String senderId;
  final String text;
  final DateTime timestamp;
  final MessageStatus status;

  MessageEntity({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.text,
    required this.timestamp,
    this.status = MessageStatus.sent,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MessageEntity &&
        other.id == id &&
        other.chatId == chatId &&
        other.senderId == senderId &&
        other.text == text &&
        other.timestamp == timestamp &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    chatId.hashCode ^
    senderId.hashCode ^
    text.hashCode ^
    timestamp.hashCode ^
    status.hashCode;
  }
}

enum MessageStatus { sent, delivered, read }