// نقطة دخول التطبيق: إعداد الثيم واللغة وتحديد الشاشة المناسبة عند التشغيل.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/services/secure_token_storage.dart';
import 'package:fix_my_city_application/core/theme/app_theme.dart';
import 'package:fix_my_city_application/core/repositories/auth_repository.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/login_screen.dart';
import 'package:fix_my_city_application/features/authentication/presentation/screens/portal_screen.dart';
import 'package:fix_my_city_application/features/onboarding/presentation/screens/splash_screen.dart';
import 'package:fix_my_city_application/features/onboarding/presentation/screens/welcome_screen.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (error) {
    debugPrint('Firebase background initialization failed: $error');
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
  } catch (error) {
    // The app can still run before the Firebase platform configuration is added.
    debugPrint('Firebase initialization skipped: $error');
  }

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

      const storage = SecureTokenStorage();
      final seenOnboarding = await storage.hasSeenOnboarding();
      final validSession = await AuthSession.instance.restoreSession();

      if (!mounted) return;
      setState(() {
        _hasSeenOnboarding = seenOnboarding;
        _isAuthenticated = validSession;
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

  @override
  Widget build(BuildContext context) {
    if (_checking) return const SplashScreen();

    if (_isAuthenticated) return const PortalScreen();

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
      home: ExitConfirmationScope(
        child: kReleaseMode
            ? const AuthGate(loadBaseUrlFirst: true)
            : const ServerConfigurationGate(),
      ),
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
      : const SplashScreen();
}


class ExitConfirmationScope extends StatefulWidget {
  const ExitConfirmationScope({super.key, required this.child});

  final Widget child;

  @override
  State<ExitConfirmationScope> createState() => _ExitConfirmationScopeState();
}

class _ExitConfirmationScopeState extends State<ExitConfirmationScope> {
  bool _showingDialog = false;

  Future<void> _confirmExit() async {
    if (_showingDialog) return;
    _showingDialog = true;

    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد الخروج'),
        content: const Text('هل تريد الخروج من التطبيق؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('خروج'),
          ),
        ],
      ),
    );

    _showingDialog = false;
    if (shouldExit == true) await SystemNavigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _confirmExit();
      },
      child: widget.child,
    );
  }
}
