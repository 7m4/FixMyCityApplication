// عنصر عرض قابل لإعادة الاستخدام ضمن إنشاء البلاغ؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_spacing.dart';

class ReportSummaryItem extends StatelessWidget {
  const ReportSummaryItem(this.title, this.value, {super.key});
  final String title;
  final String value;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: ListTile(title: Text(title,
      style: Theme.of(context).textTheme.titleMedium), subtitle: Text(value)),
  );
}
