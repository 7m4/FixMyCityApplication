import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/widgets/app_card.dart';
import 'package:fix_my_city_application/core/widgets/status_chip.dart';
import 'package:material_ui/material_ui.dart';

class ReportListItemRow extends StatelessWidget {
  final String issueType;
  final String trackingNumber;
  final String dateTime;
  final String status;
  final VoidCallback? onTap;

  const ReportListItemRow({
    super.key,
    required this.issueType,
    required this.trackingNumber,
    required this.dateTime,
    required this.status,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final statusNo = int.tryParse(status) ?? -1;
    final statusValue = switch (statusNo) {
      0 => "تحت المراجعة",
      1 => "جديد",
      2 => "قيد المعالجة",
      3 => "تم الحل",
      4 => "مرفوض",
      _ => "مجهول",
    };

    final (color, background) = switch (statusNo) {
      0 => (AppColors.warning, AppColors.warningLight),
      1 => (AppColors.primary, AppColors.primaryLight),
      2 => (AppColors.primary, AppColors.primaryLight),
      3 => (AppColors.success, AppColors.successLight),
      4 => (AppColors.error, AppColors.errorLight),
      _ => (AppColors.textSecondary, AppColors.hint),
    };

    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  issueType,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),

                const SizedBox(height: AppSpacing.gap10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('رقم التتبع: $trackingNumber'),
                    StatusChip(
                      status: statusValue,
                      backgroundColor: background,
                      textColor: color,
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.gap10),

                Text(dateTime.toString()),
              ],
            ),
          ),
        ),
        SizedBox(height: AppSpacing.gap7),
      ],
    );
  }
}
