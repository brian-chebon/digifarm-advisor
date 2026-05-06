import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:digifarm_app/models/listing_model.dart';
import 'package:digifarm_app/widgets/listing_tile.dart';

void main() {
  group('ListingTile', () {
    testWidgets('should display crop type and price', (tester) async {
      final listing = ListingModel(
        id: '1',
        userId: 'user-1',
        category: 'produce',
        cropType: 'Maize',
        quantity: 100,
        price: 5000,
        unit: 'kg',
        status: 'active',
        createdAt: DateTime.now(),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListingTile(listing: listing),
          ),
        ),
      );

      expect(find.text('Maize'), findsOneWidget);
      expect(find.text('KSh 5000'), findsOneWidget);
    });
  });
}
