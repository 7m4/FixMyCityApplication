// إدارة حالة التحميل لعملية تسجيل الدخول وإشعار الشاشة عند تغير الحالة.
import 'package:flutter/foundation.dart';

import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';

/// UI-independent login state and API orchestration.
class LoginController extends ChangeNotifier {
  LoginController({AuthSession? session})
      : _session = session ?? AuthSession.instance;

  final AuthSession _session;
  bool _loading = false;
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
  bool get isLoading => _loading;

  Future<void> login(String nationalId, String password) async {
    if (_loading) return;
    _loading = true;
    if (!_disposed) notifyListeners();
    try {
      await _session.login(nationalId.trim(), password);
    } finally {
      _loading = false;
      if (!_disposed) notifyListeners();
    }
  }
}
