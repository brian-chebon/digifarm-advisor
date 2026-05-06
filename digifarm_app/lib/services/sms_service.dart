import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'auth_service.dart';

class SmsService {
  final Dio _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
  final AuthService _authService = AuthService();

  /// Send an SMS alert via the backend (which uses Africa's Talking)
  Future<bool> sendAlert({
    required String phoneNumber,
    required String message,
  }) async {
    final token = await _authService.getIdToken();

    final response = await _dio.post(
      '/sms/send_alert',
      data: {
        'phone': phoneNumber,
        'message': message,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );

    return response.statusCode == 200;
  }
}
