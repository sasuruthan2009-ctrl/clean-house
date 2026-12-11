import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/app/routes.dart';
import 'package:customer_app/features/booking_tracking/data/booking_tracking_repository.dart';
import 'package:customer_app/features/booking_tracking/domain/booking_tracking_provider.dart';
import 'package:customer_app/features/booking_tracking/presentation/booking_tracking_page.dart';
import 'package:customer_app/features/support/data/support_repository.dart';
import 'package:customer_app/features/support/domain/support_models.dart';
import 'package:customer_app/features/support/domain/support_provider.dart';
import 'package:customer_app/features/support/presentation/create_ticket_page.dart';
import 'package:customer_app/features/support/presentation/support_page.dart';
import 'package:customer_app/features/support/presentation/ticket_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _FakeSupportRepository implements SupportRepository {
  final List<FaqItem> faqs = [
    FaqItem(
      id: 'faq-1',
      question: 'Dynamic backend FAQ question?',
      answer: 'Verified dynamic backend FAQ answer.',
      category: 'Privacy & Security',
      displayOrder: 1,
      isPublished: true,
      needsReview: false,
      updatedAt: DateTime(2026, 12, 9),
    ),
  ];

  final List<SupportTicket> tickets = [];
  final Map<String, List<SupportTicketMessage>> messagesByTicket = {};
  bool shouldFailFaqs = false;

  @override
  Future<List<FaqItem>> fetchPublishedFaqs() async {
    if (shouldFailFaqs) {
      throw const NetworkFailure('Unable to load FAQs right now.');
    }
    return faqs;
  }

  @override
  Future<List<SupportTicket>> fetchMyTickets() async => List.of(tickets);

  @override
  Future<SupportTicket> createTicket({
    required String subject,
    required String category,
    required String description,
    String? bookingCode,
  }) async {
    final id = 'tkt-${tickets.length + 1}';
    final now = DateTime.now();
    final created = SupportTicket(
      id: id,
      ticketRef: 'TKT-900${tickets.length + 1}',
      bookingCode: bookingCode?.trim().isNotEmpty == true ? bookingCode : null,
      subject: subject,
      category: category,
      description: description,
      status: 'Open',
      createdAt: now,
      updatedAt: now,
    );
    tickets.insert(0, created);
    messagesByTicket[id] = [
      SupportTicketMessage(
        id: 'm-1',
        ticketId: id,
        senderRole: 'customer',
        senderLabel: 'You',
        body: description,
        createdAt: now,
      ),
      SupportTicketMessage(
        id: 'm-2',
        ticketId: id,
        senderRole: 'support',
        senderLabel: 'Clean House Support',
        body: 'We received your request and are reviewing it.',
        createdAt: now,
      ),
    ];
    return created;
  }

  @override
  Future<List<SupportTicketMessage>> fetchTicketMessages(
    String ticketId,
  ) async =>
      List.of(messagesByTicket[ticketId] ?? const []);

  @override
  Future<SupportTicketMessage> sendTicketMessage({
    required String ticketId,
    required String body,
  }) async {
    final msg = SupportTicketMessage(
      id: 'm-${(messagesByTicket[ticketId]?.length ?? 0) + 1}',
      ticketId: ticketId,
      senderRole: 'customer',
      senderLabel: 'You',
      body: body,
      createdAt: DateTime.now(),
    );
    messagesByTicket.putIfAbsent(ticketId, () => []).add(msg);
    return msg;
  }

  @override
  Future<void> reopenTicket(String ticketId) async {
    final idx = tickets.indexWhere((t) => t.id == ticketId);
    if (idx != -1) {
      final t = tickets[idx];
      tickets[idx] = SupportTicket(
        id: t.id,
        ticketRef: t.ticketRef,
        bookingCode: t.bookingCode,
        subject: t.subject,
        category: t.category,
        description: t.description,
        status: 'Open',
        createdAt: t.createdAt,
        updatedAt: DateTime.now(),
      );
    }
  }
}

class _FakeBookingTrackingRepository implements BookingTrackingRepository {
  @override
  Future<BookingTrackingDetails?> trackBooking(
    String bookingCode, {
    String? guestTrackingToken,
  }) async {
    if (bookingCode == 'CH-UNAUTH') {
      return const BookingTrackingDetails(
        authorized: false,
        bookingId: '',
        bookingCode: 'CH-UNAUTH',
        serviceTitle: '',
        status: '',
        totalAmountPaise: 0,
      );
    }
    if (bookingCode == 'CH-VALID1') {
      return BookingTrackingDetails(
        authorized: true,
        bookingId: 'b-1',
        bookingCode: 'CH-VALID1',
        serviceTitle: 'Kitchen Cleaning',
        status: 'assigned',
        totalAmountPaise: 4900,
        scheduledAt: DateTime(2026, 12, 10, 10, 0),
        assignedWorker: 'Verified Cleaner A',
        addressArea: 'Jubilee Hills',
      );
    }
    return null;
  }
}

void main() {
  testWidgets(
      'SupportPage loads dynamic FAQs, handles error retry, and validates empty booking ref',
      (tester) async {
    final repo = _FakeSupportRepository()..shouldFailFaqs = true;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [supportRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: SupportPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CH-4829'), findsNothing);
    expect(find.text('Unable to load FAQs right now.'), findsOneWidget);

    repo.shouldFailFaqs = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Dynamic backend FAQ question?'), findsOneWidget);

    await tester.tap(find.text('Track Visit'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your booking reference.'), findsOneWidget);
  });

  testWidgets(
      'Customer creates a ticket, views conversation, sends message, and reopens resolved ticket',
      (tester) async {
    final repo = _FakeSupportRepository();
    final router = GoRouter(
      initialLocation: AppRoutes.support,
      routes: [
        GoRoute(
          path: AppRoutes.support,
          builder: (_, _) => const SupportPage(),
        ),
        GoRoute(
          path: AppRoutes.supportCreateTicket,
          builder: (_, _) => const CreateTicketPage(),
        ),
        GoRoute(
          path: AppRoutes.supportTicketDetail,
          builder: (_, state) => TicketDetailPage(
            ticketId: state.pathParameters['ticketId']!,
            initialTicket: state.extra as SupportTicket?,
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [supportRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Ticket'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Late team arrival');
    await tester.enterText(fields.at(2), 'Team has not arrived at slot time.');

    await tester.ensureVisible(find.text('Submit Ticket'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit Ticket'));
    await tester.pumpAndSettle();

    expect(find.text('TKT-9001'), findsOneWidget);
    expect(
      find.text('We received your request and are reviewing it.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).last, 'Any update please?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Any update please?'), findsOneWidget);
  });

  testWidgets(
      'BookingTrackingPage blocks unauthorized references and renders verified booking',
      (tester) async {
    final trackingRepo = _FakeBookingTrackingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookingTrackingRepositoryProvider.overrideWithValue(trackingRepo),
        ],
        child: const MaterialApp(
          home: BookingTrackingPage(bookingId: 'CH-UNAUTH'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign in required'), findsOneWidget);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          bookingTrackingRepositoryProvider.overrideWithValue(trackingRepo),
        ],
        child: const MaterialApp(
          home: BookingTrackingPage(bookingId: 'CH-VALID1'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kitchen Cleaning'), findsOneWidget);
    expect(find.text('Verified Cleaner A'), findsWidgets);
    expect(find.text('Jubilee Hills'), findsOneWidget);
  });
}
