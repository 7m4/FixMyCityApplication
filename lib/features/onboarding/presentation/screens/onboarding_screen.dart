// شاشة شرح التطبيق، وتحفظ إكمال الشرح أو تخطيه.
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/services/secure_token_storage.dart';
import 'package:fix_my_city_application/core/theme/app_colors.dart';
import 'package:fix_my_city_application/core/theme/app_radius.dart';
import 'package:fix_my_city_application/core/theme/app_sizes.dart';
import 'package:fix_my_city_application/core/theme/app_spacing.dart';
import 'package:fix_my_city_application/core/theme/app_text_styles.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/login_screen.dart';
import 'package:fix_my_city_application/features/onboarding/presentation/widgets/onboarding_layout.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<(String, String, IconData)> _pages = const [
    ('التعرّف على التطبيق', 'أرسل بلاغاً عن مشاكل الحي مثل الحفر وتراكم النفايات وانقطاع الإنارة وتلف الأرصفة.', Icons.location_city_outlined),
    ('الموقع والقسم', 'حدّد مكان المشكلة بدقة على الخريطة ثم اختر القسم الإداري المسؤول.', Icons.map_outlined),
    ('نوع المشكلة وتفاصيلها', 'اختر فئة المشكلة وأرفق صورة واضحة واكتب وصفاً مختصراً.', Icons.photo_camera_outlined),
    ('مراجعة البلاغ وإرساله', 'راجع تفاصيل البلاغ قبل الإرسال واحتفظ برقم التتبع بعد نجاح العملية.', Icons.fact_check_outlined),
    ('المتابعة والإشعارات', 'تابع حالة البلاغ وسجل التحديثات، وستصلك إشعارات عند حدوث تغيير.', Icons.notifications_active_outlined),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await const SecureTokenStorage().saveOnboardingCompleted();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _continue() {
    if (_currentPage == _pages.length - 1) {
      _finishOnboarding();
    } else {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return OnboardingLayout(
      header: Text('الخطوة ${_currentPage + 1} من ${_pages.length}'),
      onSkip: _finishOnboarding,
      progress: (_currentPage + 1) / _pages.length,
      buttonLabel: _currentPage == _pages.length - 1 ? 'ابدأ الآن' : 'التالي',
      onContinue: _continue,
      content: PageView.builder(
        controller: _pageController,
        itemCount: _pages.length,
        onPageChanged: (index) => setState(() => _currentPage = index),
        itemBuilder: (context, index) {
          final item = _pages[index];
          return Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item.$3, size: AppSizes.size76, color: AppColors.primary),
                const SizedBox(height: AppSpacing.gap28),
                Text(
                  item.$1,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.screenTitle,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  item.$2,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.text,
                    height: 1.8,
                    fontSize: AppFontSizes.bodyCompact,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
