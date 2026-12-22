// الخطوة الثانية: تحميل الجهات المتاحة للموقع وحفظ الجهة المختارة في المسودة.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_step_scaffold.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/app_message_state.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/logic/controllers/creation_options_controller.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/department_option_tile.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';

class DepartmentSelectionScreen extends StatefulWidget {
  const DepartmentSelectionScreen({super.key, required this.draft, required this.onNext, required this.onBack});

  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<DepartmentSelectionScreen> createState() => _DepartmentSelectionScreenState();
}

class _DepartmentSelectionScreenState extends State<DepartmentSelectionScreen> {
  // late تعني أن القيمة سوف تهيأ في initState قبل استخدامها في build.
  late Future<CreationOptions> _options;

  @override
  void initState() {
    super.initState();
    // إذا سبق تحميل الخيارات لنفس الموقع نستخدمها بدلاً من طلب جديد.
    final cached = widget.draft.options;
    _options = cached != null
        ? Future.value(cached)
        : _loadOptions();
  }

  Future<CreationOptions> _loadOptions() {
    return const CreationOptionsController().load(widget.draft.location!);
  }

  void _reload() {
    setState(() {
      widget.draft.organization = null;
      widget.draft.issue = null;
      widget.draft.options = null;
      _options = _loadOptions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ReportStepScaffold(
      title: 'اختيار القسم',
      onBack: widget.onBack,
      whiteHeader: true,
      step: 2,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
        // FutureBuilder يعتمد على Future واحد. لا ننشئ طلب API داخل build.
        child: FutureBuilder<CreationOptions>(
          future: _options,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AppLoadingState(message: 'جاري تحميل الجهات المسؤولة...');
            }

            if (snapshot.hasError || !snapshot.hasData) {
              return AppMessageState(
                icon: Icons.wifi_off_outlined,
                title: 'تعذر تحميل الجهات المتاحة',
                description: snapshot.error?.toString() ?? 'لم يتم استرجاع الجهات المتاحة.',
                actionLabel: 'إعادة المحاولة',
                onAction: _reload,
              );
            }

            return _buildOrganizationList(snapshot.data!);
          },
        ),
      ),
    );
  }

  // فصل عرض القائمة عن تحميل البيانات يجعل build أقصر وأسهل للقراءة.
  Widget _buildOrganizationList(CreationOptions options) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('إلى أي قسم يتبع بلاغك؟', style: AppTextStyles.reportHeading),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'اختر القسم الإداري المختص بمعالجة المشكلة في الموقع المحدد.',
          style: AppTextStyles.reportBody,
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: options.organizations.isEmpty
              ? const AppMessageState(
                  icon: Icons.location_off_outlined,
                  title: 'لا توجد جهات متاحة',
                  description: 'لا توجد جهات متاحة لهذه المنطقة.',
                )
              : ListView.builder(
                  itemCount: options.organizations.length,
                  itemBuilder: (context, index) {
                    final department = options.organizations[index];
                    return DepartmentOptionTile(
                      department: department,
                      selected: department.id == widget.draft.organization?.id,
                      onTap: () => setState(() {
                        // نعدّل المسودة المشتركة، لا نسخة محلية أخرى من الجهة.
                        widget.draft.selectOrganization(department, options);
                      }),
                    );
                  },
                ),
        ),
        AppButton(
          label: 'متابعة',
          height: AppSizes.size50,
          radius: AppRadius.radius10,
          textStyle: AppTextStyles.reportButton,
          onPressed: widget.draft.organization == null ? null : widget.onNext,
        ),
      ],
    );
  }
}
