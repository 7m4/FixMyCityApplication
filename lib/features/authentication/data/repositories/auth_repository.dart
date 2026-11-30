import '../../../../core/services/secure_token_storage.dart';
import '../../../../core/network/api_client.dart';

class AuthSession {
  AuthSession._();
  static final AuthSession instance = AuthSession._();
  final SecureTokenStorage _storage = const SecureTokenStorage();

  String firstName = '';
  String lastName = '';
  String email = '';
  String phoneNumber = '';
  List<String> roles = [];

  bool get canUseEmployee => roles.any((role) {
        final name = role.toLowerCase();
        return name == 'orgadmin' || name == 'employee' ||
            name == 'organizationadmin';
      });
  bool get canUseAdmin => roles.any((role) {
        final name = role.toLowerCase();
        return name == 'sysadmin' || name == 'systemadmin';
      });

  Future<void> _accept(Map<String, dynamic> response) async {
    final data = response['data'];
    if (data is! Map) throw const ApiException('استجابة تسجيل الدخول غير صالحة.');
    final access = data['accessToken']?.toString() ?? '';
    final refresh = data['refreshToken']?.toString() ?? '';
    if (access.isEmpty || refresh.isEmpty) {
      throw const ApiException('لم يُرجع الخادم رموز الجلسة المطلوبة.');
    }
    await _storage.saveAccessToken(access);
    await _storage.saveRefreshToken(refresh);
    firstName = data['firstName']?.toString() ?? '';
    lastName = data['lastName']?.toString() ?? '';
    email = data['email']?.toString() ?? '';
    phoneNumber = data['phoneNumber']?.toString() ?? '';
    roles = (data['roles'] is List)
        ? (data['roles'] as List).map((item) => item.toString()).toList()
        : [];
  }

  Future<void> login(String nationalId, String password) async {
    final response = await ApiClient.instance.post('/api/Auth/login',
        body: {'nationalId': nationalId, 'password': password},
        authenticated: false);
    await _accept(response);
  }

  Future<void> register({
    required String firstName,
    required String middleName,
    required String lastName,
    required String nationalId,
    required DateTime birthDate,
    required String phone,
    required String email,
    required String password,
  }) async {
    final date = '${birthDate.year.toString().padLeft(4, '0')}-${birthDate.month.toString().padLeft(2, '0')}-${birthDate.day.toString().padLeft(2, '0')}';
    final response = await ApiClient.instance.post('/api/Auth/register',
        authenticated: false,
        body: {
          'firstName': firstName,
          'middleName': middleName,
          'lastName': lastName,
          'nationalId': nationalId,
          'birthDate': date,
          'phone': phone,
          'email': email,
          'password': password
        });
    await _accept(response);
  }

  Future<void> logout() async {
    final refresh = await _storage.readRefreshToken();
    if (refresh != null && refresh.isNotEmpty) {
      try {
        await ApiClient.instance.post('/api/Auth/logout',
            body: {'refreshToken': refresh}, authenticated: false);
      } catch (_) {
        // Always clear the local session, including when offline.
      }
    }
    await _storage.clearTokens();
    firstName = '';
    lastName = '';
    email = '';
    phoneNumber = '';
    roles = [];
  }

  Future<void> changeEmail(String value) async {
    await ApiClient.instance.put('/api/Users/me/email', body: {'email': value});
    email = value;
  }

  Future<void> changePhone(String value) async {
    await ApiClient.instance.put('/api/Users/me/phone',
        body: {'phoneNumber': value});
    phoneNumber = value;
  }

  Future<void> changePassword(String current, String next) async {
    await ApiClient.instance.put('/api/Users/me/password',
        body: {'currentPassword': current, 'newPassword': next});
  }
}
