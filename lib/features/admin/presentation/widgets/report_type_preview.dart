import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

class ReportTypePreview extends StatelessWidget {
  const ReportTypePreview({super.key, required this.name, required this.description});
  final String name;
  final String description;
  @override
  Widget build(BuildContext context) => Card(color: Colors.white, child: Padding(padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('معاينة', style: TextStyle(color: AppColors.text)),
          const SizedBox(height: 8),
          Text(name.isEmpty ? 'اسم المشكلة' : name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppColors.navy)),
          Text(description.isEmpty ? 'سيظهر وصف المشكلة هنا.' : description),
        ])));
}
