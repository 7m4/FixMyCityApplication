import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:fix_my_city_application/core/widgets/status_box.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_card.dart';
import 'report_history_screen.dart';

class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({required this.report, super.key});
  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'FixMyCity',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily:
                  'Cairo', // Make sure Cairo is registered in pubspec.yaml
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 22,
            ),
          ),
          backgroundColor: AppColors.primary,
        ),

        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: const Text(
                'تفاصيل البلاغ',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 5),
            AppCard(
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('رقم البلاغ:'),
                      SizedBox(height: 10),
                      Text(
                        report['id']?.toString() ?? '-',
                        style: const TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w600,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(width: 25),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('حالة البلاغ:'),
                      SizedBox(height: 10),

                      //StatusBox(Status.solved), // Replace with the actual status from the report
                      StatusBox(textStatus: report['status']),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _detail(
              'ملاحظات الجهة',
              report['description']?.toString() ?? 'لا توجد ملاحظات',
            ),

            _photoCard(context),
            const SizedBox(height: 14),
            // here the image of problem will be added
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "وصف البلاغ",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      report['description']?.toString() ?? 'لا يوجد وصف',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                    // const SizedBox(height: 7,),
                    Divider(color: Color(0xFFD9E3E7)),
                    Text(
                      "فئة البلاغ",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      report['category']?.toString() ?? 'لم يتم التحديد',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "العنوان",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      report['location']?.toString() ?? '-',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _locationMap(context),
                    Divider(color: Color(0xFFD9E3E7)),
                    Text(
                      "معلم قريب",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      report['landmark']?.toString() ?? '-',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "الجهة المسؤولة عن البلاغ",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      report['department']?.toString() ?? '-',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                    Divider(color: Color(0xFFD9E3E7)),
                    Text(
                      "تاريخ انشاء البلاغ",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      report['date']?.toString() ?? '-',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ReportHistoryScreen(report: report),
                ),
              ),
              icon: const Icon(Icons.timeline),
              label: const Text('عرض سجل حالة البلاغ'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoCard(BuildContext context) {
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
              child: Image.file(file!, width: double.infinity, height: 180,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Text('تعذر تحميل الصورة'),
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
                    child: Image.file(file!, fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Text('تعذر تحميل الصورة',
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

  Widget _locationMap(BuildContext context) {
    final lat = double.tryParse(report['latitude']?.toString() ?? '');
    final lng = double.tryParse(report['longitude']?.toString() ?? '');
    if (lat == null || lng == null || !lat.isFinite || !lng.isFinite ||
        lat.abs() > 90 || lng.abs() > 180) {
      return const Text('لا توجد إحداثيات متاحة لهذا البلاغ');
    }
    final point = LatLng(lat, lng);
    return Column(children: [
      SizedBox(
      height: 220,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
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
              userAgentPackageName: 'com.example.fix_my_city',
            ),
            MarkerLayer(markers: [
              Marker(point: point, width: 48, height: 48,
                alignment: Alignment.topCenter,
                child: const Icon(Icons.location_on, color: Colors.red, size: 44)),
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

  Widget _detail(String title, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(color: AppColors.text, fontSize: 12),
          ),
          const SizedBox(height: 7),
          Text(
            value,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
              height: 1.6,
            ),
          ),
        ],
      ),
    ),
  );
}
