import 'package:flutter/material.dart';
import '../../../../core/widgets/app_bar.dart';
import 'package:latlong2/latlong.dart';
import '../../../../core/network/report_repository.dart';
import '../../../../core/theme/app_colors.dart';
import 'issue_type_screen.dart';
import '../../logic/controllers/creation_options_controller.dart';
import '../widgets/department_option_tile.dart';
import '../../../../core/widgets/app_message_state.dart';
import '../../../../core/widgets/app_button.dart';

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
    _options = const CreationOptionsController().load(widget.location);
  }

  void _reload() {
    setState(() {
      _selected = null;
      _options = const CreationOptionsController().load(widget.location);
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: const AppHeader(title: 'إنشاء بلاغ جديد'),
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
            if (snapshot.hasError || !snapshot.hasData) {
              return AppMessageState(
                icon: Icons.wifi_off_outlined,
                title: 'تعذر تحميل الجهات المتاحة',
                description: snapshot.error?.toString() ?? 'لم يتم استرجاع الجهات المتاحة.',
                actionLabel: 'إعادة المحاولة', onAction: _reload,
              );
            }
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
                      return DepartmentOptionTile(
                        department: department, selected: selected,
                        onTap: () => setState(() => _selected = department),
                      );
                    },
                  )),
              AppButton(label: 'التالي', height: 52,
                  onPressed: _selected == null ? null : () =>
                    Navigator.push(context, MaterialPageRoute(
                      builder: (_) => IssueTypeScreen(location: widget.location,
                        organization: _selected!, options: options))),
              ),
            ]);
          },
        ),
      ),
    );
}
