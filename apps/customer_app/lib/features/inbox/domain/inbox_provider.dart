import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../authentication/domain/auth_provider.dart';
import '../data/inbox_repository.dart';

final inboxRepositoryProvider = Provider<InboxRepository>(
  (ref) => SupabaseInboxRepository(SupabaseConfig.fromEnvironment()),
);

final conversationsProvider =
    FutureProvider<List<ConversationThread>>((ref) async {
  final auth = ref.watch(authSessionProvider);
  if (!auth.isAuthenticated) return const [];
  return ref.read(inboxRepositoryProvider).fetchConversations();
});

final conversationMessagesProvider =
    FutureProvider.family<List<InboxMessage>, String>((ref, conversationId) {
  return ref.read(inboxRepositoryProvider).fetchMessages(conversationId);
});
