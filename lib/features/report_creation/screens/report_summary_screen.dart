import 'package:latlong2/latlong.dart';
import 'submission_success_screen.dart';
import '../../../core/testing/local_report_store.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class ReportSummaryScreen extends StatelessWidget {
  final LatLng location;
  final String selectedDepartment;
  final String selectedIssue;
  final String? imagePath;
  final String description;

  const ReportSummaryScreen({
    super.key,
    required this.location,
    required this.selectedDepartment,
    required this.selectedIssue,
    this.imagePath,
    required this.description,
  });

  void _previewImage(BuildContext context) {
    if (imagePath == null) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('معاينة الصورة')),
      body: Center(child: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        child: Image.file(File(imagePath!), fit: BoxFit.contain),
      )),
    )));
  }

  Widget buildInfoCard(String title, String value) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.navy,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            value,
            style: const TextStyle(fontSize: 16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('مراجعة البلاغ'),
          centerTitle: true,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'مراجعة تفاصيل البلاغ',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'تأكد من صحة المعلومات قبل إرسال البلاغ.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),

              Expanded(
                child: ListView(
                  children: [
                    buildInfoCard(
                      'القسم المسؤول',
                      selectedDepartment,
                    ),
                    buildInfoCard(
                      'نوع المشكلة',
                      selectedIssue,
                    ),
                    buildInfoCard(
                      'الموقع',
                      '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
                    ),
                    buildInfoCard(
                      'وصف المشكلة',
                      description.isEmpty
                          ? 'لم تتم إضافة وصف'
                          : description,
                    ),

                    const SizedBox(height: 12),

                    const Text(
                      'صورة المشكلة',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (imagePath != null)
                      Column(children: [
                        InkWell(
                          onTap: () => _previewImage(context),
                          borderRadius: BorderRadius.circular(12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              File(imagePath!),
                              height: 180,
                              width: double.infinity,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => _previewImage(context),
                          icon: const Icon(Icons.zoom_in),
                          label: const Text('معاينة الصورة'),
                        ),
                      ])
                    else
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Text('لم تتم إضافة صورة'),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                 
onPressed: () {
  final now = DateTime.now();
  final reportNumber = 'FMC-${now.year}-${now.millisecondsSinceEpoch}';
  LocalReportStore.add({
    'id': reportNumber,
    'title': selectedIssue,
    'category': selectedIssue,
    'department': selectedDepartment,
    'location': '${location.latitude.toStringAsFixed(6)}, ${location.longitude.toStringAsFixed(6)}',
    'latitude': location.latitude,
    'longitude': location.longitude,
    'date': '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    'status': 'قيد المراجعة',
    'description': description.isEmpty ? 'لم تتم إضافة وصف.' : description,
    'photoPath': imagePath,
  });

  var reachedEntry = false;
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(
      builder: (context) => SubmissionSuccessScreen(
        reportNumber: reportNumber,
      ),
    ),
    (route) {
      if (reachedEntry || route.isFirst) return true;
      if (route.settings.name == '/report-creation') reachedEntry = true;
      return false;
    },
  );
},
// حفظ محلي تجريبي فقط، دون إرسال إلى الخادم.
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('إرسال البلاغ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
//مراجعة البلاغ