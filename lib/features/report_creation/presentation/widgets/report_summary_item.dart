// حقل داخل بطاقة مراجعة واحدة: العنوان صغير والقيمة أسفله كما في Figma.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';

class ReportSummaryItem extends StatelessWidget {
  const ReportSummaryItem(this.title, this.value, {super.key});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.reportLabel),
          Text(value, style: AppTextStyles.reportValue),
        ],
      ),
    );
  }
}
