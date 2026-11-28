import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/network/report_repository.dart';
import '../../../core/theme/app_colors.dart';
import 'report_summary_screen.dart';

class ProblemDescriptionScreen extends StatefulWidget {
  final LatLng location;
  final OrganizationOption organization;
  final IssueOption issue;
  final String imagePath;
  const ProblemDescriptionScreen({super.key, required this.location,
    required this.organization, required this.issue, required this.imagePath});
  @override
  State<ProblemDescriptionScreen> createState() => _ProblemDescriptionScreenState();
}

class _ProblemDescriptionScreenState extends State<ProblemDescriptionScreen> {
  final _description = TextEditingController();
  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('وصف المشكلة'),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: Padding(padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('إضافة وصف للمشكلة', style: TextStyle(fontSize: 24,
            fontWeight: FontWeight.bold, color: AppColors.navy)),
          const SizedBox(height: 8),
          const Text('يمكنك إضافة تفاصيل تساعد الجهة المسؤولة على فهم المشكلة.'),
          const SizedBox(height: 8),
          const Text('هذا الحقل اختياري', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 24),
          TextField(controller: _description, maxLines: 6, maxLength: 500,
            decoration: const InputDecoration(hintText: 'صف المشكلة هنا...')),
          const Spacer(),
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(
                builder: (_) => ReportSummaryScreen(location: widget.location,
                  organization: widget.organization, issue: widget.issue,
                  imagePath: widget.imagePath,
                  description: _description.text.trim()))),
              child: const Text('التالي'))),
        ]),
      ),
    ),
  );
}
