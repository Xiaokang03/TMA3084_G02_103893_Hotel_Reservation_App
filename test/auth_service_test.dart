import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';

void main() {
  group('AuthService Tests', () {
    late MockFirebaseAuth mockAuth;
    late AuthService authService;

    setUp(() {
      mockAuth = MockFirebaseAuth();
      authService = AuthService(firebaseAuth: mockAuth);
    });

    test('registers a new user successfully', () async {
      await authService.register(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(authService.currentUser, isNotNull);
      expect(authService.currentUser?.email, 'test@example.com');
    });

    test('logs in an existing user successfully', () async {
      await authService.register(
        email: 'test@example.com',
        password: 'password123',
      );

      await authService.logout();

      await authService.login(
        email: 'test@example.com',
        password: 'password123',
      );

      expect(authService.currentUser, isNotNull);
      expect(authService.currentUser?.email, 'test@example.com');
    });

    test('logs out the current user successfully', () async {
      await authService.register(
        email: 'test@example.com',
        password: 'password123',
      );

      await authService.logout();

      expect(authService.currentUser, isNull);
    });

    test('trims whitespace from the email address', () async {
      await authService.register(
        email: '  test@example.com  ',
        password: 'password123',
      );

      expect(authService.currentUser?.email, 'test@example.com');
    });
  });
}
