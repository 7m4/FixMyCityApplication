import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/widgets/app_button.dart';
import 'package:fix_my_city_application/core/widgets/app_message_state.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/creation_options.dart';
import 'package:fix_my_city_application/features/report_creation/data/models/report_draft.dart';
import 'package:fix_my_city_application/features/report_creation/logic/controllers/creation_options_controller.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/department_option_tile.dart';
import 'package:fix_my_city_application/features/report_creation/presentation/widgets/report_step_scaffold.dart';

class DepartmentSelectionScreen extends StatefulWidget {
  const DepartmentSelectionScreen({
    super.key,
    required this.draft,
    required this.onNext,
    required this.onBack,
  });

  final ReportDraft draft;
  final VoidCallback onNext;
  final VoidCallback onBack;

  @override
  State<DepartmentSelectionScreen> createState() =>
      _DepartmentSelectionScreenState();
}

class _DepartmentSelectionScreenState extends State<DepartmentSelectionScreen> {
  late Future<CreationOptions> _optionsFuture;

  @override
  void initState() {
    super.initState();
    _optionsFuture = _fetchOptions();
  }

  Future<CreationOptions> _fetchOptions() {
    final cached = widget.draft.options;
    if (cached != null) return Future.value(cached);
    return const CreationOptionsController().load(widget.draft.location!);
  }

  void _reload() {
    setState(() {
      widget.draft
        ..organization = null
        ..issue = null
        ..options = null;
      _optionsFuture = _fetchOptions();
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
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.sm,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: FutureBuilder<CreationOptions>(
          future: _optionsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const AppLoadingState(
                message: 'جاري تحميل الجهات المسؤولة...',
              );
            }
            if (snapshot.hasError || !snapshot.hasData) {
              return AppMessageState(
                icon: Icons.wifi_off_outlined,
                title: 'تعذر تحميل الجهات المتاحة',
                description:
                    snapshot.error?.toString() ??
                    'لم يتم استرجاع الجهات المتاحة.',
                actionLabel: 'إعادة المحاولة',
                onAction: _reload,
              );
            }
            return _OrganizationList(
              draft: widget.draft,
              options: snapshot.data!,
              onSelect: (dept) => setState(() {
                widget.draft.selectOrganization(dept, snapshot.data!);
              }),
              onNext: widget.onNext,
            );
          },
        ),
      ),
    );
  }
}

class _OrganizationList extends StatelessWidget {
  const _OrganizationList({
    required this.draft,
    required this.options,
    required this.onSelect,
    required this.onNext,
  });

  final ReportDraft draft;
  final CreationOptions options;
  final ValueChanged<dynamic> onSelect; // استبدل dynamic بنوع department الفعلي
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final departments = options.organizations;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'إلى أي قسم يتبع بلاغك؟',
          style: AppTextStyles.reportHeading,
        ),
        const SizedBox(height: AppSpacing.sm),
        const Text(
          'اختر القسم الإداري المختص بمعالجة المشكلة في الموقع المحدد.',
          style: AppTextStyles.reportBody,
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: departments.isEmpty
              ? const AppMessageState(
                  icon: Icons.location_off_outlined,
                  title: 'لا توجد جهات متاحة',
                  description: 'لا توجد جهات متاحة لهذه المنطقة.',
                )
              : ListView.builder(
                  itemCount: departments.length,
                  itemBuilder: (context, index) {
                    final department = departments[index];
                    return DepartmentOptionTile(
                      department: department,
                      selected: department.id == draft.organization?.id,
                      onTap: () => onSelect(department),
                    );
                  },
                ),
        ),
        AppButton(
          label: 'متابعة',
          height: AppSizes.size50,
          radius: AppRadius.radius10,
          textStyle: AppTextStyles.reportButton,
          onPressed: draft.organization == null ? null : onNext,
        ),
      ],
    );
  }
}
