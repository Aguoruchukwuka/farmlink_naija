// core/providers/app_provider.dart

import 'package:flutter/material.dart';
import '../constant/app_strings.dart';
import '../sync/sync_service.dart';

class AppProvider extends ChangeNotifier {
  String _currentLanguage = AppStrings.english;
  bool _isSyncing = false;
  String _syncStatus = AppStrings.synced;

  // Getters
  String get currentLanguage => _currentLanguage;
  bool get isHausa => _currentLanguage == AppStrings.hausa;
  bool get isSyncing => _isSyncing;
  String get syncStatus => _syncStatus;

  // Language Management
  void toggleLanguage() {
    _currentLanguage = isHausa ? AppStrings.english : AppStrings.hausa;
    notifyListeners();
  }

  void setLanguage(String lang) {
    if (lang == AppStrings.english || lang == AppStrings.hausa) {
      _currentLanguage = lang;
      notifyListeners();
    }
  }

  // Sync Status Management
  void updateSyncStatus(bool syncing, {String? status}) {
    _isSyncing = syncing;
    if (status != null) {
      _syncStatus = status;
    } else if (syncing) {
      _syncStatus = AppStrings.syncing;
    } else {
      _syncStatus = AppStrings.synced;
    }
    notifyListeners();
  }

  // ============================================================================
  // SYNC STREAM LISTENER (FIXED TYPE MISMATCH)
  // ============================================================================
  /// Parses the incoming string event from the background sync service
  /// and updates state parameters cleanly.
  void initializeSyncListener() {
    SyncService.instance.syncStatusStream.listen((String statusEvent) {
      switch (statusEvent) {
        case 'syncing':
          updateSyncStatus(true, status: AppStrings.syncing);
          break;
        case 'synced':
          updateSyncStatus(false, status: AppStrings.synced);
          break;
        case 'failed':
          updateSyncStatus(false, status: AppStrings.statusFailed);
          break;
        default:
          updateSyncStatus(false, status: AppStrings.statusOffline);
      }
    });
  }

  // Helper method to get translated string
  String translate(String key) {
    return AppStrings.get(key, _currentLanguage);
  }

  // Get text direction (Hausa and English use Left-to-Right layout)
  TextDirection get textDirection => TextDirection.ltr;

  // Theme configuration controls
  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }
}