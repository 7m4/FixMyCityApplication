// عنصر عرض قابل لإعادة الاستخدام ضمن مدير النظام؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class ReportTypePreview extends StatelessWidget {
  const ReportTypePreview({super.key, required this.name, required this.description});
  final String name;
  final String description;
  @override
  Widget build(BuildContext context) => Card(color: AppColors.white, child: Padding(padding: const EdgeInsets.all(AppSpacing.md), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('معاينة', style: TextStyle(color: AppColors.text)),
          const SizedBox(height: AppSpacing.sm),
          Text(name.isEmpty ? 'اسم المشكلة' : name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: AppFontSizes.title, color: AppColors.navy)),
          Text(description.isEmpty ? 'سيظهر وصف المشكلة هنا.' : description),
        ])));
}
