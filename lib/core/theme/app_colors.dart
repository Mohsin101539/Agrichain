import 'package:flutter/material.dart';

class AppColors {
  // Primary brand
  static const kGreen = Color(0xFF2D9E5F); // Farmer — emerald
  static const kGreenLight = Color(0xFFE8F8EF);
  
  static const kBlue = Color(0xFF1A6B9A); // Retailer — ocean
  static const kBlueLight = Color(0xFFE6F2FA);
  
  static const kPurple = Color(0xFF7B4FBE); // Exporter — royal
  static const kPurpleLight = Color(0xFFF2ECFC);
  
  static const kRose = Color(0xFFBE4F4F); // Importer — crimson
  static const kRoseLight = Color(0xFFFCECEC);
  
  static const kAmber = Color(0xFFBE894F); // Admin — gold
  static const kAmberLight = Color(0xFFFCF4E8);

  // Neutrals
  static const kBg = Color(0xFFF6F8FA); // App background
  static const kSurface = Color(0xFFFFFFFF);
  static const kBorder = Color(0xFFE2E8F0);
  static const kTextPrimary = Color(0xFF1A202C);
  static const kTextSecondary = Color(0xFF718096);
  static const kTextMuted = Color(0xFFA0AEC0);
  
  // Helpers to get role specific primary & light colors
  static Color getPrimaryForRole(String role) {
    switch (role.toLowerCase()) {
      case 'farmer':
        return kGreen;
      case 'retailer':
        return kBlue;
      case 'exporter':
        return kPurple;
      case 'importer':
        return kRose;
      case 'admin':
        return kAmber;
      default:
        return kGreen;
    }
  }

  static Color getLightForRole(String role) {
    switch (role.toLowerCase()) {
      case 'farmer':
        return kGreenLight;
      case 'retailer':
        return kBlueLight;
      case 'exporter':
        return kPurpleLight;
      case 'importer':
        return kRoseLight;
      case 'admin':
        return kAmberLight;
      default:
        return kGreenLight;
    }
  }
}
