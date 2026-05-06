class MessageModel {
  final String id;
  final String listingId;
  final String senderId;
  final String body;
  final String? senderName;
  final DateTime createdAt;

  const MessageModel({
    required this.id,
    required this.listingId,
    required this.senderId,
    required this.body,
    this.senderName,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'] as String,
      listingId: json['listing_id'] as String,
      senderId: json['sender_id'] as String,
      body: json['body'] as String,
      senderName: json['sender_name'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'listing_id': listingId,
      'sender_id': senderId,
      'body': body,
    };
  }
}
