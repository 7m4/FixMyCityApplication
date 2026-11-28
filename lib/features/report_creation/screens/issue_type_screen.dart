import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/network/report_repository.dart';
import '../../../core/theme/app_colors.dart';
import 'image_upload_screen.dart';

class IssueTypeScreen extends StatefulWidget {
  final LatLng location;
  final OrganizationOption organization;
  final CreationOptions options;
  const IssueTypeScreen({super.key, required this.location,
    required this.organization, required this.options});
  @override
  State<IssueTypeScreen> createState() => _IssueTypeScreenState();
}

class _IssueTypeScreenState extends State<IssueTypeScreen> {
  IssueOption? _selected;
  @override
  Widget build(BuildContext context) {
    final issues = widget.options.issues
      .where((issue) => issue.organizationId == widget.organization.id).toList();
    return Directionality(textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('نوع المشكلة'),
          backgroundColor: AppColors.primary, foregroundColor: Colors.white),
        body: Padding(padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('اختيار نوع المشكلة', style: TextStyle(
              fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.navy)),
            const SizedBox(height: 8),
            Text('القسم: ${widget.organization.name}'),
            const SizedBox(height: 20),
            Expanded(child: issues.isEmpty
              ? const Center(child: Text('لا توجد أنواع مشاكل متاحة لهذه الجهة.'))
              : ListView.builder(
                  itemCount: issues.length,
                  itemBuilder: (context, index) {
                    final issue = issues[index];
                    final selected = issue.id == _selected?.id;
                    return Card(color: Colors.white,
                      child: ListTile(title: Text(issue.name),
                        trailing: Icon(selected ? Icons.check_circle
                          : Icons.circle_outlined,
                          color: selected ? AppColors.primary : Colors.grey),
                        onTap: () => setState(() => _selected = issue)));
                  })),
            SizedBox(width: double.infinity, height: 52,
              child: ElevatedButton(
                onPressed: _selected == null ? null : () =>
                  Navigator.push(context, MaterialPageRoute(
                    builder: (_) => ImageUploadScreen(location: widget.location,
                      organization: widget.organization, issue: _selected!))),
                child: const Text('التالي'))),
          ]),
        ),
      ),
    );
  }
}
