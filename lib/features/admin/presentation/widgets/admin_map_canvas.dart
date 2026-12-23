// عنصر عرض قابل لإعادة الاستخدام ضمن مدير النظام؛ يستقبل مدخلاته عبر Constructor.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/admin/data/models/admin_models.dart';

class AdminMapCanvas extends StatelessWidget {
  const AdminMapCanvas({super.key, required this.filtered, required this.onReportTap});
  final List<CityReport> filtered;
  final ValueChanged<CityReport> onReportTap;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md), child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.radius20),
        child: SizedBox(height: AppSizes.size260, child: CustomPaint(
          painter: _AdminMapPainter(),
          child: Stack(children: [
            const Positioned(top: AppSpacing.gap14, right: AppSpacing.gap18, child: Text('الزرقاء', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold, fontSize: AppFontSizes.subtitle))),
            ...List.generate(filtered.length, (i) {
              const positions = [Offset(.22, .28), Offset(.72, .25), Offset(.49, .60), Offset(.82, .72), Offset(.24, .76)];
              final p = positions[i % positions.length];
              return Positioned(left: MediaQuery.of(context).size.width * p.dx * .82, top: 260 * p.dy,
                child: GestureDetector(onTap: () => onReportTap(filtered[i]), child: Container(
                  padding: const EdgeInsets.all(AppSpacing.gap7),
                  decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, border: Border.all(color: AppColors.white, width: AppSizes.size3)),
                  child: const Icon(Icons.location_on, color: AppColors.white, size: AppSizes.size18),
                )),
              );
            }),
          ]),
        )),
      ));
}
class _AdminMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final blocks = Paint()..color = AppColors.adminMapBlocks;
    final roads = Paint()..color = AppColors.white..strokeWidth = 20..style = PaintingStyle.stroke;
    final details = Paint()..color = AppColors.adminMapDetails..strokeWidth = 2..style = PaintingStyle.stroke;
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 2; j++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(12 + i * size.width / 3, 16 + j * size.height / 2.3, size.width / 3 - 25, size.height / 2.6), const Radius.circular(AppRadius.radius14)), blocks);
      }
    }
    final p1 = Path()..moveTo(0, size.height * .42)..lineTo(size.width, size.height * .48);
    final p2 = Path()..moveTo(size.width * .34, 0)..lineTo(size.width * .44, size.height);
    final p3 = Path()..moveTo(size.width * .72, 0)..lineTo(size.width * .65, size.height);
    canvas.drawPath(p1, roads); canvas.drawPath(p2, roads); canvas.drawPath(p3, roads); canvas.drawPath(p1, details);
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
