import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/models/admin_models.dart';

class AdminMapCanvas extends StatelessWidget {
  const AdminMapCanvas({super.key, required this.filtered, required this.onReportTap});
  final List<CityReport> filtered;
  final ValueChanged<CityReport> onReportTap;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(height: 260, child: CustomPaint(
          painter: _AdminMapPainter(),
          child: Stack(children: [
            const Positioned(top: 14, right: 18, child: Text('الزرقاء', style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.bold, fontSize: 18))),
            ...List.generate(filtered.length, (i) {
              const positions = [Offset(.22, .28), Offset(.72, .25), Offset(.49, .60), Offset(.82, .72), Offset(.24, .76)];
              final p = positions[i % positions.length];
              return Positioned(left: MediaQuery.of(context).size.width * p.dx * .82, top: 260 * p.dy,
                child: GestureDetector(onTap: () => onReportTap(filtered[i]), child: Container(
                  padding: const EdgeInsets.all(7),
                  decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
                  child: const Icon(Icons.location_on, color: Colors.white, size: 18),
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
    final blocks = Paint()..color = const Color(0xFFC8DED2);
    final roads = Paint()..color = Colors.white..strokeWidth = 20..style = PaintingStyle.stroke;
    final details = Paint()..color = const Color(0xFFC8D9D2)..strokeWidth = 2..style = PaintingStyle.stroke;
    for (var i = 0; i < 3; i++) {
      for (var j = 0; j < 2; j++) {
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(12 + i * size.width / 3, 16 + j * size.height / 2.3, size.width / 3 - 25, size.height / 2.6), const Radius.circular(14)), blocks);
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
