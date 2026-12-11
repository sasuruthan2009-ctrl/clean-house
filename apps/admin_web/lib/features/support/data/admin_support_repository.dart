import 'package:clean_house_core/clean_house_core.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const kAdminTicketStatuses = <String>[
  'Open',
  'In Progress',
  'Waiting on Customer',
  'Resolved',
  'Closed',
];

const kAdminTicketCategories = <String>[
  'Booking Issue',
  'Payment Issue',
  'Service Quality',
  'Worker-related Issue',
  'Cancellation / Refund',
  'App / Technical Issue',
  'Other',
];

const kAdminFaqCategories = <String>[
  'Account & Registration',
  'Services & Packages',
  'Booking & Scheduling',
  'Payments & Refunds',
  'Workers & Service Delivery',
  'Cancellation & Rescheduling',
  'Privacy & Security',
  'Technical Support',
];

class AdminTicket {
  const AdminTicket({
    required this.id,
    required this.ticketRef,
    required this.subject,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.userId,
    this.bookingCode,
    this.assignedAdminId,
  });

  factory AdminTicket.fromJson(Map<String, dynamic> json) {
    return AdminTicket(
      id: json['id']?.toString() ?? '',
      ticketRef: json['ticket_ref']?.toString() ?? '',
      userId: json['user_id']?.toString(),
      bookingCode: json['booking_code']?.toString(),
      subject: json['subject']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Other',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Open',
      assignedAdminId: json['assigned_admin_id']?.toString(),
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String ticketRef;
  final String? userId;
  final String? bookingCode;
  final String subject;
  final String category;
  final String description;
  final String status;
  final String? assignedAdminId;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class AdminTicketMessage {
  const AdminTicketMessage({
    required this.id,
    required this.senderRole,
    required this.senderLabel,
    required this.body,
    required this.createdAt,
  });

  factory AdminTicketMessage.fromJson(Map<String, dynamic> json) {
    return AdminTicketMessage(
      id: json['id']?.toString() ?? '',
      senderRole: json['sender_role']?.toString() ?? 'customer',
      senderLabel: json['sender_label']?.toString() ?? 'Customer',
      body: json['body']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String senderRole;
  final String senderLabel;
  final String body;
  final DateTime createdAt;
}

class AdminInternalNote {
  const AdminInternalNote({
    required this.id,
    required this.note,
    required this.createdAt,
  });

  factory AdminInternalNote.fromJson(Map<String, dynamic> json) {
    return AdminInternalNote(
      id: json['id']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String note;
  final DateTime createdAt;
}

class AdminTicketStatusEntry {
  const AdminTicketStatusEntry({
    required this.fromStatus,
    required this.toStatus,
    required this.changedAt,
  });

  factory AdminTicketStatusEntry.fromJson(Map<String, dynamic> json) {
    return AdminTicketStatusEntry(
      fromStatus: json['from_status']?.toString(),
      toStatus: json['to_status']?.toString() ?? '',
      changedAt: DateTime.tryParse(json['changed_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String? fromStatus;
  final String toStatus;
  final DateTime changedAt;
}

class AdminFaqItem {
  const AdminFaqItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.category,
    required this.displayOrder,
    required this.isPublished,
    required this.needsReview,
    required this.updatedAt,
  });

  factory AdminFaqItem.fromJson(Map<String, dynamic> json) {
    return AdminFaqItem(
      id: json['id']?.toString() ?? '',
      question: json['question']?.toString() ?? '',
      answer: json['answer']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Other',
      displayOrder: (json['display_order'] as num?)?.toInt() ?? 0,
      isPublished: json['is_published'] == true,
      needsReview: json['needs_review'] == true,
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String question;
  final String answer;
  final String category;
  final int displayOrder;
  final bool isPublished;
  final bool needsReview;
  final DateTime updatedAt;
}

abstract interface class AdminSupportRepository {
  Future<List<AdminTicket>> fetchTickets({
    String? status,
    String? category,
    String? searchRef,
  });
  Future<List<AdminTicketMessage>> fetchMessages(String ticketId);
  Future<List<AdminInternalNote>> fetchInternalNotes(String ticketId);
  Future<List<AdminTicketStatusEntry>> fetchStatusHistory(String ticketId);
  Future<void> replyToTicket(String ticketId, String body);
  Future<void> addInternalNote(String ticketId, String note);
  Future<void> updateTicketStatus({
    required String ticketId,
    required String fromStatus,
    required String toStatus,
  });
  Future<void> assignTicketToSelf(String ticketId);
  Future<List<AdminFaqItem>> fetchFaqs();
  Future<void> upsertFaq({
    String? id,
    required String question,
    required String answer,
    required String category,
    required int displayOrder,
    required bool isPublished,
    bool needsReview = false,
  });
  Future<void> toggleFaqPublished(String id, bool published);
}

class SupabaseAdminSupportRepository implements AdminSupportRepository {
  SupabaseAdminSupportRepository(this._config);

  final SupabaseConfig _config;

  bool get _hasClient => _config.isConfigured;

  Future<void> _audit(String action, String targetType, String targetId) async {
    if (!_hasClient) return;
    final actor = Supabase.instance.client.auth.currentUser;
    await Supabase.instance.client.from('admin_audit_logs').insert({
      'actor_user_id': actor?.id,
      'action': action,
      'target_type': targetType,
      'target_id': targetId,
    });
  }

  @override
  Future<List<AdminTicket>> fetchTickets({
    String? status,
    String? category,
    String? searchRef,
  }) async {
    if (!_hasClient) return const [];
    var query = Supabase.instance.client.from('support_tickets').select();
    if (status != null && status.isNotEmpty) {
      query = query.eq('status', status);
    }
    if (category != null && category.isNotEmpty) {
      query = query.eq('category', category);
    }
    if (searchRef != null && searchRef.trim().isNotEmpty) {
      query = query.ilike('ticket_ref', '%${searchRef.trim()}%');
    }
    final rows = await query.order('updated_at', ascending: false).limit(100);
    return (rows as List<dynamic>)
        .map((e) => AdminTicket.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AdminTicketMessage>> fetchMessages(String ticketId) async {
    if (!_hasClient) return const [];
    final rows = await Supabase.instance.client
        .from('support_ticket_messages')
        .select()
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: true);
    return (rows as List<dynamic>)
        .map((e) => AdminTicketMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AdminInternalNote>> fetchInternalNotes(String ticketId) async {
    if (!_hasClient) return const [];
    final rows = await Supabase.instance.client
        .from('support_ticket_internal_notes')
        .select()
        .eq('ticket_id', ticketId)
        .order('created_at', ascending: false);
    return (rows as List<dynamic>)
        .map((e) => AdminInternalNote.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<List<AdminTicketStatusEntry>> fetchStatusHistory(
    String ticketId,
  ) async {
    if (!_hasClient) return const [];
    final rows = await Supabase.instance.client
        .from('support_ticket_status_history')
        .select()
        .eq('ticket_id', ticketId)
        .order('changed_at', ascending: false);
    return (rows as List<dynamic>)
        .map((e) => AdminTicketStatusEntry.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> replyToTicket(String ticketId, String body) async {
    if (!_hasClient) {
      throw const ConfigurationFailure('Supabase configuration required.');
    }
    final actor = Supabase.instance.client.auth.currentUser;
    await Supabase.instance.client.from('support_ticket_messages').insert({
      'ticket_id': ticketId,
      'sender_user_id': actor?.id,
      'sender_role': 'support',
      'sender_label': 'Clean House Support',
      'body': body.trim(),
    });
    await Supabase.instance.client
        .from('support_tickets')
        .update({'updated_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', ticketId);
    await _audit('reply_support_ticket', 'support_ticket', ticketId);
  }

  @override
  Future<void> addInternalNote(String ticketId, String note) async {
    if (!_hasClient) {
      throw const ConfigurationFailure('Supabase configuration required.');
    }
    final actor = Supabase.instance.client.auth.currentUser;
    await Supabase.instance.client.from('support_ticket_internal_notes').insert({
      'ticket_id': ticketId,
      'author_user_id': actor?.id,
      'note': note.trim(),
    });
    await _audit('add_internal_note', 'support_ticket', ticketId);
  }

  @override
  Future<void> updateTicketStatus({
    required String ticketId,
    required String fromStatus,
    required String toStatus,
  }) async {
    if (!_hasClient) {
      throw const ConfigurationFailure('Supabase configuration required.');
    }
    final actor = Supabase.instance.client.auth.currentUser;
    await Supabase.instance.client.from('support_tickets').update({
      'status': toStatus,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', ticketId);
    await Supabase.instance.client.from('support_ticket_status_history').insert({
      'ticket_id': ticketId,
      'from_status': fromStatus,
      'to_status': toStatus,
      'changed_by': actor?.id,
    });
    await _audit('update_ticket_status_$toStatus', 'support_ticket', ticketId);
  }

  @override
  Future<void> assignTicketToSelf(String ticketId) async {
    if (!_hasClient) {
      throw const ConfigurationFailure('Supabase configuration required.');
    }
    final actor = Supabase.instance.client.auth.currentUser;
    if (actor == null) return;
    await Supabase.instance.client.from('support_tickets').update({
      'assigned_admin_id': actor.id,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', ticketId);
    await _audit('assign_ticket', 'support_ticket', ticketId);
  }

  @override
  Future<List<AdminFaqItem>> fetchFaqs() async {
    if (!_hasClient) return const [];
    final rows = await Supabase.instance.client
        .from('faqs')
        .select()
        .order('display_order', ascending: true);
    return (rows as List<dynamic>)
        .map((e) => AdminFaqItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> upsertFaq({
    String? id,
    required String question,
    required String answer,
    required String category,
    required int displayOrder,
    required bool isPublished,
    bool needsReview = false,
  }) async {
    if (!_hasClient) {
      throw const ConfigurationFailure('Supabase configuration required.');
    }
    final payload = {
      'question': question.trim(),
      'answer': answer.trim(),
      'category': category,
      'display_order': displayOrder,
      'is_published': isPublished,
      'needs_review': needsReview,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };

    if (id == null || id.isEmpty) {
      final inserted = await Supabase.instance.client
          .from('faqs')
          .insert(payload)
          .select('id')
          .single();
      await _audit('create_faq', 'faq', inserted['id'].toString());
    } else {
      await Supabase.instance.client.from('faqs').update(payload).eq('id', id);
      await _audit('update_faq', 'faq', id);
    }
  }

  @override
  Future<void> toggleFaqPublished(String id, bool published) async {
    if (!_hasClient) {
      throw const ConfigurationFailure('Supabase configuration required.');
    }
    await Supabase.instance.client.from('faqs').update({
      'is_published': published,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', id);
    await _audit(
      published ? 'publish_faq' : 'unpublish_faq',
      'faq',
      id,
    );
  }
}
