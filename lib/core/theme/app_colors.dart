import 'package:flutter/material.dart';

/// لوحة الألوان التراثية: أخضر مُزابي غامق، رمل، ذهبي، ونص داكن.
class AppColors {
  static const Color teal = Color(0xFF1A535C);
  static const Color tealDark = Color(0xFF123E45);
  static const Color tealSoft = Color(0xFF2C6F79);
  static const Color sand = Color(0xFFF4EFE6);
  static const Color sandDark = Color(0xFFE7DECB);
  static const Color gold = Color(0xFFC8963E);
  static const Color goldSoft = Color(0xFFF0E2C6);
  static const Color slate = Color(0xFF1E293B);
  static const Color muted = Color(0xFF6B7280);
  static const Color white = Colors.white;
  static const Color line = Color(0xFFEDE4D3);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [teal, tealDark],
  );

  static const LinearGradient goldGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [Color(0xFFD9AE63), gold],
  );
}
