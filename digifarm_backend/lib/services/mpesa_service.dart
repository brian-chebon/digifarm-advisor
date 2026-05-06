import 'dart:convert';

import 'package:dio/dio.dart';

import '../config/env.dart';

class MpesaService {
  final Dio _dio = Dio();
  String? _accessToken;
  DateTime? _tokenExpiry;

  static const String _authUrl =
      'https://sandbox.safaricom.co.ke/oauth/v1/generate?grant_type=client_credentials';
  static const String _stkPushUrl =
      'https://sandbox.safaricom.co.ke/mpesa/stkpush/v1/processrequest';

  /// Get OAuth access token from Daraja
  Future<String> _getAccessToken() async {
    if (_accessToken != null &&
        _tokenExpiry != null &&
        DateTime.now().isBefore(_tokenExpiry!)) {
      return _accessToken!;
    }

    final credentials = base64Encode(
      utf8.encode('${Env.darajaConsumerKey}:${Env.darajaConsumerSecret}'),
    );

    final response = await _dio.get(
      _authUrl,
      options: Options(
        headers: {'Authorization': 'Basic $credentials'},
      ),
    );

    _accessToken = response.data['access_token'] as String;
    _tokenExpiry = DateTime.now().add(const Duration(minutes: 55));
    return _accessToken!;
  }

  /// Initiate STK Push (Lipa Na M-PESA Online)
  Future<Map<String, dynamic>> initiateSTKPush({
    required String phoneNumber,
    required double amount,
    required String accountReference,
    String transactionDesc = 'DigiFarm Purchase',
  }) async {
    final token = await _getAccessToken();
    final timestamp = _generateTimestamp();
    final password = base64Encode(
      utf8.encode('${Env.darajaShortcode}${Env.darajaPasskey}$timestamp'),
    );

    // Normalize phone number (07... → 2547...)
    final normalizedPhone = _normalizePhone(phoneNumber);

    final response = await _dio.post(
      _stkPushUrl,
      data: {
        'BusinessShortCode': Env.darajaShortcode,
        'Password': password,
        'Timestamp': timestamp,
        'TransactionType': 'CustomerPayBillOnline',
        'Amount': amount.round(),
        'PartyA': normalizedPhone,
        'PartyB': Env.darajaShortcode,
        'PhoneNumber': normalizedPhone,
        'CallBackURL': Env.darajaCallbackUrl,
        'AccountReference': accountReference,
        'TransactionDesc': transactionDesc,
      },
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
    );

    return response.data as Map<String, dynamic>;
  }

  /// Process Daraja callback
  Map<String, dynamic> processCallback(Map<String, dynamic> callbackData) {
    final body = callbackData['Body']?['stkCallback'] as Map<String, dynamic>?;
    if (body == null) {
      return {'success': false, 'error': 'Invalid callback data'};
    }

    final resultCode = body['ResultCode'] as int;
    if (resultCode != 0) {
      return {
        'success': false,
        'error': body['ResultDesc'],
        'resultCode': resultCode,
      };
    }

    // Extract callback metadata
    final items = body['CallbackMetadata']?['Item'] as List?;
    String? mpesaReceipt;
    double? amount;
    String? phone;

    for (final item in items ?? []) {
      final name = item['Name'] as String;
      switch (name) {
        case 'MpesaReceiptNumber':
          mpesaReceipt = item['Value'] as String;
          break;
        case 'Amount':
          amount = (item['Value'] as num).toDouble();
          break;
        case 'PhoneNumber':
          phone = item['Value'].toString();
          break;
      }
    }

    return {
      'success': true,
      'mpesa_receipt': mpesaReceipt,
      'amount': amount,
      'phone': phone,
    };
  }

  String _generateTimestamp() {
    final now = DateTime.now();
    return '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
  }

  String _normalizePhone(String phone) {
    phone = phone.replaceAll(RegExp(r'\s+'), '');
    if (phone.startsWith('+')) phone = phone.substring(1);
    if (phone.startsWith('0')) phone = '254${phone.substring(1)}';
    return phone;
  }
}
