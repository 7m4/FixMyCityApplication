import 'package:material_ui/material_ui.dart';

/// Colors used across the FixMyCity screens.
class AppColors {
  AppColors._();

  static const primary = Color(0xFF075E63);
  static const primaryLight = Color(0xFFE8F2F2);
  static const background = Color(0xFFF3F6F7);
  static const surface = Colors.white;
  static const navy = Color(0xFF13374D);
  static const text = Color(0xFF526773);
  static const hint = Color(0xFF94A3AB);
  static const border = Color(0xFFD9E3E7);
  static const success = Color(0xFF247348);
  static const warning = Color(0xFF926313);
  static const error = Color(0xFFB43F3B);

  // Compatibility names used by the earlier shared form widgets.
  static const textPrimary = navy;
  static const textSecondary = text;
  static const textHint = hint;
  static const textMuted = text;
  static const inactiveStep = border;
}