import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/order_model.dart';
import 'auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderService {
  final SupabaseClient _supabase = Supabase.instance.client;
  final Dio _dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl));
  final AuthService _authService = AuthService();

  /// Create an order and initiate M-PESA STK Push via backend
  Future<OrderModel> createOrder({
    required String listingId,
    required String buyerId,
    required double amount,
    required String buyerPhone,
  }) async {
    final token = await _authService.getIdToken();

    final response = await _dio.post(
      '/orders',
      data: {
        'listing_id': listingId,
        'buyer_id': buyerId,
        'amount': amount,
        'buyer_phone': buyerPhone,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );

    return OrderModel.fromJson(response.data);
  }

  /// Fetch orders for a buyer
  Future<List<OrderModel>> getBuyerOrders(String buyerId) async {
    final data = await _supabase
        .from('orders')
        .select('*, listings!inner(crop_type), users!inner(name)')
        .eq('buyer_id', buyerId)
        .order('created_at', ascending: false);

    return data.map<OrderModel>((json) {
      json['listing_title'] = json['listings']?['crop_type'];
      json['seller_name'] = json['users']?['name'];
      return OrderModel.fromJson(json);
    }).toList();
  }

  /// Fetch orders for a seller's listings
  Future<List<OrderModel>> getSellerOrders(String sellerId) async {
    final data = await _supabase
        .from('orders')
        .select('*, listings!inner(crop_type, user_id)')
        .eq('listings.user_id', sellerId)
        .order('created_at', ascending: false);

    return data.map<OrderModel>((json) {
      json['listing_title'] = json['listings']?['crop_type'];
      return OrderModel.fromJson(json);
    }).toList();
  }
}
