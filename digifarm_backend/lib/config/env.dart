import 'package:dotenv/dotenv.dart';

final _env = DotEnv(includePlatformEnvironment: true)..load();

class Env {
  static String get supabaseUrl => _env['SUPABASE_URL']!;
  static String get supabaseServiceKey => _env['SUPABASE_SERVICE_KEY']!;
  static String get firebaseProjectId => _env['FIREBASE_PROJECT_ID']!;

  // M-PESA Daraja
  static String get darajaConsumerKey => _env['DARAJA_CONSUMER_KEY']!;
  static String get darajaConsumerSecret => _env['DARAJA_CONSUMER_SECRET']!;
  static String get darajaPasskey => _env['DARAJA_PASSKEY']!;
  static String get darajaShortcode => _env['DARAJA_SHORTCODE']!;
  static String get darajaCallbackUrl => _env['DARAJA_CALLBACK_URL']!;

  // Africa's Talking
  static String get atApiKey => _env['AT_API_KEY']!;
  static String get atUsername => _env['AT_USERNAME']!;
  static String get atShortcode => _env['AT_SHORTCODE']!;

  // OpenWeather
  static String get openWeatherApiKey => _env['OPENWEATHER_API_KEY']!;
}
