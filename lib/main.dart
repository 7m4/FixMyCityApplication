// نقطة دخول التطبيق: إعداد الثيم واللغة العربية ومسار تهيئة عنوان الخادم.
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/theme/app_theme.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/login_screen.dart';
import 'package:fix_my_city_application/features/home/presentation/screens/home_screen.dart';
import 'package:fix_my_city_application/features/onboarding/presentation/screens/welcome_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FixMyCityApp());
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.loadBaseUrlFirst});

  final bool loadBaseUrlFirst;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  bool _checking = true;
  bool _isAuthenticated = false;
  bool _hasSeenOnboarding = false;

  @override
  void initState() {
    super.initState();
    _resolveSession();
  }

  Future<void> _resolveSession() async {
    try {
      if (widget.loadBaseUrlFirst) {
        await ApiClient.loadBaseUrl();
      }

      final seenOnboarding = await _hasSeenOnboardingFlag();
      final validToken = await _hasValidToken();

      if (!mounted) return;
      setState(() {
        _hasSeenOnboarding = seenOnboarding;
        _isAuthenticated = validToken;
        _checking = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _hasSeenOnboarding = false;
        _isAuthenticated = false;
        _checking = false;
      });
    }
  }

  Future<bool> _hasSeenOnboardingFlag() async {
    // اقرأ المفتاح من SharedPreferences (مثلاً 'onboarding_completed' -> bool).
    // عند إنهاء صفحات الترحيب أو الضغط على "تخطي"، خزّن true.
    return false;
  }

  Future<bool> _hasValidToken() async {
    // 1. اقرأ التوكن من التخزين الآمن؛ إذا كان فارغاً أرجع false.
    // 2. تحقق من صلاحية JWT (exp مع هامش أمان) أو جرّب refreshToken.
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_isAuthenticated) {
      return HomeScreen(onOpenReports: () {});
    }

    return _hasSeenOnboarding ? const LoginScreen() : const WelcomeScreen();
  }
}

class FixMyCityApp extends StatelessWidget {
  const FixMyCityApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FixMyCity',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      locale: const Locale('ar', 'JO'),
      supportedLocales: const [Locale('ar', 'JO')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: kReleaseMode
          ? const AuthGate(loadBaseUrlFirst: true)
          : const ServerConfigurationGate(),
    );
  }
}

class ServerConfigurationGate extends StatefulWidget {
  const ServerConfigurationGate({super.key});

  @override
  State<ServerConfigurationGate> createState() =>
      _ServerConfigurationGateState();
}

class _ServerConfigurationGateState extends State<ServerConfigurationGate> {
  bool _ready = false;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _configure());
  }

  Future<void> _configure() async {
    try {
      await ApiClient.loadBaseUrl();
    } catch (_) {
      // Allow manual configuration if storage could not be read.
    }
    if (!mounted) return;
    _controller.text = ApiClient.baseUrl;
    String? error;
    bool saving = false;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, update) => PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('Server Configuration'),
            content: TextField(
              controller: _controller,
              textDirection: TextDirection.ltr,
              keyboardType: TextInputType.url,
              autocorrect: false,
              enabled: !saving,
              decoration: InputDecoration(
                labelText: 'Base URL',
                hintText: 'https://example.com',
                errorText: error,
              ),
            ),
            actions: [
              TextButton(
                onPressed: saving
                    ? null
                    : () async {
                        update(() {
                          saving = true;
                          error = null;
                        });
                        try {
                          await ApiClient.configureBaseUrl(_controller.text);
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                          }
                        } catch (_) {
                          if (dialogContext.mounted) {
                            update(() {
                              saving = false;
                              error = 'Invalid URL or unable to save configuration.';
                            });
                          }
                        }
                      },
                child: Text(saving ? 'Saving...' : 'Connect'),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) => _ready
      ? const AuthGate(loadBaseUrlFirst: false)
      : const Scaffold(body: Center(child: CircularProgressIndicator()));
}
