import 'package:flutter/foundation.dart';

import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../utils/connectivity.dart';

class WeatherProvider extends ChangeNotifier {
  final WeatherService _weatherService = WeatherService();

  WeatherModel? _weather;
  bool _isLoading = false;
  DateTime? _lastUpdated;

  WeatherModel? get weather => _weather;
  bool get isLoading => _isLoading;
  DateTime? get lastUpdated => _lastUpdated;

  /// Fetch weather for a county
  Future<void> fetchWeather(String county) async {
    _isLoading = true;
    notifyListeners();

    try {
      final isOnline = await ConnectivityUtil.isOnline();

      if (isOnline) {
        _weather = await _weatherService.getWeather(county: county);
        _lastUpdated = DateTime.now();
      } else {
        _weather = await _weatherService.getCachedWeather(county);
      }
    } catch (e) {
      // Fallback to cache
      _weather = await _weatherService.getCachedWeather(county);
    }

    _isLoading = false;
    notifyListeners();
  }
}
