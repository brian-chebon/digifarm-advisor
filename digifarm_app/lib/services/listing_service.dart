import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/listing_model.dart';
import 'supabase_service.dart';

class ListingService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Fetch all active listings with optional filters
  Future<List<ListingModel>> getListings({
    String? category,
    String? cropType,
    String? county,
  }) async {
    var query = _supabase
        .from('listings')
        .select('*, users!inner(name, phone)')
        .eq('status', 'active');

    if (category != null) {
      query = query.eq('category', category);
    }
    if (cropType != null) {
      query = query.eq('crop_type', cropType);
    }

    final data = await query.order('created_at', ascending: false);

    return data.map<ListingModel>((json) {
      json['seller_name'] = json['users']?['name'];
      json['seller_phone'] = json['users']?['phone'];
      return ListingModel.fromJson(json);
    }).toList();
  }

  /// Fetch a single listing by ID
  Future<ListingModel?> getListingById(String id) async {
    final data = await _supabase
        .from('listings')
        .select('*, users!inner(name, phone)')
        .eq('id', id)
        .maybeSingle();

    if (data == null) return null;
    data['seller_name'] = data['users']?['name'];
    data['seller_phone'] = data['users']?['phone'];
    return ListingModel.fromJson(data);
  }

  /// Fetch listings for a specific user
  Future<List<ListingModel>> getMyListings(String userId) async {
    final data = await _supabase
        .from('listings')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return data.map<ListingModel>((json) => ListingModel.fromJson(json)).toList();
  }

  /// Create a new listing
  Future<ListingModel> createListing(ListingModel listing) async {
    final data = await _supabase
        .from('listings')
        .insert(listing.toJson())
        .select()
        .single();
    return ListingModel.fromJson(data);
  }

  /// Update a listing
  Future<ListingModel> updateListing(String id, Map<String, dynamic> updates) async {
    final data = await _supabase
        .from('listings')
        .update(updates)
        .eq('id', id)
        .select()
        .single();
    return ListingModel.fromJson(data);
  }

  /// Delete a listing
  Future<void> deleteListing(String id) async {
    await _supabase.from('listings').delete().eq('id', id);
  }

  /// Upload listing photo and return the public URL
  Future<String> uploadPhoto(String listingId, Uint8List photoBytes) async {
    final path = 'listings/$listingId.jpg';
    return await SupabaseService.uploadFile('listing-photos', path, photoBytes);
  }
}
