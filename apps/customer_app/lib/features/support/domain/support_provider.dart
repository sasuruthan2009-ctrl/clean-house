import 'package:clean_house_core/clean_house_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/support_repository.dart';
import '../domain/support_models.dart';

final supportRepositoryProvider = Provider<SupportRepository>(
  (ref) => SupabaseSupportRepository(SupabaseConfig.fromEnvironment()),
);

final publishedFaqsProvider = FutureProvider<List<FaqItem>>((ref) {
  return ref.read(supportRepositoryProvider).fetchPublishedFaqs();
});

final mySupportTicketsProvider = FutureProvider<List<SupportTicket>>((ref) {
  return ref.read(supportRepositoryProvider).fetchMyTickets();
});

final ticketMessagesProvider =
    FutureProvider.family<List<SupportTicketMessage>, String>((ref, ticketId) {
  return ref.read(supportRepositoryProvider).fetchTicketMessages(ticketId);
});
