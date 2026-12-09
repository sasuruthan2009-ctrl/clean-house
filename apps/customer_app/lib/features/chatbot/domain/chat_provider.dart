import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chat_repository.dart';
import 'chat_models.dart';

const kSuggestedChatPrompts = <String>[
  'What cleaning services do you offer?',
  'How do I book a cleaning?',
  'What is included in deep cleaning?',
  'How can I track my booking?',
  'What payment options are available?',
];

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => SupabaseChatRepository(SupabaseConfig.fromEnvironment()),
);

class ChatController extends Notifier<ChatState> {
  static ChatMessage _welcomeMessage() => ChatMessage(
        id: 'welcome',
        role: ChatRole.assistant,
        content:
            'Hi! I am the Clean House support assistant. Ask me about our '
            'residential cleaning services, deep cleaning checklist, guest '
            'booking steps, payment options, or how to track a visit.',
        timestamp: DateTime.now(),
      );

  @override
  ChatState build() {
    return ChatState(messages: [_welcomeMessage()]);
  }

  Future<void> sendMessage(String rawText) async {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(
        errorMessage: 'Please enter a message before sending.',
      );
      return;
    }
    if (state.isLoading) return;

    final userMsg = ChatMessage(
      id: 'u_${DateTime.now().microsecondsSinceEpoch}',
      role: ChatRole.user,
      content: trimmed,
      timestamp: DateTime.now(),
    );

    final historySnapshot = [...state.messages];
    state = state.copyWith(
      messages: [...historySnapshot, userMsg],
      isLoading: true,
      clearError: true,
    );

    await _dispatch(trimmed, historySnapshot);
  }

  Future<void> retryLastMessage() async {
    final prompt = state.lastFailedPrompt;
    if (prompt == null || state.isLoading) return;

    state = state.copyWith(isLoading: true, clearError: true);
    await _dispatch(prompt, state.messages);
  }

  Future<void> _dispatch(String prompt, List<ChatMessage> history) async {
    try {
      final reply = await ref
          .read(chatRepositoryProvider)
          .sendMessage(prompt, history: history);

      final botMsg = ChatMessage(
        id: 'a_${DateTime.now().microsecondsSinceEpoch}',
        role: ChatRole.assistant,
        content: reply,
        timestamp: DateTime.now(),
      );

      state = state.copyWith(
        messages: [...state.messages, botMsg],
        isLoading: false,
        clearError: true,
      );
    } on AppFailure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
        lastFailedPrompt: prompt,
      );
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Something went wrong. Please try again.',
        lastFailedPrompt: prompt,
      );
    }
  }

  void clearConversation() {
    state = ChatState(messages: [_welcomeMessage()]);
  }
}

final chatControllerProvider =
    NotifierProvider<ChatController, ChatState>(ChatController.new);
