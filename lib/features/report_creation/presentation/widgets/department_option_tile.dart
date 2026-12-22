// بطاقة اختيار الجهة: نفس النمط المرئي لبطاقات Figma، وقيمة الجهة من API.
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';

class DepartmentOptionTile extends StatelessWidget {
  const DepartmentOptionTile({
    super.key, required this.department, required this.selected, required this.onTap,
  });

  final OrganizationOption department;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ReportOptionTile(
      title: department.name,
      subtitle: department.description,
      selected: selected,
      onTap: onTap,
      height: AppSizes.departmentCardHeight,
      iconAsset: 'assets/figma/report_creation/department_icon.svg',
    );
  }
}

/// مكون عرض واحد يستخدم أيضاً لفئات المشكلات؛ الاختيار لا يغير البيانات بنفسه.
class ReportOptionTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;
  final double height;
  final String iconAsset;
  final String? symbol;

  const ReportOptionTile({
    super.key, required this.title, this.subtitle, required this.selected,
    required this.onTap, required this.height, required this.iconAsset, this.symbol,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.gap10),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? AppColors.primaryLight : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
            side: BorderSide(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.md),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: height),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.gap10),
                child: Row(
                  children: [
                    SizedBox(
                      width: AppSizes.size44, height: AppSizes.size44,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SvgPicture.asset(iconAsset),
                          if (selected)
                            const Icon(Icons.check, color: AppColors.primary)
                          else if (symbol != null)
                            Text(symbol!, style: const TextStyle(
                              color: AppColors.primary,
                              fontSize: AppFontSizes.title,
                              fontWeight: FontWeight.w600,
                            )),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.gap28),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(title, style: AppTextStyles.reportValue),
                          if (subtitle != null && subtitle!.trim().isNotEmpty)
                            Text(subtitle!, style: AppTextStyles.reportLabel),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
