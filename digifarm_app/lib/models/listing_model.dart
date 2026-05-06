class ListingModel {
  final String id;
  final String userId;
  final String category; // 'produce' or 'input'
  final String cropType;
  final double quantity;
  final double price;
  final String unit;
  final String? photoUrl;
  final String status; // 'active', 'sold', 'expired'
  final double? latitude;
  final double? longitude;
  final String? sellerName;
  final String? sellerPhone;
  final DateTime createdAt;

  const ListingModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.cropType,
    required this.quantity,
    required this.price,
    required this.unit,
    this.photoUrl,
    required this.status,
    this.latitude,
    this.longitude,
    this.sellerName,
    this.sellerPhone,
    required this.createdAt,
  });

  factory ListingModel.fromJson(Map<String, dynamic> json) {
    return ListingModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      category: json['category'] as String,
      cropType: json['crop_type'] as String,
      quantity: (json['qty'] as num).toDouble(),
      price: (json['price'] as num).toDouble(),
      unit: json['unit'] as String? ?? 'kg',
      photoUrl: json['photo_url'] as String?,
      status: json['status'] as String? ?? 'active',
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      sellerName: json['seller_name'] as String?,
      sellerPhone: json['seller_phone'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'category': category,
      'crop_type': cropType,
      'qty': quantity,
      'price': price,
      'unit': unit,
      'photo_url': photoUrl,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}
