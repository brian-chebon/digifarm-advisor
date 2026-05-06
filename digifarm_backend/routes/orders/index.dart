import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';

import '../../lib/config/supabase_admin.dart';
import '../../lib/services/mpesa_service.dart';

final _mpesaService = MpesaService();

/// POST /orders — Create order and trigger M-PESA STK Push
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final body = jsonDecode(await context.request.body()) as Map<String, dynamic>;

    final listingId = body['listing_id'] as String?;
    final buyerId = body['buyer_id'] as String?;
    final amount = (body['amount'] as num?)?.toDouble();
    final buyerPhone = body['buyer_phone'] as String?;

    if (listingId == null || buyerId == null || amount == null || buyerPhone == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing required fields'},
      );
    }

    // Create order record in database
    final orderData = await SupabaseAdmin.client.from('orders').insert({
      'listing_id': listingId,
      'buyer_id': buyerId,
      'amount': amount,
      'status': 'pending',
    }).select().single();

    // Initiate M-PESA STK Push
    final stkResult = await _mpesaService.initiateSTKPush(
      phoneNumber: buyerPhone,
      amount: amount,
      accountReference: orderData['id'] as String,
    );

    return Response.json(
      body: {
        'order': orderData,
        'mpesa_response': stkResult,
      },
    );
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Failed to create order: $e'},
    );
  }
}
