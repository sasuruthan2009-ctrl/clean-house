enum ChatRole { user, assistant }

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  final String id;
  final ChatRole role;
  final String content;
  final DateTime timestamp;
}

class ChatState {
  const ChatState({
    required this.messages,
    this.isLoading = false,
    this.errorMessage,
    this.lastFailedPrompt,
  });

  final List<ChatMessage> messages;
  final bool isLoading;
  final String? errorMessage;
  final String? lastFailedPrompt;

  ChatState copyWith({
    List<ChatMessage>? messages,
    bool? isLoading,
    String? errorMessage,
    String? lastFailedPrompt,
    bool clearError = false,
  }) {
    return ChatState(
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastFailedPrompt:
          clearError ? null : (lastFailedPrompt ?? this.lastFailedPrompt),
    );
  }
}
