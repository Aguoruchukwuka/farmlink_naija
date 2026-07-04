/// core/constants/app_colors.dart

import 'package:flutter/material.dart';

class AppColors {
  AppColors._(); // Private constructor to prevent instantiation

  // ====================== PRIMARY COLORS ======================
  static const Color primary = Color(0xFF1B5E20);        // Dark Green - Main brand color
  static const Color primaryLight = Color(0xFF2E7D32);   // Medium Green
  static const Color primaryLighter = Color(0xFF4CAF50);
  static const Color primaryBackground = Color(0xFFE8F5E9);

  // ====================== ACCENT COLORS ======================
  static const Color gold = Color(0xFFFFC107);           // Premium gold
  static const Color goldDark = Color(0xFFFFB300);

  // ====================== STATUS COLORS ======================
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFFFC107);
  static const Color error = Color(0xFFD32F2F);
  static const Color info = Color(0xFF1976D2);

  // ====================== NEUTRAL COLORS ======================
  static const Color black = Color(0xFF1A1A1A);
  static const Color darkGrey = Color(0xFF424242);
  static const Color grey = Color(0xFF757575);
  static const Color lightGrey = Color(0xFFBDBDBD);
  static const Color veryLightGrey = Color(0xFFF5F5F5);
  static const Color white = Colors.white;

  // ====================== SURFACE BACKGROUNDS ======================
  static const Color scaffoldBackground = Color(0xFFF8FAF7);
  static const Color cardBackground = Colors.white;
  static const Color bottomNavBackground = Colors.white; // Fixed: Missing token resolved

  // ====================== TEXT COLORS ======================
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF424242);
  static const Color textHint = Color(0xFF757575);

  // ====================== SYNC STATUS ======================
  static const Color synced = Color(0xFF2E7D32);
  static const Color syncing = Color(0xFFFFC107);
  static const Color failed = Color(0xFFD32F2F);
  static const Color offline = Color(0xFF757575);

  // ====================== GRADIENTS ======================
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryLight],
  );

  static const LinearGradient splashGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF1A3A1A), Color(0xFF4A7C4A)],
  );

  // ====================== CROP BACKGROUND COLORS ======================
  static Color getCropBackground(String cropCode) {
    switch (cropCode.toLowerCase()) {
      case 'tumatir': return const Color(0xFFFFEBEE);
      case 'albasa': return const Color(0xFFFFF8E1);
      case 'gyada': return const Color(0xFFFFFDE7);
      case 'masara': return const Color(0xFFFFF9C4);
      case 'dawa': return const Color(0xFFF9FBE7);
      case 'wake': return const Color(0xFFE8F5E9);
      case 'barkono': return const Color(0xFFFCE4EC);
      case 'doya': return const Color(0xFFF3E5F5);
      case 'rogo': return const Color(0xFFFAFAFA);
      default: return primaryBackground;
    }
  }
}