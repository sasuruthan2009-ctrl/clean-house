import 'dart:math';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/support_models.dart';

abstract interface class SupportRepository {
  Future<List<FaqItem>> fetchPublishedFaqs();
  Future<List<SupportTicket>> fetchMyTickets();
  Future<SupportTicket> createTicket({
    required String subject,
    required String category,
    required String description,
    String? bookingCode,
  });
  Future<List<SupportTicketMessage>> fetchTicketMessages(String ticketId);
  Future<SupportTicketMessage> sendTicketMessage({
    required String ticketId,
    required String body,
  });
  Future<void> reopenTicket(String ticketId);
}

class SupabaseSupportRepository implements SupportRepository {
  SupabaseSupportRepository(this._config);

  final SupabaseConfig _config;
  static const _guestTokenKey = 'clean_house_support_guest_token_v1';

  Future<String> _getOrCreateGuestToken() async {
    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_guestTokenKey);
    if (existing != null && existing.length >= 16) return existing;
    final rng = Random.secure();
    final bytes = List<int>.generate(24, (_) => rng.nextInt(256));
    final token = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await prefs.setString(_guestTokenKey, token);
    return token;
  }

  @override
  Future<List<FaqItem>> fetchPublishedFaqs() async {
    if (!_config.isConfigured) {
      throw const NetworkFailure(
        'Unable to load FAQs right now. Please try again.',
      );
    }

    try {
      final rows = await Supabase.instance.client
          .from('faqs')
          .select(
            'id, question, answer, category, display_order, is_published, needs_review, updated_at',
          )
          .eq('is_published', true)
          .order('display_order', ascending: true);

      return (rows as List<dynamic>)
          .map((e) => FaqItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      AppLogger.error('Failed to fetch FAQs', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to load FAQs right now. Please check your connection and try again.',
      );
    }
  }

  @override
  Future<List<SupportTicket>> fetchMyTickets() async {
    if (!_config.isConfigured) {
      throw const NetworkFailure(
        'Unable to load support tickets right now.',
      );
    }

    try {
      final token = await _getOrCreateGuestToken();
      final rows = await Supabase.instance.client.rpc(
        'list_my_support_tickets',
        params: {'p_guest_token': token},
      );
      return (rows as List<dynamic>)
          .map((e) => SupportTicket.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e, st) {
      AppLogger.error('Failed to load tickets', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to load your support tickets right now. Please try again.',
      );
    }
  }

  @override
  Future<SupportTicket> createTicket({
    required String subject,
    required String category,
    required String description,
    String? bookingCode,
  }) async {
    if (subject.trim().length < 3) {
      throw const ValidationFailure('Please enter a brief subject.');
    }
    if (description.trim().length < 5) {
      throw const ValidationFailure('Please describe your issue.');
    }
    if (!_config.isConfigured) {
      throw const NetworkFailure(
        'Unable to submit ticket right now. Please check your connection.',
      );
    }

    try {
      final token = await _getOrCreateGuestToken();
      final raw = await Supabase.instance.client.rpc(
        'create_support_ticket',
        params: {
          'p_subject': subject.trim(),
          'p_category': category,
          'p_description': description.trim(),
          if (bookingCode != null && bookingCode.trim().isNotEmpty)
            'p_booking_code': bookingCode.trim().toUpperCase(),
          'p_guest_token': token,
        },
      );
      final map = raw as Map<String, dynamic>;
      final now = DateTime.now();
      return SupportTicket(
        id: map['id']?.toString() ?? '',
        ticketRef: map['ticket_ref']?.toString() ?? '',
        bookingCode: bookingCode?.trim().isNotEmpty == true
            ? bookingCode!.trim().toUpperCase()
            : null,
        subject: subject.trim(),
        category: category,
        description: description.trim(),
        status: map['status']?.toString() ?? 'Open',
        createdAt: now,
        updatedAt: now,
      );
    } catch (e, st) {
      AppLogger.error('Ticket creation failed', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to submit your ticket right now. Please try again.',
      );
    }
  }

  @override
  Future<List<SupportTicketMessage>> fetchTicketMessages(
    String ticketId,
  ) async {
    if (!_config.isConfigured) {
      throw const NetworkFailure('Unable to load ticket conversation.');
    }

    try {
      final token = await _getOrCreateGuestToken();
      final rows = await Supabase.instance.client.rpc(
        'get_support_ticket_messages_secure',
        params: {'p_ticket_id': ticketId, 'p_guest_token': token},
      );
      return (rows as List<dynamic>)
          .map((e) => SupportTicketMessage.fromJson(e as Map<String, dynamic>))
          .toList();
    } on PostgrestException catch (e) {
      if (e.message.contains('UNAUTHORIZED')) {
        throw const UnauthorizedFailure(
          'You do not have access to this support ticket.',
        );
      }
      throw const NetworkFailure(
        'Unable to load messages right now. Please try again.',
      );
    } catch (e, st) {
      AppLogger.error('Fetch messages failed', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to load messages right now. Please try again.',
      );
    }
  }

  @override
  Future<SupportTicketMessage> sendTicketMessage({
    required String ticketId,
    required String body,
  }) async {
    if (body.trim().isEmpty) {
      throw const ValidationFailure('Please enter a message.');
    }
    if (!_config.isConfigured) {
      throw const NetworkFailure('Unable to send message right now.');
    }

    try {
      final token = await _getOrCreateGuestToken();
      final raw = await Supabase.instance.client.rpc(
        'send_support_ticket_message_secure',
        params: {
          'p_ticket_id': ticketId,
          'p_body': body.trim(),
          'p_guest_token': token,
        },
      );
      return SupportTicketMessage.fromJson(raw as Map<String, dynamic>);
    } catch (e, st) {
      AppLogger.error('Send ticket message failed', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to send message right now. Please try again.',
      );
    }
  }

  @override
  Future<void> reopenTicket(String ticketId) async {
    if (!_config.isConfigured) {
      throw const NetworkFailure('Unable to reopen ticket right now.');
    }
    try {
      final token = await _getOrCreateGuestToken();
      await Supabase.instance.client.rpc(
        'reopen_support_ticket_secure',
        params: {'p_ticket_id': ticketId, 'p_guest_token': token},
      );
    } catch (e, st) {
      AppLogger.error('Reopen ticket failed', error: e, stackTrace: st);
      throw const NetworkFailure(
        'Unable to reopen this ticket right now. Please try again.',
      );
    }
  }
}
