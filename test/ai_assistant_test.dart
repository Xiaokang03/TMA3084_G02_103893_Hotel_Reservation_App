import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hotel_reservation_app/ai_assistant_page.dart';
import 'package:hotel_reservation_app/ai_service.dart';

// Mock AI service for testing.
// It does not call the real Gemini API.
class MockAiService implements AiService {
  Future<String> Function(String prompt)? onAsk;

  final List<String> receivedPrompts = [];

  @override
  Future<String> ask(String prompt) async {
    receivedPrompts.add(prompt);

    if (onAsk != null) {
      return onAsk!(prompt);
    }

    return 'This is a mock AI response.';
  }
}

void main() {
  late MockAiService mockAiService;

  setUp(() {
    mockAiService = MockAiService();
  });

  Widget createTestWidget() {
    return MaterialApp(home: AiAssistantPage(aiService: mockAiService));
  }

  group('AI Assistant Tests', () {
    // TC-AI-001
    testWidgets('TC-AI-001: AI Assistant page loads successfully', (
      tester,
    ) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(AiAssistantPage), findsOneWidget);
    });

    // TC-AI-002
    testWidgets('TC-AI-002: App bar displays correct title', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('AI Assistant'), findsOneWidget);
    });

    // TC-AI-003
    testWidgets('TC-AI-003: Welcome message is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.text('How can I help you?'), findsOneWidget);
    });

    // TC-AI-004
    testWidgets('TC-AI-004: Chat input field is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byType(TextField), findsOneWidget);
    });

    // TC-AI-005
    testWidgets('TC-AI-005: Send button is displayed', (tester) async {
      await tester.pumpWidget(createTestWidget());

      expect(find.byIcon(Icons.send), findsOneWidget);
    });

    // TC-AI-006
    testWidgets('TC-AI-006: User can type a message', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.enterText(
        find.byType(TextField),
        'What hotel services are available?',
      );

      expect(find.text('What hotel services are available?'), findsOneWidget);
    });

    // TC-AI-007
    testWidgets('TC-AI-007: Empty message is not sent', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(mockAiService.receivedPrompts, isEmpty);
      expect(find.text('AI is thinking...'), findsNothing);
    });

    // TC-AI-008
    testWidgets('TC-AI-008: User message appears in chat', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.enterText(find.byType(TextField), 'Hello AI');

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(find.text('Hello AI'), findsOneWidget);
      expect(mockAiService.receivedPrompts, contains('Hello AI'));
    });

    // TC-AI-009
    testWidgets('TC-AI-009: Loading indicator appears while waiting', (
      tester,
    ) async {
      final completer = Completer<String>();

      mockAiService.onAsk = (_) => completer.future;

      await tester.pumpWidget(createTestWidget());

      await tester.enterText(
        find.byType(TextField),
        'Tell me about hotel facilities',
      );

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      expect(find.text('AI is thinking...'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete('Hotels provide different facilities.');
      await tester.pump();
      await tester.pump();

      expect(find.text('AI is thinking...'), findsNothing);
    });

    // TC-AI-010
    testWidgets('TC-AI-010: AI response appears in chat', (tester) async {
      mockAiService.onAsk = (_) async {
        return 'Hotels provide room service and Wi-Fi.';
      };

      await tester.pumpWidget(createTestWidget());

      await tester.enterText(
        find.byType(TextField),
        'What facilities are available?',
      );

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('Hotels provide room service and Wi-Fi.'),
        findsOneWidget,
      );
    });

    // TC-AI-011
    testWidgets('TC-AI-011: Multiple messages can be sent', (tester) async {
      await tester.pumpWidget(createTestWidget());

      // First message
      await tester.enterText(find.byType(TextField), 'Hello');

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();
      await tester.pump();

      // Second message
      await tester.enterText(
        find.byType(TextField),
        'Tell me about hotel services',
      );

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();
      await tester.pump();

      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('Tell me about hotel services'), findsOneWidget);

      expect(mockAiService.receivedPrompts.length, 2);
    });

    // TC-AI-012
    testWidgets('TC-AI-012: AI error message is displayed', (tester) async {
      mockAiService.onAsk = (_) async {
        throw AiException('AI service is unavailable.');
      };

      await tester.pumpWidget(createTestWidget());

      await tester.enterText(find.byType(TextField), 'Hello AI');

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();
      await tester.pump();

      expect(find.text('AI service is unavailable.'), findsOneWidget);
    });

    // TC-AI-013
    testWidgets('TC-AI-013: Unexpected error is handled', (tester) async {
      mockAiService.onAsk = (_) async {
        throw Exception('Unexpected error');
      };

      await tester.pumpWidget(createTestWidget());

      await tester.enterText(find.byType(TextField), 'Hello AI');

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();
      await tester.pump();

      expect(
        find.text('Something went wrong. Please try again.'),
        findsOneWidget,
      );
    });

    // TC-AI-014
    testWidgets('TC-AI-014: Input field clears after sending', (tester) async {
      await tester.pumpWidget(createTestWidget());

      await tester.enterText(find.byType(TextField), 'Hello AI');

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      final textField = tester.widget<TextField>(find.byType(TextField));

      expect(textField.controller!.text, isEmpty);
    });

    // TC-AI-015
    testWidgets('TC-AI-015: Send button is disabled while loading', (
      tester,
    ) async {
      final completer = Completer<String>();

      mockAiService.onAsk = (_) => completer.future;

      await tester.pumpWidget(createTestWidget());

      await tester.enterText(find.byType(TextField), 'Hello AI');

      await tester.tap(find.byIcon(Icons.send));
      await tester.pump();

      final sendButton = tester.widget<IconButton>(
        find.ancestor(
          of: find.byIcon(Icons.send),
          matching: find.byType(IconButton),
        ),
      );

      expect(sendButton.onPressed, isNull);

      completer.complete('Hello! How can I help?');
      await tester.pump();
      await tester.pump();
    });
  });
}
