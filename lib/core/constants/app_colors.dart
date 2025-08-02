// File: lib/core/constants/app_colors.dart
import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF0A192F); // Dark Blue
  static const Color secondary = Color(0xFF112240); // Slightly lighter Dark Blue
  static const Color accent = Color(0xFF64FFDA); // Bright Teal/Cyan

  // Text Colors
  static const Color text = Color(0xFFE6F1FF); // Lightest Blue for general text
  static const Color lightText = Color(0xFF8892B0); // Medium Blue for secondary text
  static const Color border = Color(0xFF1E2A47); // Darker border for elements

  // Account Type Colors
  static const Color admin = Color(0xFFF44336); // Red
  static const Color editor = Color(0xFF9C27B0); // Purple
  static const Color owner = Color(0xFF3F51B5); // Indigo (New, if applicable)
  static const Color broker = Color(0xFF009688); // Teal (New, if applicable)
  static const Color client = Color(0xFF607D8B); // Blue Grey

  // Social Media / Share Colors - ADDED
  static const Color whatsapp = Color(0xFF25D366); // WhatsApp Green
  static const Color facebook = Color(0xFF1877F2); // Facebook Blue
  static const Color twitter = Color(0xFF1DA1F2); // Twitter Blue
  static const Color linkedin = Color(0xFF0A66C2); // LinkedIn Blue
  static const Color copy = Color(0xFF6C757D); // Grey for copy link (or any suitable color)

  // Other UI constants
  static const double radius = 12.0; // Standard border radius
}