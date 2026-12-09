import 'package:flutter/material.dart';

/// Colours inspired by flat, bright cartoon illustrations.
class AppColors {
  static const ink = Color(0xFF2B2D42);
  static const cream = Color(0xFFFFF4E0);
  static const peach = Color(0xFFFFD9B0);
  static const orange = Color(0xFFFF8A3D);
  static const blue = Color(0xFF3B9CFF);
  static const sky = Color(0xFF9BDBFF);
  static const green = Color(0xFF3CCB6B);
  static const yellow = Color(0xFFFFD23F);
  static const pink = Color(0xFFFF6FA8);
  static const purple = Color(0xFF7C5CFF);
  static const red = Color(0xFFFF5A5F);
  static const white = Colors.white;
}

class AppText {
  static TextStyle _base(double size, double weight, Color color) => TextStyle(
        fontFamily: 'Fredoka',
        fontSize: size,
        color: color,
        fontWeight: FontWeight.values[((weight / 100).round() - 1).clamp(0, 8)],
        fontVariations: [FontVariation('wght', weight)],
        height: 1.2,
      );

  static TextStyle title([Color color = AppColors.ink]) => _base(34, 700, color);
  static TextStyle heading([Color color = AppColors.ink]) => _base(24, 650, color);
  static TextStyle question([Color color = AppColors.ink]) => _base(21, 550, color);
  static TextStyle body([Color color = AppColors.ink]) => _base(17, 450, color);
  static TextStyle button([Color color = AppColors.white]) => _base(22, 650, color);
  static TextStyle small([Color color = AppColors.ink]) => _base(14, 500, color);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'Fredoka',
        scaffoldBackgroundColor: AppColors.cream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.orange,
          primary: AppColors.orange,
          surface: AppColors.cream,
        ),
        textTheme: ThemeData.light().textTheme.apply(
              fontFamily: 'Fredoka',
              bodyColor: AppColors.ink,
              displayColor: AppColors.ink,
            ),
      );
}
