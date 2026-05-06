import 'package:dart_frog/dart_frog.dart';

import '../../lib/config/supabase_admin.dart';

/// GET /prices?crops=maize,beans&county=nakuru — Fetch crop prices
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final params = context.request.uri.queryParameters;
    final cropsParam = params['crops'];
    final county = params['county'];

    var query = SupabaseAdmin.client
        .from('price_feeds')
        .select();

    if (cropsParam != null) {
      final crops = cropsParam.split(',').map((c) => c.trim()).toList();
      query = query.inFilter('crop_type', crops);
    }
    if (county != null) {
      query = query.eq('county', county);
    }

    final data = await query
        .order('recorded_at', ascending: false)
        .limit(50);
    return Response.json(body: {'prices': data});
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Failed to fetch prices: $e'},
    );
  }
}
