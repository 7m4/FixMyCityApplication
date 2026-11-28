import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/network/report_repository.dart';
import '../../../core/theme/app_colors.dart';
import 'issue_type_screen.dart';

class DepartmentSelectionScreen extends StatefulWidget {
  final LatLng location;
  const DepartmentSelectionScreen({super.key, required this.location});
  @override
  State<DepartmentSelectionScreen> createState() => _DepartmentSelectionScreenState();
}

class _DepartmentSelectionScreenState extends State<DepartmentSelectionScreen> {
  late Future<CreationOptions> _options;
  OrganizationOption? _selected;
  @override
  void initState() {
    super.initState();
    _options = const ReportRepository().getCreationOptions(widget.location);
  }

  void _reload() {
    setState(() {
      _selected = null;
      _options = const ReportRepository()
          .getCreationOptions(widget.location);
    });
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      appBar: AppBar(title: const Text('إنشاء بلاغ جديد'),
        backgroundColor: AppColors.primary, foregroundColor: Colors.white),
      body: Padding(padding: const EdgeInsets.all(20),
        child: FutureBuilder<CreationOptions>(
          future: _options,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.primary),
                    SizedBox(height: 24),
                    Text('جاري تحميل الجهات المسؤولة...',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                        color: AppColors.navy)),
                    SizedBox(height: 12),
                    Text('يتم تحديد الجهات والمشاكل المتاحة بناءً على الموقع المختار.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16)),
                  ],
                ),
              );
            }
            if (snapshot.hasError) return Center(child: Column(
              mainAxisSize: MainAxisSize.min, children: [
                Text(snapshot.error.toString(), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _reload, child: const Text('إعادة المحاولة')),
              ]));
            if (!snapshot.hasData) return Center(child: Column(
              mainAxisSize: MainAxisSize.min, children: [
                const Text('لم يتم استرجاع الجهات المتاحة.'),
                const SizedBox(height: 12),
                ElevatedButton(onPressed: _reload, child: const Text('إعادة المحاولة')),
              ]));
            final options = snapshot.data!;
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('اختيار القسم المسؤول',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold,
                  color: AppColors.navy)),
              const SizedBox(height: 8),
              const Text('الجهات المتاحة في الموقع المحدد.',
                style: TextStyle(fontSize: 16)),
              const SizedBox(height: 24),
              Expanded(child: options.organizations.isEmpty
                ? const Center(child: Text('لا توجد جهات متاحة لهذه المنطقة.'))
                : ListView.builder(
                    itemCount: options.organizations.length,
                    itemBuilder: (context, index) {
                      final department = options.organizations[index];
                      final selected = department.id == _selected?.id;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: AppColors.surface,
                        child: ListTile(
                          title: Text(department.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                          trailing: Icon(selected ? Icons.check_circle
                            : Icons.circle_outlined,
                            color: selected ? AppColors.primary : Colors.grey),
                          onTap: () => setState(() => _selected = department),
                        ));
                    },
                  )),
              SizedBox(width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: _selected == null ? null : () =>
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => IssueTypeScreen(location: widget.location,
                        organization: _selected!, options: options))),
                  child: const Text('التالي'))),
            ]);
          },
        ),
      ),
    ),
  );
}
