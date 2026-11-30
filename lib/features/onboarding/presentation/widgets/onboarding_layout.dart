import 'package:material_ui/material_ui.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_button.dart';

class OnboardingLayout extends StatelessWidget {
  const OnboardingLayout({super.key, required this.header,
    required this.onSkip, required this.content, required this.buttonLabel,
    required this.onContinue, this.progress});
  final Widget header;
  final VoidCallback onSkip;
  final Widget content;
  final String buttonLabel;
  final VoidCallback onContinue;
  final double? progress;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: DefaultTextStyle.merge(
              style: const TextStyle(color: AppColors.primary,
                fontWeight: FontWeight.bold, fontSize: 18),
              child: header,
            )),
            TextButton(onPressed: onSkip, child: const Text('تخطّي')),
          ]),
          if (progress != null) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress,
              color: AppColors.primary, backgroundColor: AppColors.border),
          ],
          const SizedBox(height: 24),
          Expanded(child: content),
          const SizedBox(height: 24),
          AppButton(label: buttonLabel, onPressed: onContinue),
        ]),
      ),
    ),
  );
}
