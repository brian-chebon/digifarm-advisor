class Order {
  final String? id;
  final String listingId;
  final String buyerId;
  final double amount;
  final String status;
  final String? mpesaReceipt;
  final DateTime? createdAt;

  const Order({
    this.id,
    required this.listingId,
    required this.buyerId,
    required this.amount,
    this.status = 'pending',
    this.mpesaReceipt,
    this.createdAt,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] as String?,
      listingId: json['listing_id'] as String,
      buyerId: json['buyer_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      status: json['status'] as String? ?? 'pending',
      mpesaReceipt: json['mpesa_receipt'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'listing_id': listingId,
      'buyer_id': buyerId,
      'amount': amount,
      'status': status,
      'mpesa_receipt': mpesaReceipt,
    };
  }
}
