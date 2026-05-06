import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';

import '../../lib/services/sms_service.dart';

final _smsService = SmsService();

/// POST /sms/send_alert — Send SMS alert via Africa's Talking
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final body = jsonDecode(await context.request.body()) as Map<String, dynamic>;
    final phone = body['phone'] as String?;
    final message = body['message'] as String?;

    if (phone == null || message == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing required fields: phone, message'},
      );
    }

    final result = await _smsService.sendSms(to: phone, message: message);
    return Response.json(body: result);
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Failed to send SMS: $e'},
    );
  }
}
