import 'package:material_ui/material_ui.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/theme/app_colors.dart';

  Widget reportSectionCard({required Widget child}) {
    return AppCard(
      radius: 18,
      child: child,
    );
  }

  Widget reportSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: AppColors.navy,
        fontSize: 17,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget reportDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(color: AppColors.hint),
        ),
      ],
    );
  }

