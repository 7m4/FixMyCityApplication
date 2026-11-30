import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/admin_models.dart';

class AdminReportDetailsSheet extends StatelessWidget {
  const AdminReportDetailsSheet({super.key, required this.report});
  final CityReport report;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(22), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(report.title, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: AppColors.navy)),
        const SizedBox(height: 8),
        Text(report.id, style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
        const Divider(height: 24),
        _detailRow('القسم', report.department),
        _detailRow('الموقع', report.location),
        _detailRow('تاريخ البلاغ', report.date),
        _detailRow('الحالة', report.status),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, child: FilledButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق'))),
      ]));

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(children: [
      SizedBox(width: 105, child: Text(label, style: const TextStyle(color: AppColors.text))),
      Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w600))),
    ]),
  );

}
