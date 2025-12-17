import 'package:flutter/material.dart';

/// App color palette - Modern, sophisticated thrifting aesthetic
/// Inspired by luxury resale and sustainable fashion
abstract class AppColors {
  // Primary - Deep Terracotta
  static const Color primary = Color(0xFFCB6040);
  static const Color primaryLight = Color(0xFFE8846A);
  static const Color primaryDark = Color(0xFFA34830);
  
  // Secondary - Sage Green
  static const Color secondary = Color(0xFF8FA68E);
  static const Color secondaryLight = Color(0xFFB5C9B4);
  static const Color secondaryDark = Color(0xFF6B8369);
  
  // Accent - Warm Gold
  static const Color accent = Color(0xFFD4A574);
  static const Color accentLight = Color(0xFFE8C9A8);
  static const Color accentDark = Color(0xFFB88B5A);
  
  // Neutral - Warm Grays
  static const Color neutral50 = Color(0xFFFAF9F7);
  static const Color neutral100 = Color(0xFFF5F3F0);
  static const Color neutral200 = Color(0xFFE8E4DE);
  static const Color neutral300 = Color(0xFFD4CEC4);
  static const Color neutral400 = Color(0xFFADA69A);
  static const Color neutral500 = Color(0xFF8A8278);
  static const Color neutral600 = Color(0xFF6B6459);
  static const Color neutral700 = Color(0xFF4D473E);
  static const Color neutral800 = Color(0xFF2E2A24);
  static const Color neutral900 = Color(0xFF1A1815);
  
  // Background
  static const Color background = Color(0xFFFCFBF9);
  static const Color backgroundDark = Color(0xFF121110);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF1E1D1B);
  
  // Semantic Colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFF9800);
  static const Color info = Color(0xFF2196F3);
  
  // Discount/Sale
  static const Color discount = Color(0xFFE53935);
  static const Color discountBackground = Color(0xFFFFF0F0);
  
  // Social
  static const Color like = Color(0xFFE91E63);
  static const Color save = Color(0xFFFFB300);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, primaryDark],
  );
  
  static const LinearGradient overlayGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Colors.transparent, Color(0x99000000)],
  );
  
  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x00000000), Color(0xB3000000)],
  );
}

