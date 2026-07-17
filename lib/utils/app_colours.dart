// utils/app_colors.dart — App wide color palette
import 'package:flutter/material.dart';

class AppColors {
  static const Color purple500 = Color(0xFF8B3FD9);
  static const Color purple600 = Color(0xFF7520ED);
  static const Color purple700 = Color(0xFF6B21A8);
  static const Color purple800 = Color(0xFF5B1F8A);
  static const Color purple50  = Color(0xFFF5F0FF);
  static const Color purple100 = Color(0xFFEDE9FE);
  static const Color pink400   = Color(0xFFF472B6);
  static const Color pink500   = Color(0xFFEC4899);
  static const Color pink600   = Color(0xFFDB2777);
  static const Color white     = Colors.white;
  static const Color background = Color(0xFFA467DC);

  static LinearGradient get cardGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF752FED), Color(0xFF9125BF)],
  );

  static LinearGradient get headerGradient => const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xCC8B3FD9), Color(0x997520ED), Colors.transparent],
  );

  static LinearGradient get avatarGradient => const LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [pink400, pink500, purple500],
  );
}