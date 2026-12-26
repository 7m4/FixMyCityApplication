import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/core/utilities/getters.dart';
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

class ReportHistoryRow extends StatelessWidget {
  final int status;
  final String date;
  final String? note;

  const ReportHistoryRow({
    super.key,
    required this.status,
    required this.date,
    this.note,
  });

  @override
  Widget build(BuildContext context) {
    final (color, background) = Getters.getChipColorByStatusId(status);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(date, style: AppTextStyles.reportLabel),
            StatusChip(
              status: Getters.reportStatusLabel(status),
              textColor: color,
              backgroundColor: background,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gap10),
        Container(
          padding: const EdgeInsets.all(AppSpacing.gap7),
          decoration: status == 5
              ? BoxDecoration(
                  color: AppColors.errorLight,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'الملاحظات:',
                style: TextStyle(
                  color: AppColors.text,
                  fontSize: AppFontSizes.bodySmall,
                ),
              ),
              const SizedBox(height: AppSpacing.gap3),
              Text(
                note ?? 'لا توجد ملاحظات',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w600,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
