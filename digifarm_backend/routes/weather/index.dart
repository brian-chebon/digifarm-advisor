import 'package:dart_frog/dart_frog.dart';

import '../../lib/config/supabase_admin.dart';

/// GET /weather?location=nakuru — Fetch weather data
Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final location = context.request.uri.queryParameters['location'];

    if (location == null || location.isEmpty) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Missing required parameter: location'},
      );
    }

    final data = await SupabaseAdmin.client
        .from('weather_data')
        .select()
        .eq('county', location)
        .order('recorded_at', ascending: false)
        .limit(1)
        .maybeSingle();

    if (data == null) {
      return Response.json(
        statusCode: 404,
        body: {'error': 'No weather data for $location'},
      );
    }

    return Response.json(body: {'weather': data});
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Failed to fetch weather: $e'},
    );
  }
}
