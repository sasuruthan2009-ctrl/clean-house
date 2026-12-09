import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class InboxRepository {
  Future<List<ConversationThread>> fetchConversations();
  Future<List<InboxMessage>> fetchMessages(String conversationId);
  Future<void> sendMessage({
    required String conversationId,
    required String body,
    required AppRole senderRole,
  });
}

class SupabaseInboxRepository implements InboxRepository {
  SupabaseInboxRepository(this._config);

  final SupabaseConfig _config;

  @override
  Future<List<ConversationThread>> fetchConversations() async {
    if (!_config.isConfigured) return const [];
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return const [];

    try {
      final rows = await Supabase.instance.client
          .from('conversations')
          .select('id, booking_id, title, is_support, updated_at')
          .order('updated_at', ascending: false);

      return (rows as List<dynamic>).map((raw) {
        final m = raw as Map<String, dynamic>;
        return ConversationThread(
          id: m['id']?.toString() ?? '',
          bookingId: m['booking_id']?.toString(),
          title: m['title']?.toString() ?? 'Conversation',
          isSupport: m['is_support'] == true,
          unreadCount: 0,
          updatedAt: DateTime.tryParse(m['updated_at']?.toString() ?? ''),
        );
      }).toList();
    } catch (e, st) {
      AppLogger.error('Failed to fetch conversations', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to load inbox conversations.');
    }
  }

  @override
  Future<List<InboxMessage>> fetchMessages(String conversationId) async {
    if (!_config.isConfigured) return const [];
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw const UnauthorizedFailure('Sign in to view conversation messages.');
    }

    try {
      final rows = await Supabase.instance.client
          .from('messages')
          .select('id, conversation_id, sender_user_id, sender_role, body, is_read, created_at')
          .eq('conversation_id', conversationId)
          .order('created_at', ascending: true);

      return (rows as List<dynamic>).map((raw) {
        final m = raw as Map<String, dynamic>;
        return InboxMessage(
          id: m['id']?.toString() ?? '',
          conversationId: m['conversation_id']?.toString() ?? conversationId,
          senderUserId: m['sender_user_id']?.toString() ?? '',
          senderRole: m['sender_role']?.toString() ?? 'client',
          body: m['body']?.toString() ?? '',
          isRead: m['is_read'] == true,
          createdAt: DateTime.tryParse(m['created_at']?.toString() ?? '') ??
              DateTime.now(),
        );
      }).toList();
    } catch (e, st) {
      AppLogger.error('Failed to load messages', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to load messages.');
    }
  }

  @override
  Future<void> sendMessage({
    required String conversationId,
    required String body,
    required AppRole senderRole,
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      throw const ValidationFailure('Message cannot be empty.');
    }
    if (!_config.isConfigured) {
      throw const ConfigurationFailure(
        'Messaging requires Supabase configuration.',
      );
    }
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      throw const UnauthorizedFailure('Sign in to send messages.');
    }

    try {
      await Supabase.instance.client.from('messages').insert({
        'conversation_id': conversationId,
        'sender_user_id': user.id,
        'sender_role': senderRole.name,
        'body': trimmed,
      });
    } catch (e, st) {
      AppLogger.error('Failed to send message', error: e, stackTrace: st);
      throw const NetworkFailure('Unable to send message.');
    }
  }
}
