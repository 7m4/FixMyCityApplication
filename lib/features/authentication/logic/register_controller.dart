import '../../../core/network/auth_repository.dart';

class RegisterController {
  const RegisterController();
  Future<void> submit({required String firstName, required String middleName, required String lastName, required String nationalId, required DateTime birthDate, required String phone, required String email, required String password}) async {
    await AuthSession.instance.register(firstName: firstName.trim(), middleName: middleName.trim(), lastName: lastName.trim(), nationalId: nationalId.trim(), birthDate: birthDate, phone: phone.trim(), email: email.trim(), password: password);
  }
}
