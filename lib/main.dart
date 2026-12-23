// نقطة دخول التطبيق: إعداد الثيم واللغة العربية ومسار تهيئة عنوان الخادم.
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/theme/app_theme.dart';
import 'package:fix_my_city_application/features/onboarding/presentation/screens/welcome_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FixMyCityApp());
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
      builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child ?? const SizedBox.shrink()),
      home: kReleaseMode ? const WelcomeScreen() : const ServerConfigurationGate(),
    );
  }
}

class ServerConfigurationGate extends StatefulWidget {
  const ServerConfigurationGate({super.key});

  @override
  State<ServerConfigurationGate> createState() => _ServerConfigurationGateState();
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
                onPressed: saving ? null : () async {
                  update(() { saving = true; error = null; });
                  try {
                    await ApiClient.configureBaseUrl(_controller.text);
                    if (dialogContext.mounted) Navigator.of(dialogContext).pop();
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
      ? const WelcomeScreen()
      : const Scaffold(body: Center(child: CircularProgressIndicator()));
}
