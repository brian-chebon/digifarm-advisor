import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';

import '../../lib/services/mpesa_service.dart';

final _mpesaService = MpesaService();

/// POST /payments/stk_push — Initiate M-PESA STK Push payment
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final body = jsonDecode(await context.request.body()) as Map<String, dynamic>;

    final phoneNumber = body['phone_number'] as String?;
    final amount = (body['amount'] as num?)?.toDouble();
    final accountRef = body['account_reference'] as String?;

    if (phoneNumber == null || amount == null || accountRef == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing required fields: phone_number, amount, account_reference'},
      );
    }

    final result = await _mpesaService.initiateSTKPush(
      phoneNumber: phoneNumber,
      amount: amount,
      accountReference: accountRef,
    );

    return Response.json(body: result);
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'STK Push failed: $e'},
    );
  }
}
