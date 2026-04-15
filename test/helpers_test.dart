import 'package:flutter_test/flutter_test.dart';
import 'package:biz_registry_user/utils/helpers.dart';

void main() {
  group('FormatHelper Tests', () {
    test('formatDate should return "Just now" for recent dates', () {
      final now = DateTime.now();
      expect(FormatHelper.formatDate(now), 'Just now');
    });

    test('formatDate should return minutes ago', () {
      final fiveMinutesAgo = DateTime.now().subtract(const Duration(minutes: 5));
      expect(FormatHelper.formatDate(fiveMinutesAgo), '5m ago');
    });

    test('formatDate should return hours ago', () {
      final twoHoursAgo = DateTime.now().subtract(const Duration(hours: 2));
      expect(FormatHelper.formatDate(twoHoursAgo), '2h ago');
    });

    test('formatDate should return "Yesterday"', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(FormatHelper.formatDate(yesterday), 'Yesterday');
    });

    test('formatDate should return days ago', () {
      final threeDaysAgo = DateTime.now().subtract(const Duration(days: 3));
      expect(FormatHelper.formatDate(threeDaysAgo), '3d ago');
    });

    test('truncate should truncate long text', () {
      expect(
        FormatHelper.truncate('This is a long text', 10),
        'This is a ...',
      );
    });

    test('truncate should not modify short text', () {
      expect(
        FormatHelper.truncate('Short', 10),
        'Short',
      );
    });

    test('capitalize should capitalize first letter', () {
      expect(FormatHelper.capitalize('hello'), 'Hello');
    });

    test('formatList should join items with separator', () {
      expect(
        FormatHelper.formatList(['a', 'b', 'c']),
        'a, b, c',
      );
    });
  });

  group('ValidationHelper Tests', () {
    test('isValidEmail should validate emails', () {
      expect(ValidationHelper.isValidEmail('test@example.com'), isTrue);
      expect(ValidationHelper.isValidEmail('invalid-email'), isFalse);
      expect(ValidationHelper.isValidEmail(null), isFalse);
      expect(ValidationHelper.isValidEmail(''), isFalse);
    });

    test('isValidPhone should validate phones', () {
      expect(ValidationHelper.isValidPhone('9841234567'), isTrue);
      expect(ValidationHelper.isValidPhone('01-4444444'), isTrue);
      expect(ValidationHelper.isValidPhone('123'), isFalse);
      expect(ValidationHelper.isValidPhone(null), isFalse);
    });

    test('isValidUrl should validate URLs', () {
      expect(ValidationHelper.isValidUrl('https://example.com'), isTrue);
      expect(ValidationHelper.isValidUrl('invalid'), isFalse);
      expect(ValidationHelper.isValidUrl(null), isFalse);
    });

    test('isNotEmpty should check non-empty strings', () {
      expect(ValidationHelper.isNotEmpty('hello'), isTrue);
      expect(ValidationHelper.isNotEmpty('  '), isFalse);
      expect(ValidationHelper.isNotEmpty(null), isFalse);
      expect(ValidationHelper.isNotEmpty(''), isFalse);
    });
  });

  group('MathHelper Tests', () {
    test('clamp should constrain values', () {
      expect(MathHelper.clamp(5, 0, 10), 5);
      expect(MathHelper.clamp(-5, 0, 10), 0);
      expect(MathHelper.clamp(15, 0, 10), 10);
    });

    test('generateId should return unique IDs', () {
      final id1 = MathHelper.generateId();
      final id2 = MathHelper.generateId();
      expect(id1, isNot(id2));
      expect(id1.length, greaterThan(10));
    });

    test('percentage should calculate correctly', () {
      expect(MathHelper.percentage(50, 100), 50.0);
      expect(MathHelper.percentage(25, 200), 12.5);
      expect(MathHelper.percentage(10, 0), 0.0);
    });
  });
}
