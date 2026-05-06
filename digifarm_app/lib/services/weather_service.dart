import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/weather_model.dart';
import '../utils/local_db.dart';

class WeatherService {
  final Dio _dio = Dio();

  /// Fetch weather from OpenWeather API
  Future<WeatherModel> getWeather({required String county}) async {
    final response = await _dio.get(
      'https://api.openweathermap.org/data/2.5/weather',
      queryParameters: {
        'q': '$county,KE',
        'appid': AppConfig.openWeatherApiKey,
        'units': 'metric',
      },
    );

    final data = response.data;
    final weather = WeatherModel(
      id: '',
      county: county,
      tempC: (data['main']['temp'] as num).toDouble(),
      condition: data['weather'][0]['description'] as String,
      forecastJson: data,
      recordedAt: DateTime.now(),
    );

    // Cache weather locally
    await LocalDb.cacheWeather(weather);

    return weather;
  }

  /// Fetch 5-day forecast
  Future<Map<String, dynamic>> getForecast({required String county}) async {
    final response = await _dio.get(
      'https://api.openweathermap.org/data/2.5/forecast',
      queryParameters: {
        'q': '$county,KE',
        'appid': AppConfig.openWeatherApiKey,
        'units': 'metric',
        'cnt': 40,
      },
    );
    return response.data;
  }

  /// Get cached weather from local database
  Future<WeatherModel?> getCachedWeather(String county) async {
    return await LocalDb.getCachedWeather(county);
  }
}
