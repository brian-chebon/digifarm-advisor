class PriceFeed {
  final String? id;
  final String cropType;
  final double price;
  final String source;
  final String county;
  final DateTime recordedAt;

  const PriceFeed({
    this.id,
    required this.cropType,
    required this.price,
    required this.source,
    required this.county,
    required this.recordedAt,
  });

  factory PriceFeed.fromJson(Map<String, dynamic> json) {
    return PriceFeed(
      id: json['id'] as String?,
      cropType: json['crop_type'] as String,
      price: (json['price'] as num).toDouble(),
      source: json['source'] as String? ?? '',
      county: json['county'] as String? ?? '',
      recordedAt: DateTime.parse(json['recorded_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'crop_type': cropType,
      'price': price,
      'source': source,
      'county': county,
      'recorded_at': recordedAt.toIso8601String(),
    };
  }
}
