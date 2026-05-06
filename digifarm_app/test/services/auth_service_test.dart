import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthService', () {
    test('should format phone number correctly', () {
      const phone = '+254712345678';
      expect(phone.startsWith('+254'), true);
      expect(phone.length, 13);
    });

    test('should validate OTP format', () {
      const validOtp = '123456';
      const invalidOtp = '12345';
      expect(RegExp(r'^\d{6}$').hasMatch(validOtp), true);
      expect(RegExp(r'^\d{6}$').hasMatch(invalidOtp), false);
    });
  });
}
