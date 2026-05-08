import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF0F5E4B);
  static const Color primarySoft = Color(0xFF1D7A61);
  static const Color accent = Color(0xFFF2A900);
  static const Color background = Color(0xFFF7F6F2);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textStrong = Color(0xFF1E1F1C);
  static const Color textMuted = Color(0xFF6E716B);
  static const Color success = Color(0xFF2F8F4E);
  static const Color error = Color(0xFFB5483C);
  static const Color border = Color(0xFFE3E1DB);
  static const Color shadow = Color(0x14000000);

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xFF0F5E4B), Color(0xFF0B3F33)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

