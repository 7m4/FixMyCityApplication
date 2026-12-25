import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:flutter/widgets.dart';

class Getters {
  static (Color, Color) getChipColorByStatusId(int status) {
    var (color, background) = switch (status) {
      0 => (AppColors.warning, AppColors.warningLight),
      1 => (AppColors.primary, AppColors.primaryLight),
      2 => (AppColors.primary, AppColors.primaryLight),
      3 => (AppColors.success, AppColors.successLight),
      4 => (AppColors.error, AppColors.errorLight),
      _ => (AppColors.white, AppColors.hint),
    };
    return (color, background);
  }
}
