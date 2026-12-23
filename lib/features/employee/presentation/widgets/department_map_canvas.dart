// عنصر عرض قابل لإعادة الاستخدام ضمن مسؤول المؤسسة؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/employee/data/employee_reports_data.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';

class DepartmentMapCanvas extends StatelessWidget {
  const DepartmentMapCanvas({super.key, required this.visible, required this.selectedReportId,
    required this.zoom, required this.onSelect, required this.onZoom});
  final List<SampleReport> visible;
  final String? selectedReportId;
  final double zoom;
  final ValueChanged<String> onSelect;
  final ValueChanged<double> onZoom;
  Color _statusColor(String status) {
    switch (status) {
      case 'تم الحل':
        return AppColors.success;
      case 'بانتظار الموافقة':
        return AppColors.warning;
      case 'مرفوض':
        return AppColors.error;
      default:
        return AppColors.primary;
    }
  }


  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radius18),
      child: SizedBox(
        height: AppSizes.size310,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: Transform.scale(
                    scale: zoom,
                    child: const CustomPaint(painter: _IllustratedMapPainter()),
                  ),
                ),
                const Positioned(
                  top: AppSpacing.gap82,
                  left: AppSpacing.none,
                  right: AppSpacing.none,
                  child: Center(
                    child: Text(
                      'شارع الملك عبدالله',
                      style: TextStyle(
                        color: AppColors.text,
                        fontSize: AppFontSizes.micro,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                ...visible.map((report) {
                  final selected = selectedReportId == report.id;
                  return Positioned(
                    left: report.mapX * constraints.maxWidth - (selected ? 14 : 11),
                    top: report.mapY * constraints.maxHeight - (selected ? 14 : 11),
                    child: GestureDetector(
                      onTap: () => onSelect(report.id),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: selected ? 28 : 22,
                        height: selected ? 28 : 22,
                        decoration: BoxDecoration(
                          color: _statusColor(report.status),
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: AppSizes.size3),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.black.withValues(alpha: .16),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                Positioned(
                  left: AppSpacing.between,
                  bottom: AppSpacing.between,
                  child: Material(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Column(
                      children: [
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onZoom((zoom + .15).clamp(1, 1.6).toDouble()),
                          icon: const Icon(Icons.add, color: AppColors.navy),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () => onZoom((zoom - .15).clamp(1, 1.6).toDouble()),
                          icon: const Icon(Icons.remove, color: AppColors.navy),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

}
class _IllustratedMapPainter extends CustomPainter {
  const _IllustratedMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final background = Paint()..color = AppColors.departmentMapBackground;
    canvas.drawRect(Offset.zero & size, background);

    final blocks = Paint()..color = AppColors.departmentMapBlocks;
    final blockRects = [
      Rect.fromLTWH(size.width * .04, size.height * .08, size.width * .20, size.height * .18),
      Rect.fromLTWH(size.width * .42, size.height * .06, size.width * .16, size.height * .18),
      Rect.fromLTWH(size.width * .70, size.height * .06, size.width * .24, size.height * .18),
      Rect.fromLTWH(size.width * .06, size.height * .43, size.width * .20, size.height * .20),
      Rect.fromLTWH(size.width * .69, size.height * .42, size.width * .23, size.height * .20),
      Rect.fromLTWH(size.width * .06, size.height * .76, size.width * .22, size.height * .17),
      Rect.fromLTWH(size.width * .38, size.height * .72, size.width * .20, size.height * .20),
      Rect.fromLTWH(size.width * .73, size.height * .76, size.width * .21, size.height * .17),
    ];
    for (final rect in blockRects) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(AppRadius.radius9)),
        blocks,
      );
    }

    final road = Paint()
      ..color = AppColors.white
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final roads = [
      [Offset(-10, size.height * .33), Offset(size.width * 1.05, size.height * .39)],
      [Offset(-10, size.height * .68), Offset(size.width * 1.05, size.height * .62)],
      [Offset(size.width * .30, -10), Offset(size.width * .54, size.height * 1.05)],
      [Offset(size.width * .67, -10), Offset(size.width * .48, size.height * 1.05)],
    ];
    for (final points in roads) {
      canvas.drawLine(points[0], points[1], road);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
