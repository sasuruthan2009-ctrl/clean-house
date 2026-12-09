import 'dart:async';

import 'package:clean_house_core/clean_house_core.dart';
import 'package:customer_app/features/chatbot/data/chat_repository.dart';
import 'package:customer_app/features/chatbot/domain/chat_models.dart';
import 'package:customer_app/features/chatbot/domain/chat_provider.dart';
import 'package:customer_app/features/chatbot/presentation/chatbot_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _FakeChatRepository implements ChatRepository {
  bool shouldFail = false;
  Completer<String>? pendingCompleter;
  int calls = 0;

  @override
  Future<String> sendMessage(
    String message, {
    List<ChatMessage> history = const [],
  }) async {
    calls++;
    if (pendingCompleter != null) {
      return pendingCompleter!.future;
    }
    if (shouldFail) {
      throw const NetworkFailure('Simulated network error');
    }
    if (message.toLowerCase().contains('pest')) {
      return 'Pest control is currently unavailable in our confirmed catalog.';
    }
    if (message.toLowerCase().contains('where is my cleaning team')) {
      return 'Booking lookups require verified authorization. Please check Tracking.';
    }
    return 'We offer Regular Home, Deep, Kitchen, Bathroom, Sofa, Carpet, and Window cleaning.';
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Chatbot renders welcome, rejects empty input, and sends messages',
      (tester) async {
    final repo = _FakeChatRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: ChatbotPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Clean House support assistant'),
      findsOneWidget,
    );

    // Reject empty message
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Please enter a message before sending.'), findsOneWidget);
    expect(repo.calls, 0);

    // Loading state + response
    repo.pendingCompleter = Completer<String>();
    await tester.enterText(
      find.byType(TextField),
      'What cleaning services do you offer?',
    );
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();
    expect(find.text('Clean House Assistant is typing...'), findsOneWidget);

    repo.pendingCompleter!.complete(
      'We offer Regular Home, Deep, Kitchen, Bathroom, Sofa, Carpet, and Window cleaning.',
    );
    repo.pendingCompleter = null;
    await tester.pumpAndSettle();
    expect(find.textContaining('Regular Home, Deep, Kitchen'), findsOneWidget);
  });

  testWidgets('Network failure shows error banner and retry recovers',
      (tester) async {
    final repo = _FakeChatRepository()..shouldFail = true;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: ChatbotPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'How do I book?');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Simulated network error'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Retry'), findsNothing);
    expect(find.textContaining('Regular Home, Deep, Kitchen'), findsOneWidget);
  });

  testWidgets('Long responses render cleanly without overflow', (tester) async {
    final repo = _FakeChatRepository()
      ..pendingCompleter = Completer<String>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [chatRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: ChatbotPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Tell me everything');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump();

    final longText = List.filled(12, 'Room-by-room sanitization details.').join(' ');
    repo.pendingCompleter!.complete(longText);
    await tester.pumpAndSettle();

    expect(find.textContaining('Room-by-room sanitization'), findsOneWidget);
  });
}
