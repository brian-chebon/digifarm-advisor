import 'package:flutter/foundation.dart';

import '../models/listing_model.dart';
import '../services/listing_service.dart';

class ListingsProvider extends ChangeNotifier {
  final ListingService _listingService = ListingService();

  List<ListingModel> _listings = [];
  List<ListingModel> _myListings = [];
  bool _isLoading = false;
  String? _error;

  List<ListingModel> get listings => _listings;
  List<ListingModel> get myListings => _myListings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Fetch all marketplace listings
  Future<void> fetchListings({String? category, String? cropType}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _listings = await _listingService.getListings(
        category: category,
        cropType: cropType,
      );
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Fetch current user's listings
  Future<void> fetchMyListings(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _myListings = await _listingService.getMyListings(userId);
    } catch (e) {
      _error = e.toString();
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Create a new listing
  Future<ListingModel?> createListing(
    ListingModel listing, {
    Uint8List? photoBytes,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      var created = await _listingService.createListing(listing);

      if (photoBytes != null) {
        final photoUrl = await _listingService.uploadPhoto(
          created.id,
          photoBytes,
        );
        created = await _listingService.updateListing(
          created.id,
          {'photo_url': photoUrl},
        );
      }

      _myListings.insert(0, created);
      _isLoading = false;
      notifyListeners();
      return created;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Delete a listing
  Future<void> deleteListing(String id) async {
    try {
      await _listingService.deleteListing(id);
      _myListings.removeWhere((l) => l.id == id);
      _listings.removeWhere((l) => l.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
