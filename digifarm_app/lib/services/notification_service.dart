import 'package:firebase_messaging/firebase_messaging.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._();
  NotificationService._();

  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Future<void> initialize() async {
    // Request permission
    final settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      // Get FCM token for this device
      final token = await _messaging.getToken();
      if (token != null) {
        await _saveTokenToServer(token);
      }

      // Listen for token refresh
      _messaging.onTokenRefresh.listen(_saveTokenToServer);

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Handle background/terminated messages
      FirebaseMessaging.onMessageOpenedApp.listen(_handleMessageOpenedApp);
    }
  }

  Future<void> _saveTokenToServer(String token) async {
    // TODO: Save FCM token to Supabase user record
  }

  void _handleForegroundMessage(RemoteMessage message) {
    // TODO: Show local notification or update UI
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    // TODO: Navigate to relevant screen based on message data
  }

  /// Subscribe to topic-based notifications (e.g., price alerts for a crop)
  Future<void> subscribeToTopic(String topic) async {
    await _messaging.subscribeToTopic(topic);
  }

  /// Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    await _messaging.unsubscribeFromTopic(topic);
  }
}
