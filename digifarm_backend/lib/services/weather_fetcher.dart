import 'package:dio/dio.dart';

import '../config/env.dart';
import '../config/supabase_admin.dart';

/// Fetches weather data from OpenWeather and stores in Supabase.
/// Intended to run as a periodic cron job.
class WeatherFetcher {
  final Dio _dio = Dio();

  static const List<String> _counties = [
    'Nakuru',
    'Kiambu',
    'Uasin Gishu',
    'Kakamega',
    'Kisumu',
    'Nyeri',
    'Meru',
    'Machakos',
    'Kericho',
    'Nyandarua',
  ];

  /// Fetch and store weather for all tracked counties
  Future<void> fetchAndStoreWeather() async {
    for (final county in _counties) {
      try {
        final response = await _dio.get(
          'https://api.openweathermap.org/data/2.5/weather',
          queryParameters: {
            'q': '$county,KE',
            'appid': Env.openWeatherApiKey,
            'units': 'metric',
          },
        );

        final data = response.data;
        await SupabaseAdmin.client.from('weather_data').insert({
          'county': county,
          'temp_c': data['main']['temp'],
          'condition': data['weather'][0]['description'],
          'forecast_json': data,
          'recorded_at': DateTime.now().toIso8601String(),
        });
      } catch (e) {
        // Log error but continue with other counties
        print('Failed to fetch weather for $county: $e');
      }
    }
  }
}
