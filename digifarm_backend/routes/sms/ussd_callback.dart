import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';

import '../../lib/services/sms_service.dart';

final _smsService = SmsService();

/// POST /sms/ussd_callback — Africa's Talking USSD webhook
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final body = jsonDecode(await context.request.body()) as Map<String, dynamic>;
    final sessionId = body['sessionId'] as String? ?? '';
    final phoneNumber = body['phoneNumber'] as String? ?? '';
    final text = body['text'] as String? ?? '';

    final result = _smsService.handleUssdCallback(
      sessionId: sessionId,
      phoneNumber: phoneNumber,
      text: text,
    );

    // USSD responses must be plain text
    return Response(body: result['response']);
  } catch (e) {
    return Response(body: 'END An error occurred. Please try again.');
  }
}
