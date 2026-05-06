import 'package:flutter/foundation.dart';

import '../models/message_model.dart';
import '../services/chat_service.dart';

class ChatProvider extends ChangeNotifier {
  final ChatService _chatService = ChatService();

  List<MessageModel> _messages = [];
  List<Map<String, dynamic>> _conversations = [];
  bool _isLoading = false;

  List<MessageModel> get messages => _messages;
  List<Map<String, dynamic>> get conversations => _conversations;
  bool get isLoading => _isLoading;

  /// Fetch conversations for user
  Future<void> fetchConversations(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _conversations = await _chatService.getConversations(userId);
    } catch (e) {
      // Handle error
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Fetch messages for a listing
  Future<void> fetchMessages(String listingId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _messages = await _chatService.getMessages(listingId);
    } catch (e) {
      // Handle error
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Send a message
  Future<void> sendMessage({
    required String listingId,
    required String senderId,
    required String body,
  }) async {
    try {
      final message = await _chatService.sendMessage(
        listingId: listingId,
        senderId: senderId,
        body: body,
      );
      _messages.add(message);
      notifyListeners();
    } catch (e) {
      // Handle error
    }
  }

  /// Start listening for real-time messages
  void subscribeToMessages(String listingId) {
    _chatService.subscribeToMessages(
      listingId,
      onNewMessage: (message) {
        // Avoid duplicates
        if (!_messages.any((m) => m.id == message.id)) {
          _messages.add(message);
          notifyListeners();
        }
      },
    );
  }

  /// Stop listening
  void unsubscribe() {
    _chatService.unsubscribe();
  }
}
