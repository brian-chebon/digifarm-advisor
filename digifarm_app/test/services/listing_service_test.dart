import 'package:flutter_test/flutter_test.dart';

import 'package:digifarm_app/models/listing_model.dart';

void main() {
  group('ListingModel', () {
    test('should parse from JSON correctly', () {
      final json = {
        'id': 'test-123',
        'user_id': 'user-456',
        'category': 'produce',
        'crop_type': 'Maize',
        'qty': 100,
        'price': 5000,
        'unit': 'kg',
        'status': 'active',
        'created_at': '2026-04-01T10:00:00Z',
      };

      final listing = ListingModel.fromJson(json);

      expect(listing.id, 'test-123');
      expect(listing.category, 'produce');
      expect(listing.cropType, 'Maize');
      expect(listing.quantity, 100.0);
      expect(listing.price, 5000.0);
      expect(listing.unit, 'kg');
    });

    test('should convert to JSON correctly', () {
      final listing = ListingModel(
        id: 'test-123',
        userId: 'user-456',
        category: 'produce',
        cropType: 'Beans',
        quantity: 50,
        price: 8000,
        unit: 'bags (90kg)',
        status: 'active',
        createdAt: DateTime(2026, 4, 1),
      );

      final json = listing.toJson();

      expect(json['category'], 'produce');
      expect(json['crop_type'], 'Beans');
      expect(json['qty'], 50);
      expect(json['price'], 8000);
    });
  });
}
