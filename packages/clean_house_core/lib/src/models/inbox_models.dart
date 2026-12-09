class ConversationThread {
  const ConversationThread({
    required this.id,
    required this.title,
    required this.isSupport,
    required this.unreadCount,
    this.bookingId,
    this.lastMessage,
    this.updatedAt,
  });

  final String id;
  final String title;
  final bool isSupport;
  final int unreadCount;
  final String? bookingId;
  final String? lastMessage;
  final DateTime? updatedAt;
}

class InboxMessage {
  const InboxMessage({
    required this.id,
    required this.conversationId,
    required this.senderUserId,
    required this.senderRole,
    required this.body,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String conversationId;
  final String senderUserId;
  final String senderRole;
  final String body;
  final DateTime createdAt;
  final bool isRead;
}
