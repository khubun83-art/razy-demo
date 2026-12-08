import 'package:flutter/material.dart';

/// razybot palette: layered dark surfaces with neon accents.
abstract final class AppColors {
  static const background = Color(0xFF0E0F22);
  static const surface = Color(0xFF191B36);
  static const surfaceHigh = Color(0xFF25284A);
  static const outline = Color(0xFF343860);
  static const muted = Color(0xFF9CA3C7);
  static const purple = Color(0xFF8B5CF6);
  static const purpleDark = Color(0xFF5B34B8);
  static const cyan = Color(0xFF22D3EE);
  static const green = Color(0xFF22C55E);
  static const orange = Color(0xFFFB923C);
  static const pink = Color(0xFFF43F5E);
  static const yellow = Color(0xFFFACC15);

  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF7C3AED), Color(0xFF4F46E5), Color(0xFF0891B2)],
  );

  static Color darken(Color color) => Color.lerp(color, Colors.black, .35)!;
}

BoxDecoration cardDecoration({Color? border}) => BoxDecoration(
  color: AppColors.surface,
  borderRadius: BorderRadius.circular(20),
  border: Border.all(color: border ?? AppColors.outline, width: 1.5),
);
