import 'package:flutter/foundation.dart';

import '../models/price_feed_model.dart';
import '../services/price_service.dart';
import '../utils/connectivity.dart';

class PricesProvider extends ChangeNotifier {
  final PriceService _priceService = PriceService();

  List<PriceFeedModel> _prices = [];
  bool _isLoading = false;
  DateTime? _lastUpdated;

  List<PriceFeedModel> get prices => _prices;
  bool get isLoading => _isLoading;
  DateTime? get lastUpdated => _lastUpdated;

  /// Fetch latest prices (from network or cache)
  Future<void> fetchPrices({String? county}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final isOnline = await ConnectivityUtil.isOnline();

      if (isOnline) {
        _prices = await _priceService.getLatestPrices(county: county);
        _lastUpdated = DateTime.now();
      } else {
        _prices = await _priceService.getCachedPrices();
      }
    } catch (e) {
      // Fallback to cache
      _prices = await _priceService.getCachedPrices();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Get price for a specific crop
  PriceFeedModel? getPriceForCrop(String cropType) {
    try {
      return _prices.firstWhere(
        (p) => p.cropType.toLowerCase() == cropType.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }
}
