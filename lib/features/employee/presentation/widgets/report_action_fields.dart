import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';

class ReportActionLabel extends StatelessWidget {
  const ReportActionLabel(this.label, {super.key, this.color = AppColors.navy});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Text(label, textAlign: TextAlign.right,
    style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.bold));
}

InputDecoration reportActionDecoration({String? hint, bool error = false}) =>
    InputDecoration(hintText: hint, enabledBorder: error ? OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1.4),
    ) : null);
