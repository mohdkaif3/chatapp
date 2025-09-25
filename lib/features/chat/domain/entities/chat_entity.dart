class ChatEntity {
  final String id;
  final List<String> participantIds;
  final String? lastMessage;
  final DateTime? lastMessageTime;
  final int unreadCount;

  ChatEntity({
    required this.id,
    required this.participantIds,
    this.lastMessage,
    this.lastMessageTime,
    this.unreadCount = 0,
  });

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ChatEntity &&
        other.id == id &&
        other.participantIds == participantIds &&
        other.lastMessage == lastMessage &&
        other.lastMessageTime == lastMessageTime &&
        other.unreadCount == unreadCount;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    participantIds.hashCode ^
    lastMessage.hashCode ^
    lastMessageTime.hashCode ^
    unreadCount.hashCode;
  }
}