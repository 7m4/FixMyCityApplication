// عنصر عرض قابل لإعادة الاستخدام ضمن بلاغات المواطن؛ يستقبل مدخلاته عبر Constructor.
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';

class ReportDetailsPhoto extends StatelessWidget {
  const ReportDetailsPhoto({super.key, required this.report});
  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    final id = report['id']?.toString() ?? '';
    final raw = report['attachments'];
    final paths = raw is List
        ? raw.whereType<Map>().map((item) => item['path']?.toString() ?? '')
            .where((path) => path.isNotEmpty).toList()
        : <String>[];
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('صور البلاغ'),
        const SizedBox(height: AppSpacing.sm),
        if (id.isEmpty || paths.isEmpty)
          const Text('لا توجد صورة متاحة لهذا البلاغ')
        else
          for (final path in paths)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.gap10),
              child: _ProtectedPhoto(key: ValueKey('$id/$path'), reportId: id, path: path),
            ),
      ]),
    );
  }
}

class _ProtectedPhoto extends StatefulWidget {
  const _ProtectedPhoto({super.key, required this.reportId, required this.path});
  final String reportId;
  final String path;
  @override
  State<_ProtectedPhoto> createState() => _ProtectedPhotoState();
}

class _ProtectedPhotoState extends State<_ProtectedPhoto> {
  late Future<Uint8List> _image;
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => _image = const ReportRepository().getAttachment(widget.reportId, widget.path);

  @override
  Widget build(BuildContext context) => FutureBuilder<Uint8List>(
    future: _image,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done) {
        return const SizedBox(height: AppSizes.size120, child: Center(child: CircularProgressIndicator()));
      }
      if (snapshot.hasError || !snapshot.hasData) {
        return Column(children: [
          Text(snapshot.error?.toString() ?? 'تعذر تحميل الصورة'),
          TextButton(onPressed: () => setState(_load), child: const Text('إعادة المحاولة')),
        ]);
      }
      final bytes = snapshot.data!;
      return Column(children: [
        ClipRRect(borderRadius: BorderRadius.circular(AppRadius.md),
          child: Image.memory(bytes, width: double.infinity, height: AppSizes.size180, fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Text('تعذر عرض الصورة'))),
        TextButton.icon(icon: const Icon(Icons.zoom_in), label: const Text('معاينة الصورة'),
          onPressed: () => Navigator.push<void>(context, MaterialPageRoute(
            builder: (_) => Scaffold(
              backgroundColor: AppColors.black,
              appBar: AppBar(title: const Text('معاينة الصورة'), backgroundColor: AppColors.black, foregroundColor: AppColors.white),
              body: SafeArea(child: Center(child: InteractiveViewer(minScale: 1, maxScale: 5,
                child: Image.memory(bytes, fit: BoxFit.contain)))),
            ),
          ))),
      ]);
    },
  );
}
