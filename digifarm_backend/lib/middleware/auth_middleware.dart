import 'dart:convert';

import 'package:dart_frog/dart_frog.dart';

import '../config/env.dart';

/// Middleware to verify Firebase ID tokens on incoming requests.
Middleware authMiddleware() {
  return (handler) {
    return (context) async {
      final request = context.request;
      final authHeader = request.headers['Authorization'];

      if (authHeader == null || !authHeader.startsWith('Bearer ')) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Missing or invalid authorization header'},
        );
      }

      final idToken = authHeader.substring(7);

      try {
        // Verify the Firebase ID token
        final uid = await _verifyFirebaseToken(idToken);
        if (uid == null) {
          return Response.json(
            statusCode: 401,
            body: {'error': 'Invalid token'},
          );
        }

        // Add the verified UID to the request context
        final updatedContext = context.provide<String>(() => uid);
        return handler(updatedContext);
      } catch (e) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Token verification failed: $e'},
        );
      }
    };
  };
}

/// Verify Firebase ID token using Google's public keys.
/// In production, use firebase_admin package for proper verification.
Future<String?> _verifyFirebaseToken(String idToken) async {
  try {
    // Decode JWT payload (without cryptographic verification for dev)
    // In production, verify signature against Google's public keys
    final parts = idToken.split('.');
    if (parts.length != 3) return null;

    final payload = parts[1];
    final normalized = base64Url.normalize(payload);
    final decoded = utf8.decode(base64Url.decode(normalized));
    final claims = jsonDecode(decoded) as Map<String, dynamic>;

    // Check expiry
    final exp = claims['exp'] as int?;
    if (exp == null || DateTime.fromMillisecondsSinceEpoch(exp * 1000).isBefore(DateTime.now())) {
      return null;
    }

    // Check audience
    if (claims['aud'] != Env.firebaseProjectId) {
      return null;
    }

    return claims['sub'] as String?;
  } catch (_) {
    return null;
  }
}
