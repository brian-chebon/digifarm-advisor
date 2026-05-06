import 'package:dio/dio.dart';

import '../config/env.dart';

class SmsService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'https://api.africastalking.com/version1',
    headers: {
      'Accept': 'application/json',
      'Content-Type': 'application/x-www-form-urlencoded',
    },
  ));

  /// Send SMS via Africa's Talking
  Future<Map<String, dynamic>> sendSms({
    required String to,
    required String message,
  }) async {
    final response = await _dio.post(
      '/messaging',
      data: {
        'username': Env.atUsername,
        'to': to,
        'message': message,
        'from': Env.atShortcode,
      },
      options: Options(
        headers: {'apiKey': Env.atApiKey},
      ),
    );

    return response.data as Map<String, dynamic>;
  }

  /// Send bulk SMS alerts (e.g., price updates)
  Future<void> sendBulkAlert({
    required List<String> phoneNumbers,
    required String message,
  }) async {
    // Africa's Talking supports comma-separated recipients
    final recipients = phoneNumbers.join(',');
    await sendSms(to: recipients, message: message);
  }

  /// Handle USSD callback from Africa's Talking
  Map<String, String> handleUssdCallback({
    required String sessionId,
    required String phoneNumber,
    required String text,
  }) {
    String response;

    if (text.isEmpty) {
      // Initial USSD menu
      response = 'CON Welcome to DigiFarm Advisor\n'
          '1. Check Crop Prices\n'
          '2. Post a Listing\n'
          '3. My Orders';
    } else if (text == '1') {
      response = 'CON Select Crop:\n'
          '1. Maize\n'
          '2. Beans\n'
          '3. Potatoes\n'
          '4. Wheat';
    } else if (text.startsWith('1*')) {
      // Price lookup response
      // TODO: Fetch actual price from database
      final crops = {
        '1*1': 'Maize',
        '1*2': 'Beans',
        '1*3': 'Potatoes',
        '1*4': 'Wheat',
      };
      final crop = crops[text] ?? 'Unknown';
      response = 'END $crop price: KSh 5,000/bag\n'
          'Last updated: Today';
    } else {
      response = 'END Thank you for using DigiFarm Advisor.';
    }

    return {
      'sessionId': sessionId,
      'response': response,
    };
  }
}
