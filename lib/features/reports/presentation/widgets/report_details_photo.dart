import 'dart:io';
import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_card.dart';

class ReportDetailsPhoto extends StatelessWidget {
  const ReportDetailsPhoto({super.key, required this.report});
  final Map<String, dynamic> report;
  @override
  Widget build(BuildContext context) {
    final path = report['photoPath']?.toString();
    final file = path == null || path.isEmpty ? null : File(path);
    final available = file != null && file.existsSync();
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('صورة المشكلة'),
          const SizedBox(height: 8),
          if (available) ...[
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(file, width: double.infinity, height: 180,
                fit: BoxFit.contain,
                errorBuilder: (_, _, _) => const Text('تعذر تحميل الصورة'),
              ),
            ),
            const Divider(),
            TextButton.icon(
              icon: const Icon(Icons.zoom_in),
              label: const Text('معاينة الصورة'),
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => Scaffold(
                  backgroundColor: Colors.black,
                  appBar: AppBar(title: const Text('معاينة الصورة'),
                    backgroundColor: Colors.black, foregroundColor: Colors.white),
                  body: SafeArea(child: Center(child: InteractiveViewer(
                    minScale: 1, maxScale: 5,
                    child: Image.file(file, fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Text('تعذر تحميل الصورة',
                        style: TextStyle(color: Colors.white))),
                  ))),
                ),
              )),
            ),
          ] else
            const Text('لا توجد صورة متاحة لهذا البلاغ'),
        ],
      ),
    );
  }

}
