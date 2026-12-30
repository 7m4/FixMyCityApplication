// عنصر عرض قابل لإعادة الاستخدام ضمن بلاغات المواطن؛ يستقبل مدخلاته عبر Constructor.
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';

class ReportDetailsMap extends StatelessWidget {
  const ReportDetailsMap({super.key, required this.report});
  final Map<String, dynamic> report;
  @override
  Widget build(BuildContext context) {
    final lat = double.tryParse(report['latitude']?.toString() ?? '');
    final lng = double.tryParse(report['longitude']?.toString() ?? '');
    if (lat == null || lng == null || !lat.isFinite || !lng.isFinite ||
        lat.abs() > 90 || lng.abs() > 180) {
      return const Text('لا توجد إحداثيات متاحة لهذا البلاغ');
    }
    final point = LatLng(lat, lng);
    return Column(children: [
      SizedBox(
      height: AppSizes.size220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: 17,
            interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
            onTap: (_, _) => _openNavigation(context, point),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.fix_my_city_application',
            ),
            MarkerLayer(markers: [
              Marker(point: point, width: AppSizes.size48, height: AppSizes.size48,
                alignment: Alignment.topCenter,
                child: const Icon(Icons.location_on, color: AppColors.red, size: AppSizes.size44)),
            ]),
            const SimpleAttributionWidget(source: Text('OpenStreetMap contributors')),
          ],
        ),
      ),
    ),
    TextButton.icon(
      onPressed: () => _openNavigation(context, point),
      icon: const Icon(Icons.directions),
      label: const Text('الاتجاهات إلى موقع البلاغ'),
    ),
    ]);
  }

  Future<void> _openNavigation(BuildContext context, LatLng point) async {
    final uri = Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': '${point.latitude},${point.longitude}',
      'travelmode': 'driving',
      'dir_action': 'navigate',
    });
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } catch (_) {
      // Show a message if no external handler is available.
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر فتح تطبيق الخرائط')),
    );
  }

}
