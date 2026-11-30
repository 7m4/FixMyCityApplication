import '../../../core/network/auth_repository.dart';

class LoginController {
  const LoginController();
  Future<void> submit(String identity, String password) =>
      AuthSession.instance.login(identity.trim(), password);
}
