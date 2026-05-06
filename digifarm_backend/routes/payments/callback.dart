import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';

import '../../lib/config/supabase_admin.dart';
import '../../lib/services/mpesa_service.dart';

final _mpesaService = MpesaService();

/// POST /payments/callback — Daraja M-PESA callback webhook
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final body = jsonDecode(await context.request.body()) as Map<String, dynamic>;
    final result = _mpesaService.processCallback(body);

    if (result['success'] == true) {
      // Update order status in database
      final mpesaReceipt = result['mpesa_receipt'] as String?;
      if (mpesaReceipt != null) {
        // Find the pending order and update it
        await SupabaseAdmin.client
            .from('orders')
            .update({
              'status': 'confirmed',
              'mpesa_receipt': mpesaReceipt,
            })
            .eq('status', 'pending')
            .order('created_at', ascending: false)
            .limit(1);
      }
    }

    // Always return 200 to Safaricom
    return Response.json(
      body: {'ResultCode': 0, 'ResultDesc': 'Accepted'},
    );
  } catch (e) {
    return Response.json(
      body: {'ResultCode': 0, 'ResultDesc': 'Accepted'},
    );
  }
}
