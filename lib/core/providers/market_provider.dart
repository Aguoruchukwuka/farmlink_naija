// core/providers/market_provider.dart

import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../network/api_client.dart';
import '../constant/app_constant.dart';

class MarketProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  final ApiClient _api = ApiClient.instance;

  Map<String, double> _marketPrices = {};
  List<Map<String, dynamic>> _priceTrends = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  Map<String, double> get marketPrices => _marketPrices;
  List<Map<String, dynamic>> get priceTrends => _priceTrends;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadMarketPrices() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Recover cached records from SQLite storage first
      for (String cropCode in AppConstants.supportedCrops) {
        final normalizedCode = cropCode.toLowerCase();
        final cachedPrice = await _db.getCachedPrice(normalizedCode);
        if (cachedPrice != null) {
          _marketPrices[normalizedCode] = cachedPrice;
        }
      }

      // 2. Fetch fresh real-time marketplace metrics from API endpoints.
      // We try/catch internally so a network failure falls back to cache
      // (or to sensible defaults if cache is empty) instead of throwing.
      try {
        final response = await _api.get('/market/prices');

        if (response.statusCode == 200) {
          final data = response.data as Map<String, dynamic>;

          for (var entry in data.entries) {
            final cropCode = entry.key.toLowerCase();
            // Tolerate either a bare number or a {price: ...} map payload
            double price;
            final v = entry.value;
            if (v is num) {
              price = v.toDouble();
            } else if (v is Map && v['price'] != null) {
              price = (v['price'] as num).toDouble();
            } else {
              continue;
            }
            _marketPrices[cropCode] = price;
            await _db.cacheMarketPrice(cropCode, price);
          }
        }
      } catch (_) {
        // Network unavailable — fall back to cached prices (already loaded).
        // If cache is also empty, seed sensible Nigerian defaults so the UI
        // is never blank.
        if (_marketPrices.isEmpty) {
          _seedDefaults();
        }
      }
    } catch (e) {
      _errorMessage = e.toString();
      debugPrint("Market Data Processing Engine Exception: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _seedDefaults() {
    const defaults = <String, double>{
      'tumatir': 220,
      'albasa':  180,
      'gyada':   650,
      'masara':  190,
      'dawa':    210,
      'wake':    480,
      'barkono': 350,
      'doya':    400,
      'rogo':    150,
    };
    _marketPrices.addAll(defaults);
  }

  // Enforces reliable data extraction regardless of casing mutations ('Maize' vs 'maize')
  double getPriceForCrop(String cropCode) {
    return _marketPrices[cropCode.toLowerCase()] ?? 0.0;
  }

  // ============================================================================
  // ANALYTICS DATA PIPELINE (Mock layout matching fl_chart requirements)
  // ============================================================================
  Future<void> loadPriceTrends() async {
    _isLoading = true;
    notifyListeners();

    try {
      _priceTrends = [
        {"day": "Mon", "tumatir": 210, "masara": 185},
        {"day": "Tue", "tumatir": 225, "masara": 190},
        {"day": "Wed", "tumatir": 198, "masara": 175},
        {"day": "Thu", "tumatir": 240, "masara": 200},
        {"day": "Fri", "tumatir": 235, "masara": 195},
        {"day": "Sat", "tumatir": 220, "masara": 180},
      ];
    } catch (e) {
      _errorMessage = "Failed to load price trends.";
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double getAveragePrice() {
    if (_marketPrices.isEmpty) return 0.0;
    final total = _marketPrices.values.fold(0.0, (sum, price) => sum + price);
    return total / _marketPrices.length;
  }

  String getHighestPriceCrop() {
    if (_marketPrices.isEmpty) return "";
    String highestCrop = _marketPrices.keys.first;
    double highestPrice = _marketPrices.values.first;

    _marketPrices.forEach((crop, price) {
      if (price > highestPrice) {
        highestPrice = price;
        highestCrop = crop;
      }
    });

    return highestCrop;
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Consolidated operational handle
  Future<void> refresh() async {
    await loadMarketPrices();
    await loadPriceTrends();
  }
}
