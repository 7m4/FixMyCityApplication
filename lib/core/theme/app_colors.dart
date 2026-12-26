// مصدر الألوان: تعديل القيم هنا يغير كل موضع يستخدمها.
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

  // ألوان محايدة وألوان إضافية مأخوذة من الشاشات الحالية.
  static const white = Colors.white;
  static const black = Colors.black;
  static const grey = Colors.grey;
  static const red = Colors.red;
  static const white70 = Colors.white70;
  static const white30 = Colors.white30;
  static const transparent = Colors.transparent;
  // ألوان Figma الخاصة بشاشات إنشاء البلاغ؛ لا تغيّر ألوان بقية التطبيق.
  static const reportInfo = Color(0xFFE9F3F4);
  static const reportCameraBackdrop = Color(0xFFF1F7F8);
  static const reportPhotoSuccess = Color(0xFF2E7A59);
  static const successLight = Color(0xFFEAF3EE);
  static const errorLight = Color(0xFFFCEDEC);
  static const warningLight = Color(0xFFF8F0E2);
  static const legacyHeaderAccent = Color(0xFF087F78);
  static const legacyHeaderText = Color(0xFF5A6B6C);
  static const adminMapBlocks = Color(0xFFC8DED2);
  static const adminMapDetails = Color(0xFFC8D9D2);
  static const progressAccent = Color(0xFFB8E3D2);
  static const departmentMapBackground = Color(0xFFE5F0EC);
  static const departmentMapBlocks = Color(0xFFD2E5DC);

  // ألوان الخريطة وتصنيف البلاغات المستخدمة في تصميم المسؤول العام.
  static const mapRoads = primary;
  static const mapCleaning = Color(0xFF407DA5);
  static const mapLighting = Color(0xFFB18A35);
  static const mapWater = Color(0xFF82649D);
  static const mapDepartmentColors = <Color>[
    mapRoads,
    mapCleaning,
    mapLighting,
    mapWater,
  ];
}
