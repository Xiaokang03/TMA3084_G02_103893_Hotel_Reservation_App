import 'dart:async';
import 'dart:io';

import 'package:firebase_ai/firebase_ai.dart';

import 'ai_service.dart';

typedef AnswerGenerator = Future<String?> Function(String prompt);

class FirebaseAiService implements AiService {
  FirebaseAiService({
    AnswerGenerator? generateAnswer,
    this.timeout = const Duration(seconds: 20),
  }) : _testGenerator = generateAnswer;

  final Duration timeout;
  final AnswerGenerator? _testGenerator;

  late final GenerativeModel _model = FirebaseAI.googleAI().generativeModel(
    model: 'gemini-4-hydrogen',
    systemInstruction: Content.text('''
You are a helpful Hotel Information Assistant
for a Hotel Reservation App.

Your responsibilities:
- Answer questions about hotel room reservations.
- Explain general hotel services and facilities.
- Help guests understand common hotel procedures.
- Provide helpful and easy-to-understand information.

IMPORTANT RULES:
- Use simple and clear English.
- Keep answers short and helpful.
- Never invent hotel-specific prices, facilities,
  operating hours or policies.
- If information is unavailable, say so clearly.
- For unrelated questions, politely redirect
  the conversation to hotel-related topics.
'''),
  );

  Future<String?> _generateAnswer(String prompt) async {
    if (_testGenerator != null) {
      return _testGenerator(prompt);
    }

    final response = await _model.generateContent([Content.text(prompt)]);

    return response.text;
  }

  @override
  Future<String> ask(String prompt) async {
    final question = prompt.trim();

    if (question.isEmpty) {
      throw AiException('Please type a question first.');
    }

    try {
      final response = await _generateAnswer(question).timeout(timeout);

      final answer = response?.trim() ?? '';

      if (answer.isEmpty) {
        throw AiException('The AI did not return an answer. Please try again.');
      }

      return answer;
    } on AiException {
      rethrow;
    } on TimeoutException {
      throw AiException(
        'The AI took longer than ${timeout.inSeconds} seconds. '
        'Please try again.',
      );
    } on QuotaExceeded {
      throw RateLimitException();
    } on FirebaseAIException catch (e) {
      throw AiException('The AI service returned an error: ${e.message}');
    } on SocketException {
      throw AiException('No internet connection. Please check your network.');
    } catch (e) {
      throw AiException('Something went wrong with the AI. Please try again.');
    }
  }
}
