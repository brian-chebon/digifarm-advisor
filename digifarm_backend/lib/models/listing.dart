class Listing {
  final String? id;
  final String userId;
  final String category;
  final String cropType;
  final double qty;
  final double price;
  final String unit;
  final String? photoUrl;
  final String status;
  final DateTime? createdAt;

  const Listing({
    this.id,
    required this.userId,
    required this.category,
    required this.cropType,
    required this.qty,
    required this.price,
    this.unit = 'kg',
    this.photoUrl,
    this.status = 'active',
    this.createdAt,
  });

  factory Listing.fromJson(Map<String, dynamic> json) {
    return Listing(
      id: json['id'] as String?,
      userId: json['user_id'] as String,
      category: json['category'] as String,
      cropType: json['crop_type'] as String,
      qty: (json['qty'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String? ?? 'kg',
      photoUrl: json['photo_url'] as String?,
      status: json['status'] as String? ?? 'active',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'category': category,
      'crop_type': cropType,
      'qty': qty,
      'price': price,
      'unit': unit,
      'photo_url': photoUrl,
      'status': status,
    };
  }
}
