import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFF0B0D0C);
  static const card = Color(0xFF151816);
  static const card2 = Color(0xFF1C201E);
  static const green = Color(0xFF8BE04A);
  static const text = Color(0xFFF2F4F3);
  static const muted = Color(0xFF8A918D);
  static const protein = Color(0xFFFF6B6B);
  static const carbs = Color(0xFFFFB84D);
  static const fat = Color(0xFF4DA3FF);
  static const blue = Color(0xFF3FA9F5);
}

ThemeData buildTheme() {
  return ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.green,
      surface: AppColors.card,
    ),
    useMaterial3: true,
    fontFamily: 'Roboto',
    textTheme: const TextTheme(
      bodyMedium: TextStyle(color: AppColors.text),
    ),
  );
}

BoxDecoration cardDeco([Color? c]) => BoxDecoration(
      color: c ?? AppColors.card,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFF232826)),
    );
