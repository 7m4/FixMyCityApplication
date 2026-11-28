import 'dart:io';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/network/report_repository.dart';
import '../../../core/theme/app_colors.dart';
import 'submission_success_screen.dart';

class ReportSummaryScreen extends StatefulWidget {
  final LatLng location;
  final OrganizationOption organization;
  final IssueOption issue;
  final String imagePath;
  final String description;
  const ReportSummaryScreen({super.key, required this.location,
    required this.organization, required this.issue,
    required this.imagePath, required this.description});
  @override
  State<ReportSummaryScreen> createState() => _ReportSummaryScreenState();
}

class _ReportSummaryScreenState extends State<ReportSummaryScreen> {
  bool _sending = false;

  Future<void> _send() async {
    if (_sending) return;
    setState(() => _sending = true);
    try {
      final tracking = await const ReportRepository().createReport(
        organization: widget.organization, issue: widget.issue,
        location: widget.location, description: widget.description,
        imagePath: widget.imagePath);
      if (!mounted) return;
      var foundEntry = false;
      Navigator.pushAndRemoveUntil(context,
        MaterialPageRoute(builder: (_) =>
          SubmissionSuccessScreen(reportNumber: tracking)),
        (route) {
          if (foundEntry || route.isFirst) return true;
          if (route.settings.name == '/report-creation') foundEntry = true;
          return false;
        });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _previewImage() {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('معاينة الصورة')),
      body: Center(child: InteractiveViewer(minScale: 1, maxScale: 5,
        child: Image.file(File(widget.imagePath), fit: BoxFit.contain))),
    )));
  }

  Widget _item(String title, String value) => Card(
    child: ListTile(
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold,
        color: AppColors.navy)),
      subtitle: Text(value)),
  );

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('مراجعة البلاغ'),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: Padding(padding: const EdgeInsets.all(20),
        child: Column(children: [
          Expanded(child: ListView(children: [
            const Text('مراجعة تفاصيل البلاغ', style: TextStyle(
              fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.navy)),
            const SizedBox(height: 18),
            _item('القسم المسؤول', widget.organization.name),
            _item('نوع المشكلة', widget.issue.name),
            _item('الموقع', '${widget.location.latitude.toStringAsFixed(6)}, '
              '${widget.location.longitude.toStringAsFixed(6)}'),
            _item('وصف المشكلة', widget.description.isEmpty
              ? 'لم تتم إضافة وصف' : widget.description),
            const SizedBox(height: 12),
            const Text('صورة المشكلة', style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.bold)),
            InkWell(onTap: _previewImage,
              child: Image.file(File(widget.imagePath), height: 180,
                width: double.infinity, fit: BoxFit.contain)),
            TextButton.icon(onPressed: _previewImage,
              icon: const Icon(Icons.zoom_in),
              label: const Text('معاينة الصورة')),
          ])),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton(
              onPressed: _sending ? null : _send,
              child: _sending
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('إرسال البلاغ'))),
        ]),
      ),
    ),
  );
}
