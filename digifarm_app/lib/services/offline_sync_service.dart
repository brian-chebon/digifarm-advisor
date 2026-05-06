import 'dart:async';
import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../utils/local_db.dart';

class OfflineSyncService {
  static final OfflineSyncService instance = OfflineSyncService._();
  OfflineSyncService._();

  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _isSyncing = false;

  /// Start listening for connectivity changes
  void startListening() {
    _subscription = Connectivity().onConnectivityChanged.listen((results) {
      final hasConnection = results.any(
        (r) => r != ConnectivityResult.none,
      );
      if (hasConnection) {
        syncPendingActions();
      }
    });
  }

  /// Stop listening
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// Queue an action for later sync
  Future<void> queueAction({
    required String type, // 'create_listing', 'send_message', etc.
    required Map<String, dynamic> data,
  }) async {
    await LocalDb.addToSyncQueue(jsonEncode({
      'type': type,
      'data': data,
      'queued_at': DateTime.now().toIso8601String(),
    }));
  }

  /// Sync all pending actions when online
  Future<void> syncPendingActions() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      final pendingActions = await LocalDb.getSyncQueue();

      for (final actionJson in pendingActions) {
        final action = jsonDecode(actionJson) as Map<String, dynamic>;
        final type = action['type'] as String;
        final data = action['data'] as Map<String, dynamic>;

        try {
          await _executeAction(type, data);
          await LocalDb.removeFromSyncQueue(actionJson);
        } catch (_) {
          // Leave failed actions in queue for retry
          break;
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _executeAction(String type, Map<String, dynamic> data) async {
    switch (type) {
      case 'create_listing':
        // TODO: Call ListingService.createListing
        break;
      case 'send_message':
        // TODO: Call ChatService.sendMessage
        break;
      default:
        break;
    }
  }
}
