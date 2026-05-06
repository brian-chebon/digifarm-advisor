/// Service for sending push notifications via Firebase Cloud Messaging (FCM).
class NotificationService {
  /// Send a push notification to a specific device
  Future<void> sendToDevice({
    required String fcmToken,
    required String title,
    required String body,
    Map<String, String>? data,
  }) async {
    // Uses Firebase Admin SDK or FCM HTTP v1 API
    // TODO: Implement with firebase_admin package
    // For now, structure the payload
    final payload = {
      'message': {
        'token': fcmToken,
        'notification': {
          'title': title,
          'body': body,
        },
        if (data != null) 'data': data,
      },
    };

    // Would send via: POST https://fcm.googleapis.com/v1/projects/{project_id}/messages:send
    print('FCM payload: $payload');
  }

  /// Send notification to a topic (e.g., all users in a county)
  Future<void> sendToTopic({
    required String topic,
    required String title,
    required String body,
  }) async {
    final payload = {
      'message': {
        'topic': topic,
        'notification': {
          'title': title,
          'body': body,
        },
      },
    };

    print('FCM topic notification: $payload');
  }

  /// Notify seller when order is placed
  Future<void> notifyOrderPlaced({
    required String sellerFcmToken,
    required String cropType,
    required double amount,
  }) async {
    await sendToDevice(
      fcmToken: sellerFcmToken,
      title: 'New Order!',
      body: 'Someone wants to buy your $cropType for KSh ${amount.toStringAsFixed(0)}',
      data: {'type': 'order', 'crop': cropType},
    );
  }

  /// Notify buyer when payment is confirmed
  Future<void> notifyPaymentConfirmed({
    required String buyerFcmToken,
    required String mpesaReceipt,
  }) async {
    await sendToDevice(
      fcmToken: buyerFcmToken,
      title: 'Payment Confirmed',
      body: 'Your M-PESA payment was successful. Receipt: $mpesaReceipt',
      data: {'type': 'payment', 'receipt': mpesaReceipt},
    );
  }
}
