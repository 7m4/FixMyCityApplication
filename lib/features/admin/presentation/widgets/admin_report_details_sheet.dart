// عنصر عرض قابل لإعادة الاستخدام ضمن مدير النظام؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';

class AdminReportDetailsSheet extends StatelessWidget {
  const AdminReportDetailsSheet({super.key, required this.report});
  final CityReport report;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(AppSpacing.gap22), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(report.title, style: const TextStyle(fontSize: AppFontSizes.title21, fontWeight: FontWeight.bold, color: AppColors.navy)),
        const SizedBox(height: AppSpacing.sm),
        Text(report.id, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        const Divider(height: AppSizes.size24),
        _detailRow('القسم', report.department),
        _detailRow('الموقع', report.location),
        _detailRow('تاريخ البلاغ', report.date),
        _detailRow('الحالة', report.status),
        const SizedBox(height: AppSpacing.gap18),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))),
      ]));

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.gap6),
    child: Row(children: [
      SizedBox(width: AppSizes.size105, child: Text(label, style: const TextStyle(color: AppColors.text))),
      Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
    ]),
  );

}
