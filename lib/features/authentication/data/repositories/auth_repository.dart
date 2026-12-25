// جلسة محلية تجريبية؛ لا تتصل بأي خادم ولا تحفظ بيانات حساسة.
class AuthSession {
  AuthSession._();
  static final AuthSession instance = AuthSession._();

  String firstName = '';
  String lastName = '';
  String email = '';
  String phoneNumber = '';
  List<String> roles = [];

  bool get canUseEmployee => roles.any((role) => role.toLowerCase() == 'orgadmin');
  bool get canUseAdmin => roles.any((role) {
    final value = role.toLowerCase();
    return value == 'sysadmin' || value == 'systemadmin';
  });

  Future<void> login(String nationalId, String password) async {
    firstName = 'مستخدم';
    lastName = 'تجريبي';
    email = 'demo@fixmycity.local';
    phoneNumber = '0790000000';
    // يتيح تسجيل الدخول التجريبي استعراض البوابات الثلاث.
    roles = ['citizen', 'orgadmin', 'sysadmin'];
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
    this.firstName = firstName;
    this.lastName = lastName;
    phoneNumber = phone;
    this.email = email;
    roles = ['citizen'];
  }

  Future<void> logout() async {
    firstName = '';
    lastName = '';
    email = '';
    phoneNumber = '';
    roles = [];
  }

  Future<void> changeEmail(String value) async => email = value;
  Future<void> changePhone(String value) async => phoneNumber = value;
  Future<void> changePassword(String current, String next) async {}
}
