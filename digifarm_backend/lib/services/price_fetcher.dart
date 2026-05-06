import '../config/supabase_admin.dart';

/// Fetches market prices from external sources and stores in Supabase.
/// Intended to run as a periodic cron job.
class PriceFetcher {
  /// Fetch and store latest crop prices
  Future<void> fetchAndStorePrices() async {
    // Sample price data - in production, these would be fetched from
    // external APIs like FAO, county market portals, or partner feeds
    final prices = [
      _priceEntry('Maize', 5200, 'Market Survey', 'Nakuru'),
      _priceEntry('Beans', 9500, 'Market Survey', 'Nakuru'),
      _priceEntry('Potatoes', 3800, 'Market Survey', 'Nakuru'),
      _priceEntry('Wheat', 4600, 'Market Survey', 'Uasin Gishu'),
      _priceEntry('Rice', 11000, 'Market Survey', 'Kisumu'),
      _priceEntry('Tomatoes', 6000, 'Market Survey', 'Kiambu'),
      _priceEntry('Onions', 4500, 'Market Survey', 'Kajiado'),
      _priceEntry('Cabbage', 2500, 'Market Survey', 'Kiambu'),
      _priceEntry('Tea', 35000, 'KTDA', 'Kericho'),
      _priceEntry('Coffee', 48000, 'NCE', 'Nyeri'),
      _priceEntry('Milk', 55, 'KDB', 'Nyandarua'),
    ];

    await SupabaseAdmin.client.from('price_feeds').insert(prices);
  }

  Map<String, dynamic> _priceEntry(
    String cropType,
    double price,
    String source,
    String county,
  ) {
    return {
      'crop_type': cropType,
      'price': price,
      'source': source,
      'county': county,
      'recorded_at': DateTime.now().toIso8601String(),
    };
  }
}
