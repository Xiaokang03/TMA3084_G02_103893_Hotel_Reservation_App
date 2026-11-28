import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/validators.dart';

void main() {
  group('validateName', () {
    test('rejects null', () {
      expect(validateName(null), 'Please enter your name');
    });

    test('rejects empty or blank name', () {
      expect(validateName(''), 'Please enter your name');
      expect(validateName('   '), 'Please enter your name');
    });

    test('rejects name shorter than 3 characters', () {
      expect(validateName('Al'), 'Name must have at least 3 characters');
    });

    test('accepts valid names', () {
      expect(validateName('Ali'), isNull);
      expect(validateName('Siti Aminah'), isNull);
    });
  });

  group('validateEmail', () {
    test('rejects empty email', () {
      expect(validateEmail(''), 'Please enter your email');
    });

    test('rejects invalid email', () {
      expect(validateEmail('invalid-email'), 'Enter a valid email address');
    });

    test('accepts valid email', () {
      expect(validateEmail('ali@example.com'), isNull);
    });
  });

  group('validatePhone', () {
    test('rejects empty phone', () {
      expect(validatePhone(''), 'Please enter your phone number');
    });

    test('rejects phone with fewer than 10 digits', () {
      expect(validatePhone('12345'), 'Use 10 or 11 digits, numbers only');
    });

    test('rejects phone with more than 11 digits', () {
      expect(
        validatePhone('123456789012'),
        'Use 10 or 11 digits, numbers only',
      );
    });

    test('accepts 10 or 11 digits', () {
      expect(validatePhone('0123456789'), isNull);
      expect(validatePhone('01234567890'), isNull);
    });
  });

  group('validateCheckIn', () {
    test('rejects null date', () {
      expect(validateCheckIn(null), 'Choose a check-in date');
    });

    test('accepts selected date', () {
      expect(validateCheckIn(DateTime(2026, 12, 20)), isNull);
    });
  });

  group('validateAgreement', () {
    test('rejects unaccepted policy', () {
      expect(validateAgreement(false), 'Please accept the hotel policy');
    });

    test('accepts agreed policy', () {
      expect(validateAgreement(true), isNull);
    });
  });
}
