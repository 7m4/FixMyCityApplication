// شاشة الترحيب الأولى، وتحفظ تخطيها حتى لا تظهر عند التشغيل التالي.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/services/secure_token_storage.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/login_screen.dart';
import 'package:fix_my_city_application/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:fix_my_city_application/features/onboarding/presentation/widgets/onboarding_layout.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _skip(BuildContext context) async {
    await const SecureTokenStorage().saveOnboardingCompleted();
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) => OnboardingLayout(
    header: const Text('FixMyCity'),
    onSkip: () => _skip(context),
    buttonLabel: 'متابعة الشرح',
    onContinue: () => Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const OnboardingScreen()),
    ),
    content: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('صوتك خطوة نحو مدينة أفضل', style: AppTextStyles.screenTitle),
      const SizedBox(height: AppSpacing.gap10),
      const Text(
        'تعرّف على التطبيق وكيف يساعدك على الإبلاغ عن مشاكل حيّك ومتابعتها.',
        style: TextStyle(color: AppColors.text, height: 1.7),
      ),
      const SizedBox(height: AppSpacing.lg),
      Expanded(
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(AppRadius.radius18),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.play_circle_outline,
                color: AppColors.primary,
                size: AppSizes.size72,
              ),
              SizedBox(height: AppSpacing.md),
              Text(
                'فيديو تعريفي',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.bold,
                  fontSize: AppFontSizes.subtitle,
                ),
              ),
              SizedBox(height: AppSpacing.sm),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
                child: Text(
                  'سيتم إضافة الفيديو التعريفي لاحقاً. يمكنك المتابعة للتعرّف على خطوات استخدام التطبيق.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.text, height: 1.6),
                ),
              ),
            ],
          ),
        ),
      ),
    ]),
  );
}
