// lib/core/providers/listing_provider.dart

import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/models.dart';
import '../network/api_client.dart';
import '../sync/sync_service.dart';

class ListingProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final ApiClient _api = ApiClient.instance;

  List<ListingModel> _allListings = [];
  List<ListingModel> _userListings = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<ListingModel> get allListings => _allListings;
  List<ListingModel> get userListings => _userListings;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchAllListings() async {
    _isLoading = true;
    notifyListeners();
    try {
      // Try remote first, fall back to local cache
      bool gotRemote = false;
      try {
        final response = await _api.get('/listings');
        if (response.statusCode == 200) {
          final raw = response.data as List<dynamic>;
          final cloud = raw
              .map((e) => ListingModel.fromJson(e as Map<String, dynamic>))
              .toList();
          // Preserve any locally-created-but-unsynced listings
          final localRaw = await _db.getAllListings();
          final localListings = localRaw.map(ListingModel.fromJson).toList();
          final localOnly = localListings.where(
              (l) => !cloud.any((c) => c.id == l.id)).toList();
          final merged = [...localOnly, ...cloud];
          await _db.refreshListingsTable(merged.map((m) => m.toJson()).toList());
          _allListings = merged;
          gotRemote = true;
        }
      } catch (_) {
        // Network unavailable — fall through to local cache
      }

      if (!gotRemote) {
        final rawData = await _db.getAllListings();
        _allListings = rawData.map(ListingModel.fromJson).toList();
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('ListingProvider.fetchAllListings error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchUserListings(String userId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final rawData = await _db.getListingsByUserId(userId);
      _userListings = rawData.map(ListingModel.fromJson).toList();
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('ListingProvider.fetchUserListings error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ListingModel?> fetchListingById(String id) async {
    try {
      final row = await _db.getListingById(id);
      if (row == null) return null;
      return ListingModel.fromJson(row);
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint('ListingProvider.fetchListingById error: $e');
      return null;
    }
  }

  Future<void> incrementView(String listingId) async {
    try {
      await _db.incrementListingView(listingId);
      final idx = _allListings.indexWhere((l) => l.id == listingId);
      if (idx != -1) {
        final cur = _allListings[idx];
        _allListings[idx] = cur.copyWith(views: cur.views + 1);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('ListingProvider.incrementView error: $e');
    }
  }

  Future<bool> addListing(ListingModel listing) async {
    try {
      // Save locally first (offline-first)
      await _db.insertListing(listing.toJson());
      _userListings.insert(0, listing);
      // Avoid duplicate if already present
      if (!_allListings.any((l) => l.id == listing.id)) {
        _allListings.insert(0, listing);
      }
      notifyListeners();

      // Queue for background sync
      await SyncService.instance.queueOperation('create_listing', listing.toJson());
      return true;
    } catch (e) {
      _errorMessage = 'Failed to save listing.';
      debugPrint('ListingProvider.addListing error: $e');
      return false;
    }
  }

  Future<bool> editListing(ListingModel listing) async {
    try {
      await _db.updateListing(listing.id, listing.toJson());
      final idx = _userListings.indexWhere((l) => l.id == listing.id);
      if (idx != -1) _userListings[idx] = listing;
      final allIdx = _allListings.indexWhere((l) => l.id == listing.id);
      if (allIdx != -1) _allListings[allIdx] = listing;
      notifyListeners();
      await SyncService.instance.queueOperation('update_listing', listing.toJson());
      return true;
    } catch (e) {
      _errorMessage = 'Failed to update listing.';
      return false;
    }
  }

  /// Replace local listing cache with cloud data after a full sync
  Future<void> synchronizeCloudData(List<ListingModel> cloudListings) async {
    try {
      await _db.refreshListingsTable(cloudListings.map((m) => m.toJson()).toList());
      _allListings = cloudListings;
      notifyListeners();
    } catch (e) {
      debugPrint('ListingProvider.synchronizeCloudData error: $e');
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
