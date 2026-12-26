// عنصر عرض قابل لإعادة الاستخدام ضمن بلاغات المواطن.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/utilities/getters.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({required this.report, this.onTap, super.key});
  final Map<String, dynamic> report;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final status = report['status'];
    final statusId = Getters.reportStatusId(status) ?? -1;
    final statusLabel = Getters.reportStatusLabel(status);
    final statusColor = Getters.getChipColorByStatusId(statusId).$1;

    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.radius14),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.gap14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      report['title']?.toString() ?? 'بلاغ',
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.bold,
                        fontSize: AppFontSizes.bodyCompact,
                      ),
                    ),
                  ),
                  Text(
                    statusLabel,
                    style: TextStyle(
                      color: statusColor,
                      fontSize: AppFontSizes.micro,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                'رقم البلاغ: ${report['id'] ?? '-'}',
                textDirection: TextDirection.ltr,
                style: const TextStyle(
                  color: AppColors.text,
                  fontSize: AppFontSizes.micro,
                ),
              ),
              if (report['issueType'] != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  report['issueType'].toString(),
                  style: const TextStyle(
                    color: AppColors.text,
                    fontSize: AppFontSizes.caption,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(
                    Icons.business_outlined,
                    size: AppSizes.size16,
                    color: AppColors.text,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      report['location']?.toString() ?? '',
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: AppFontSizes.caption,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                report['date']?.toString() ?? '',
                style: const TextStyle(
                  color: AppColors.hint,
                  fontSize: AppFontSizes.micro,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
