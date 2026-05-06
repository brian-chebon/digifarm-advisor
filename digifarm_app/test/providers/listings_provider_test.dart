import 'package:flutter_test/flutter_test.dart';

import 'package:digifarm_app/providers/listings_provider.dart';

void main() {
  group('ListingsProvider', () {
    late ListingsProvider provider;

    setUp(() {
      provider = ListingsProvider();
    });

    test('should initialize with empty listings', () {
      expect(provider.listings, isEmpty);
      expect(provider.myListings, isEmpty);
      expect(provider.isLoading, false);
      expect(provider.error, isNull);
    });
  });
}
