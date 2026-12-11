const kSupportTicketCategories = <String>[
  'Booking Issue',
  'Payment Issue',
  'Service Quality',
  'Worker-related Issue',
  'Cancellation / Refund',
  'App / Technical Issue',
  'Other',
];

const kFaqCategories = <String>[
  'Account & Registration',
  'Services & Packages',
  'Booking & Scheduling',
  'Payments & Refunds',
  'Workers & Service Delivery',
  'Cancellation & Rescheduling',
  'Privacy & Security',
  'Technical Support',
];

class FaqItem {
  const FaqItem({
    required this.id,
    required this.question,
    required this.answer,
    required this.category,
    required this.displayOrder,
    required this.isPublished,
    required this.needsReview,
    required this.updatedAt,
  });

  factory FaqItem.fromJson(Map<String, dynamic> json) {
    return FaqItem(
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

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.ticketRef,
    required this.subject,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.bookingCode,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['id']?.toString() ?? '',
      ticketRef: json['ticket_ref']?.toString() ?? '',
      bookingCode: json['booking_code']?.toString(),
      subject: json['subject']?.toString() ?? '',
      category: json['category']?.toString() ?? 'Other',
      description: json['description']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Open',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String ticketRef;
  final String? bookingCode;
  final String subject;
  final String category;
  final String description;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
}

class SupportTicketMessage {
  const SupportTicketMessage({
    required this.id,
    required this.ticketId,
    required this.senderRole,
    required this.senderLabel,
    required this.body,
    required this.createdAt,
  });

  factory SupportTicketMessage.fromJson(Map<String, dynamic> json) {
    return SupportTicketMessage(
      id: json['id']?.toString() ?? '',
      ticketId: json['ticket_id']?.toString() ?? '',
      senderRole: json['sender_role']?.toString() ?? 'customer',
      senderLabel: json['sender_label']?.toString() ?? 'Customer',
      body: json['body']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  final String id;
  final String ticketId;
  final String senderRole;
  final String senderLabel;
  final String body;
  final DateTime createdAt;

  bool get isSupportReply =>
      senderRole == 'admin' || senderRole == 'support';
}
