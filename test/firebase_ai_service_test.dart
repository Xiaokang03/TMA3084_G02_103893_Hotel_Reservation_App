import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/ai_service.dart';
import 'package:hotel_reservation_app/firebase_ai_service.dart';

void main() {
  group('FirebaseAiService Tests', () {
    test('returns an AI response successfully', () async {
      final service = FirebaseAiService(
        generateAnswer: (prompt) async {
          return 'Welcome to our hotel!';
        },
      );

      final result = await service.ask('Tell me about the hotel');

      expect(result, 'Welcome to our hotel!');
    });

    test('rejects an empty prompt', () async {
      final service = FirebaseAiService(
        generateAnswer: (prompt) async => 'Test response',
      );

      expect(() => service.ask('   '), throwsA(isA<AiException>()));
    });

    test('handles an empty AI response', () async {
      final service = FirebaseAiService(generateAnswer: (prompt) async => '');

      expect(
        () => service.ask('Tell me about the hotel'),
        throwsA(isA<AiException>()),
      );
    });

    test('handles an AI service error', () async {
      final service = FirebaseAiService(
        generateAnswer: (prompt) async {
          throw Exception('Connection failed');
        },
      );

      expect(
        () => service.ask('Tell me about the hotel'),
        throwsA(isA<AiException>()),
      );
    });

    test('handles request timeout', () async {
      final service = FirebaseAiService(
        timeout: const Duration(milliseconds: 10),
        generateAnswer: (prompt) {
          return Completer<String?>().future;
        },
      );

      expect(
        () => service.ask('Tell me about the hotel'),
        throwsA(isA<AiException>()),
      );
    });
  });
}
