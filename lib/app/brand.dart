import 'package:flutter/material.dart';

/// Tidyhead brand tokens. The identity comes from the app icon: a tangled
/// thread that straightens into a check, on a sky-to-violet gradient.
abstract final class Brand {
  static const Color sky = Color(0xFF2F8CFF);
  static const Color indigo = Color(0xFF4363F5);
  static const Color violet = Color(0xFF5A46F0);
  static const Color ink = Color(0xFF1A1F45);
  static const Color inkSoft = Color(0xFF5B6085);
  static const Color mist = Color(0xFFF3F4FB);
  static const Color line = Color(0xFFE3E6F4);
  static const Color tint = Color(0xFFEEF0FF);
  static const Color mint = Color(0xFF2FBF8A);

  static const String display = 'Gabarito';
  static const String body = 'Inter';

  /// Same direction and colours as the icon background.
  static const LinearGradient gradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [sky, indigo, violet],
  );

  static const List<BoxShadow> softShadow = [
    BoxShadow(color: Color(0x141A1F45), blurRadius: 24, offset: Offset(0, 8)),
  ];
}
