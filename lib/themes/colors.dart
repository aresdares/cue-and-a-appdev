import 'package:flutter/material.dart';

class ColorPalette {
  final Color main;
  final Color accent;

  const ColorPalette({
    required this.main,
    required this.accent
  });
}

class AppColors {
  static const Color bg = Color(0xFFFAF6F7);
  static const Color tops = Colors.white;
  static const Color borders = Color(0xFFB8B3A8);

  static const Color textMain = Color(0xFF1E242B);
  static const Color hover = Color(0xFFDCEBFF);
  static const Color newFill = Color(0xFFF3F1EC);

  static const Color flashcards = Color(0xFF1E7E5E);
  static const Color fibs = Color(0xFFD99B16);
  static const Color forwardBlue = Color(0xFF2B59FF);
  static const Color backwardRed = Color(0xFFD9534F);
  static const Color wrongRed = Color(0xFFD65A62);
  static const Color wrongRedAccent = Color(0xFF8C363C);
  static const Color correctGreenAccent = Color(0xFF114D39);
  static const Color backwardGrange = Color(0xFF9E988E);
  static const Color addLightBlue = Color(0xFFEEF4FF);
  static const Color borderSkyBlue = Color(0xFF8BAEF8);

  static const Map<String, ColorPalette> nbThemes = {
    'black': ColorPalette(
      main: Color(0xFF2D333B),
      accent: Color(0xFF181C20)
    ),
    'red': ColorPalette(
      main: Color(0xFFD65A62),
      accent: Color(0xFF8C363C)
    ),
    'blue': ColorPalette(
      main: Color(0xFF4361EE),
      accent: Color(0xFF293D9B)
    ),
    'green': ColorPalette(
      main: Color(0xFF1E7E5E),
      accent: Color(0xFF114D39)
    ),
    'yellow': ColorPalette(
      main: Color(0xFFD99B16),
      accent: Color(0xFF94670A)
    )
  };

  static ColorPalette getPalette(String color) {
    return nbThemes[color.toLowerCase()] ?? nbThemes['black']!;
  }
}

