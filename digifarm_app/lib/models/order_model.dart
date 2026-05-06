class OrderModel {
  final String id;
  final String listingId;
  final String buyerId;
  final double amount;
  final String status; // 'pending', 'confirmed', 'failed'
  final String? mpesaReceipt;
  final String? listingTitle;
  final String? sellerName;
  final DateTime createdAt;

  const OrderModel({
    required this.id,
    required this.listingId,
    required this.buyerId,
    required this.amount,
    required this.status,
    this.mpesaReceipt,
    this.listingTitle,
    this.sellerName,
    required this.createdAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      listingId: json['listing_id'] as String,
      buyerId: json['buyer_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String,
      mpesaReceipt: json['mpesa_receipt'] as String?,
      listingTitle: json['listing_title'] as String?,
      sellerName: json['seller_name'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'listing_id': listingId,
      'buyer_id': buyerId,
      'amount': amount,
      'status': status,
      'mpesa_receipt': mpesaReceipt,
    };
  }
}
