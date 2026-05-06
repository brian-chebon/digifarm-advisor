import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/price_feed_model.dart';
import '../utils/local_db.dart';

class PriceService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch latest crop prices from Supabase
  Future<List<PriceFeedModel>> getLatestPrices({String? county}) async {
    var query = _supabase
        .from('price_feeds')
        .select();

    if (county != null) {
      query = query.eq('county', county);
    }

    final data = await query
        .order('recorded_at', ascending: false)
        .limit(50);
    final prices = data
        .map<PriceFeedModel>((json) => PriceFeedModel.fromJson(json))
        .toList();

    // Cache prices locally
    await LocalDb.cachePrices(prices);

    return prices;
  }

  /// Fetch prices for specific crops
  Future<List<PriceFeedModel>> getPricesForCrops(List<String> crops) async {
    final data = await _supabase
        .from('price_feeds')
        .select()
        .inFilter('crop_type', crops)
        .order('recorded_at', ascending: false)
        .limit(crops.length);

    return data
        .map<PriceFeedModel>((json) => PriceFeedModel.fromJson(json))
        .toList();
  }

  /// Get cached prices from local database
  Future<List<PriceFeedModel>> getCachedPrices() async {
    return await LocalDb.getCachedPrices();
  }
}
