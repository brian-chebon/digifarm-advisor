import 'package:test/test.dart';

import '../../lib/services/sms_service.dart';

void main() {
  group('SmsService', () {
    late SmsService service;

    setUp(() {
      service = SmsService();
    });

    test('should handle initial USSD menu', () {
      final result = service.handleUssdCallback(
        sessionId: 'session-123',
        phoneNumber: '+254712345678',
        text: '',
      );

      expect(result['response'], contains('Welcome to DigiFarm'));
      expect(result['response'], startsWith('CON'));
    });

    test('should handle crop selection menu', () {
      final result = service.handleUssdCallback(
        sessionId: 'session-123',
        phoneNumber: '+254712345678',
        text: '1',
      );

      expect(result['response'], contains('Select Crop'));
      expect(result['response'], contains('Maize'));
    });

    test('should handle crop price lookup', () {
      final result = service.handleUssdCallback(
        sessionId: 'session-123',
        phoneNumber: '+254712345678',
        text: '1*1',
      );

      expect(result['response'], startsWith('END'));
      expect(result['response'], contains('Maize'));
    });
  });
}
