// خريطة فعلية لبلاغات المؤسسة باستخدام إحداثيات الخادم.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/features/employee/data/sample_report.dart';

class DepartmentMapCanvas extends StatelessWidget {
  const DepartmentMapCanvas({
    super.key,
    required this.visible,
    required this.selectedReportId,
    required this.onSelect,
  });

  final List<SampleReport> visible;
  final String? selectedReportId;
  final ValueChanged<String> onSelect;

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
    final located = visible
        .where((report) => report.latitude != null && report.longitude != null)
        .toList();
    if (located.isEmpty) {
      return Container(
        height: AppSizes.size310,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.radius18),
          border: Border.all(color: AppColors.border),
        ),
        child: const Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'لا توجد إحداثيات فعلية للبلاغات المعروضة.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.text),
          ),
        ),
      );
    }

    final first = located.first;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radius18),
      child: SizedBox(
        height: AppSizes.size310,
        child: FlutterMap(
          key: ValueKey(first.id),
          options: MapOptions(
            initialCenter: LatLng(first.latitude!, first.longitude!),
            initialZoom: 13,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.fix_my_city_application',
            ),
            MarkerLayer(
              markers: located.map((report) {
                final selected = selectedReportId == report.id;
                return Marker(
                  point: LatLng(report.latitude!, report.longitude!),
                  width: selected ? 38 : 30,
                  height: selected ? 38 : 30,
                  child: GestureDetector(
                    onTap: () => onSelect(report.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: _statusColor(report.status),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.white,
                          width: selected ? 4 : 3,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.black.withValues(alpha: .2),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.location_on,
                        color: AppColors.white,
                        size: selected ? 21 : 17,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            RichAttributionWidget(
              attributions: [
                TextSourceAttribution('© OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
