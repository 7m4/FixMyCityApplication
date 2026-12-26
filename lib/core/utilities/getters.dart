import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:flutter/widgets.dart';

/// Converts backend values into presentation values. Keep API status values numeric.
class Getters {
  Getters._();

  static (Color, Color) getChipColorByStatusId(int status) => switch (status) {
    0 => (AppColors.warning, AppColors.warningLight),
    1 || 3 => (AppColors.primary, AppColors.primaryLight),
    4 => (AppColors.success, AppColors.successLight),
    5 => (AppColors.error, AppColors.errorLight),
    _ => (AppColors.white, AppColors.hint),
  };

  static (Color, Color) reportStatusColors(dynamic status) =>
      getChipColorByStatusId(reportStatusId(status) ?? -1);

  /// Converts numeric backend enum values or known labels into Arabic UI text.
  static String reportStatusLabel(dynamic status) {
    final value = status?.toString().trim().toLowerCase() ?? '';
    return switch (value) {
      '0' || 'underreview' || 'قيد المراجعة' || 'بانتظار الموافقة' => 'قيد المراجعة',
      '1' || 'new' || 'جديد' => 'جديد',
      '3' || 'inprogress' || 'قيد التنفيذ' || 'قيد العمل' => 'قيد التنفيذ',
      '4' || 'resolved' || 'تم الحل' => 'تم الحل',
      '5' || 'rejected' || 'مرفوض' => 'مرفوض',
      '' => 'غير معروف',
      _ => status.toString(),
    };
  }

  /// Converts backend enum values or UI labels into the numeric enum value.
  static int? reportStatusId(dynamic status) {
    final value = status?.toString().trim().toLowerCase() ?? '';
    return switch (value) {
      '0' || 'underreview' || 'قيد المراجعة' || 'بانتظار الموافقة' => 0,
      '1' || 'new' || 'جديد' => 1,
      '3' || 'inprogress' || 'قيد التنفيذ' || 'قيد العمل' => 3,
      '4' || 'resolved' || 'تم الحل' => 4,
      '5' || 'rejected' || 'مرفوض' => 5,
      _ => null,
    };
  }
}
