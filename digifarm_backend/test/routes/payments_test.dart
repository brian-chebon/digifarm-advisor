import 'package:test/test.dart';

import '../../lib/services/mpesa_service.dart';

void main() {
  group('MpesaService', () {
    late MpesaService service;

    setUp(() {
      service = MpesaService();
    });

    test('should process successful callback', () {
      final callbackData = {
        'Body': {
          'stkCallback': {
            'MerchantRequestID': '12345',
            'CheckoutRequestID': '67890',
            'ResultCode': 0,
            'ResultDesc': 'The service request is processed successfully.',
            'CallbackMetadata': {
              'Item': [
                {'Name': 'Amount', 'Value': 1000.0},
                {'Name': 'MpesaReceiptNumber', 'Value': 'ABC123XYZ'},
                {'Name': 'PhoneNumber', 'Value': 254712345678},
              ],
            },
          },
        },
      };

      final result = service.processCallback(callbackData);

      expect(result['success'], true);
      expect(result['mpesa_receipt'], 'ABC123XYZ');
      expect(result['amount'], 1000.0);
    });

    test('should handle failed callback', () {
      final callbackData = {
        'Body': {
          'stkCallback': {
            'ResultCode': 1032,
            'ResultDesc': 'Request cancelled by user.',
          },
        },
      };

      final result = service.processCallback(callbackData);
      expect(result['success'], false);
    });
  });
}
