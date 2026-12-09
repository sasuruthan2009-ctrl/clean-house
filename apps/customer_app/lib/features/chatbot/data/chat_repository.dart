import 'dart:async';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/chat_models.dart';

abstract interface class ChatRepository {
  Future<String> sendMessage(
    String message, {
    List<ChatMessage> history = const [],
  });
}

class SupabaseChatRepository implements ChatRepository {
  SupabaseChatRepository(this._config);

  static const int maxMessageLength = 500;
  static const Duration requestTimeout = Duration(seconds: 15);

  final SupabaseConfig _config;

  @override
  Future<String> sendMessage(
    String message, {
    List<ChatMessage> history = const [],
  }) async {
    final trimmed = message.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Please enter a message before sending.');
    }
    if (trimmed.length > maxMessageLength) {
      throw const ValidationFailure(
        'Message is too long. Please keep it under $maxMessageLength characters.',
      );
    }
    if (!_config.isConfigured) {
      throw const ConfigurationFailure(
        'AI support is not connected yet. Configure SUPABASE_URL and '
        'SUPABASE_ANON_KEY to reach the Clean House chat service.',
      );
    }

    try {
      final recentHistory = history
          .where((m) => m.id != 'welcome')
          .take(6)
          .map(
            (m) => <String, String>{
              'role': m.role.name,
              'content': m.content,
            },
          )
          .toList();

      final response = await Supabase.instance.client.functions
          .invoke(
            'clean-house-chat',
            body: <String, dynamic>{
              'message': trimmed,
              'history': recentHistory,
            },
          )
          .timeout(requestTimeout);

      if (response.status == 429) {
        throw const NetworkFailure(
          'Too many messages sent. Please wait a moment and try again.',
        );
      }
      if (response.status >= 400) {
        throw const NetworkFailure(
          'Support assistant is temporarily unavailable. Please try again.',
        );
      }

      final data = response.data;
      if (data is Map && data['reply'] is String) {
        final reply = (data['reply'] as String).trim();
        if (reply.isNotEmpty) return reply;
      }

      throw const UnknownFailure(
        'Received an unexpected response from support.',
      );
    } on AppFailure {
      rethrow;
    } on TimeoutException {
      throw const NetworkFailure(
        'Support request timed out. Please check your connection and retry.',
      );
    } catch (e, st) {
      AppLogger.error('Chat request failed', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to reach Clean House support right now. Please try again.',
      );
    }
  }
}
