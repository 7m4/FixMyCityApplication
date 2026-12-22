// تنفيذ طلب تسجيل حساب جديد باستخدام Repository المصادقة.
import 'package:fix_my_city_application/features/authentication/data/repositories/auth_repository.dart';

class RegisterController {
  const RegisterController();
  Future<void> register({
    required String firstName, required String middleName,
    required String lastName, required String nationalId,
    required DateTime birthDate, required String phone,
    required String email, required String password,
  }) => AuthSession.instance.register(
    firstName: firstName, middleName: middleName, lastName: lastName,
    nationalId: nationalId, birthDate: birthDate, phone: phone,
    email: email, password: password,
  );
}
