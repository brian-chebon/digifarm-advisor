import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/message_model.dart';

class ChatService {
  final SupabaseClient _supabase = Supabase.instance.client;
  RealtimeChannel? _chatChannel;

  /// Fetch messages for a listing conversation
  Future<List<MessageModel>> getMessages(String listingId) async {
    final data = await _supabase
        .from('messages')
        .select('*, users!inner(name)')
        .eq('listing_id', listingId)
        .order('created_at', ascending: true);

    return data.map<MessageModel>((json) {
      json['sender_name'] = json['users']?['name'];
      return MessageModel.fromJson(json);
    }).toList();
  }

  /// Send a message
  Future<MessageModel> sendMessage({
    required String listingId,
    required String senderId,
    required String body,
  }) async {
    final data = await _supabase.from('messages').insert({
      'listing_id': listingId,
      'sender_id': senderId,
      'body': body,
    }).select().single();

    return MessageModel.fromJson(data);
  }

  /// Subscribe to real-time messages for a listing
  void subscribeToMessages(
    String listingId, {
    required void Function(MessageModel message) onNewMessage,
  }) {
    _chatChannel = _supabase.channel('messages:$listingId');

    _chatChannel!.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'listing_id',
        value: listingId,
      ),
      callback: (payload) {
        onNewMessage(MessageModel.fromJson(payload.newRecord));
      },
    );

    _chatChannel!.subscribe();
  }

  /// Get conversation threads for a user (grouped by listing)
  Future<List<Map<String, dynamic>>> getConversations(String userId) async {
    final data = await _supabase.rpc('get_user_conversations', params: {
      'p_user_id': userId,
    });
    return List<Map<String, dynamic>>.from(data);
  }

  /// Unsubscribe from real-time messages
  void unsubscribe() {
    _chatChannel?.unsubscribe();
    _chatChannel = null;
  }
}
