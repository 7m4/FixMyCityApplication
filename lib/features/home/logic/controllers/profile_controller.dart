// منطق العمل ضمن واجهة المواطن؛ فصل العمليات عن بناء الواجهة.
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';

class ProfileController {
  final session = AuthSession.instance;
  Future<void> update(String type, String value, String oldPassword, String newPassword) async {
    if (type == 'password') {
      await session.changePassword(oldPassword, newPassword);
    } else if (type == 'phone') {
      await session.changePhone(value.trim());
    } else {
      await session.changeEmail(value.trim());
    }
  }
  Future<void> logout() async { await session.logout(); }
}
