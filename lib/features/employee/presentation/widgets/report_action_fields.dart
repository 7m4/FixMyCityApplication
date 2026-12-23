// عنصر عرض قابل لإعادة الاستخدام ضمن مسؤول المؤسسة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class ReportActionLabel extends StatelessWidget {
  const ReportActionLabel(this.label, {super.key, this.color = AppColors.navy});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(label, textAlign: TextAlign.right,
    style: TextStyle(color: color, fontSize: AppFontSizes.bodySmall, fontWeight: FontWeight.bold));
}

InputDecoration reportActionDecoration({String? hint, bool error = false}) =>
    InputDecoration(hintText: hint, enabledBorder: error ? OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.md),
      borderSide: const BorderSide(color: AppColors.error, width: 1.4),
    ) : null);
