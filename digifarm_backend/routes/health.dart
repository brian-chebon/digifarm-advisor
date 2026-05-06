import 'package:dart_frog/dart_frog.dart';

/// GET /health — simple health check endpoint
Response onRequest(RequestContext context) {
  return Response.json(
    body: {
      'status': 'ok',
      'service': 'DigiFarm Advisor API',
      'timestamp': DateTime.now().toIso8601String(),
    },
  );
}
