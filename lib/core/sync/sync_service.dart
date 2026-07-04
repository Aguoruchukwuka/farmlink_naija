// core/sync/sync_service.dart

import 'dart:async'; // Required for StreamController
import 'dart:convert';
import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../network/api_client.dart';

class SyncService {
  static final SyncService instance = SyncService._init();

  final DatabaseHelper _db = DatabaseHelper.instance;
  final ApiClient _api = ApiClient.instance;

  bool _isProcessing = false;

  // 1. Centralized stream controller to broadcast status events safely to providers
  final StreamController<String> _statusController = StreamController<String>.broadcast();

  // 2. The missing getter required by your application provider
  Stream<String> get syncStatusStream => _statusController.stream;

  SyncService._init();

  factory SyncService() => instance;

  Future<void> queueOperation(String operation, Map<String, dynamic> data) async {
    try {
      await _db.addToSyncQueue(operation, data);
      debugPrint("Operation '$operation' staged.");
      processQueue();
    } catch (e) {
      debugPrint("Sync Error: $e");
    }
  }

  Future<void> processQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;

    // Broadcast that the sync engine has started working
    _statusController.add('syncing');

    try {
      List<Map<String, dynamic>> queue = await _db.getSyncQueue();

      while (queue.isNotEmpty) {
        for (var item in queue) {
          final String id = item['id'] as String;
          final String operation = item['operation'] as String;
          final int retryCount = (item['retry_count'] as num?)?.toInt() ?? 0;
          final Map<String, dynamic> payload =
              jsonDecode(item['data'] as String) as Map<String, dynamic>;

          if (retryCount >= 5) {
            await _db.removeFromSyncQueue(id);
            continue;
          }

          bool success = await _dispatchToNetwork(operation, payload);

          if (success) {
            await _db.removeFromSyncQueue(id);
          } else {
            await _db.incrementRetryCount(id, retryCount);
            _statusController.add('failed'); // Broadcast failure state
            // Stop processing this round; we'll retry on next queue trigger.
            _isProcessing = false;
            return;
          }
        }
        queue = await _db.getSyncQueue();
      }

      // Broadcast successful pipeline clearance
      _statusController.add('synced');
    } catch (e) {
      debugPrint("Sync Engine Exception: $e");
      _statusController.add('failed');
    } finally {
      _isProcessing = false;
    }
  }

  Future<bool> _dispatchToNetwork(String operation, Map<String, dynamic> payload) async {
    try {
      switch (operation) {
        case 'create_listing':
          final response = await _api.post('/listings', payload);
          return response.statusCode == 201 || response.statusCode == 200;
        case 'update_listing':
          final String? listingId = payload['id']?.toString();
          if (listingId == null) return false;
          final response = await _api.put('/listings/$listingId', payload);
          return response.statusCode == 200;
        default:
          return false;
      }
    } catch (e) {
      return false;
    }
  }
}
