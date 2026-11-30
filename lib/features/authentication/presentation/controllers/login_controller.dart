import 'package:flutter/foundation.dart';
import '../../../../core/network/auth_repository.dart';

/// UI-independent login state and API orchestration.
class LoginController extends ChangeNotifier {
  LoginController({AuthSession? session})
      : _session = session ?? AuthSession.instance;

  final AuthSession _session;
  bool _loading = false;
  bool get isLoading => _loading;

  Future<void> login(String nationalId, String password) async {
    if (_loading) return;
    _loading = true;
    notifyListeners();
    try {
      await _session.login(nationalId.trim(), password);
    } finally {
      _loading = false;
      notifyListeners();
    }
  }
}
