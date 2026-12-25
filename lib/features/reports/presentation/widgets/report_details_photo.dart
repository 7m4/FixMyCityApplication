// عرض صور البلاغات من مسارات الملفات المحلية في نسخة العرض.
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';

class ReportDetailsPhoto extends StatelessWidget {
  const ReportDetailsPhoto({super.key, required this.report});

  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    final raw = report['attachments'];
    final paths = raw is List
        ? raw
            .whereType<Map>()
            .map((item) => item['path']?.toString() ?? '')
            .where((path) => path.isNotEmpty)
            .toList()
        : <String>[];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('صور البلاغ'),
          const SizedBox(height: AppSpacing.sm),
          if (paths.isEmpty)
            const Text('لا توجد صورة متاحة لهذا البلاغ')
          else
            for (final path in paths)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.gap10),
                child: _LocalPhoto(path: path),
              ),
        ],
      ),
    );
  }
}

class _LocalPhoto extends StatelessWidget {
  const _LocalPhoto({required this.path});

  final String path;

  @override
  Widget build(BuildContext context) {
    final image = Image.file(
      File(path),
      width: double.infinity,
      height: AppSizes.size180,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const SizedBox(
        height: AppSizes.size120,
        child: Center(child: Text('تعذر عرض الصورة المحلية')),
      ),
    );

    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.md),
          child: image,
        ),
        TextButton.icon(
          icon: const Icon(Icons.zoom_in),
          label: const Text('معاينة الصورة'),
          onPressed: () => Navigator.push<void>(
            context,
            MaterialPageRoute(
              builder: (_) => Scaffold(
                backgroundColor: AppColors.black,
                appBar: AppBar(
                  title: const Text('معاينة الصورة'),
                  backgroundColor: AppColors.black,
                  foregroundColor: AppColors.white,
                ),
                body: SafeArea(
                  child: Center(
                    child: InteractiveViewer(
                      minScale: 1,
                      maxScale: 5,
                      child: Image.file(
                        File(path),
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Text(
                          'تعذر عرض الصورة المحلية',
                          style: TextStyle(color: AppColors.white),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
