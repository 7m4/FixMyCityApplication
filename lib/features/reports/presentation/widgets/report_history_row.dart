import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/utilities/getters.dart';
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:fix_my_city_application/features/reports/data/repositories/report_repository.dart';
import 'package:material_ui/material_ui.dart';

class ReportHistoryRow extends StatelessWidget {
  final int status;
  final String date;
  final String? Note;

  const new({super.key, required this.status, required this.date, this.Note});

  @override
  Widget build(BuildContext context) {
    var (color, background) = Getters.getChipColorByStatusId(status);
    return Expanded(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(date, style: AppTextStyles.reportLabel),
              StatusChip(
                status: reportStatusLabel(status),
                textColor: color,
                backgroundColor: background,
              ),
            ],
          ),
          SizedBox(height: AppSpacing.gap10),
          Container(
            padding: EdgeInsets.all(AppSpacing.gap7),
            decoration: (status == 4)
                ? BoxDecoration(
                    color: AppColors.errorLight,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  )
                : null,
            child: Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "الملاحظات:",
                      style: const TextStyle(
                        color: AppColors.text,
                        fontSize: AppFontSizes.bodySmall,
                      ),
                    ),
                    SizedBox(height: AppSpacing.gap3),
                    Text(
                      Note ?? "لا توجد ملاحظات",
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w600,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
