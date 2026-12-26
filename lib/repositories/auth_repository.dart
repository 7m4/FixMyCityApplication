// Repository المصادقة: تسجيل الدخول واستعادة الجلسة وإدارة بيانات الحساب.
import 'dart:convert';

import 'package:fix_my_city_application/core/network/api_client.dart';
import 'package:fix_my_city_application/core/services/secure_token_storage.dart';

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
    return name == 'orgadmin';
  });

  bool get canUseAdmin => roles.any((role) {
    final name = role.toLowerCase();
    return name == 'sysadmin' || name == 'systemadmin';
  });

  Future<void> _accept(Map<String, dynamic> response) async {
    final data = response['data'];
    if (data is! Map) {
      throw const ApiException('استجابة تسجيل الدخول غير صالحة.');
    }

    final access = data['accessToken']?.toString() ?? '';
    final refresh = data['refreshToken']?.toString() ?? '';
    if (access.isEmpty || refresh.isEmpty) {
      throw const ApiException('لم يُرجع الخادم رموز الجلسة المطلوبة.');
    }

    firstName = data['firstName']?.toString() ?? '';
    lastName = data['lastName']?.toString() ?? '';
    email = data['email']?.toString() ?? '';
    phoneNumber = data['phoneNumber']?.toString() ?? '';
    roles = data['roles'] is List
        ? (data['roles'] as List).map((item) => item.toString()).toList()
        : [];

    await _storage.saveAccessToken(access);
    await _storage.saveRefreshToken(refresh);
    await _saveProfile();
  }

  Future<void> _saveProfile() => _storage.saveUserProfile(jsonEncode({
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
    'phoneNumber': phoneNumber,
    'roles': roles,
  }));

  void _clearProfile() {
    firstName = '';
    lastName = '';
    email = '';
    phoneNumber = '';
    roles = [];
  }

  Future<bool> restoreSession() async {
    final access = await _storage.readAccessToken();
    final refresh = await _storage.readRefreshToken();
    final savedProfile = await _storage.readUserProfile();

    if (access == null ||
        access.isEmpty ||
        refresh == null ||
        refresh.isEmpty ||
        savedProfile == null) {
      await _storage.clearTokens();
      _clearProfile();
      return false;
    }

    try {
      final profile = jsonDecode(savedProfile);
      if (profile is! Map) throw const FormatException('Invalid profile');

      firstName = profile['firstName']?.toString() ?? '';
      lastName = profile['lastName']?.toString() ?? '';
      email = profile['email']?.toString() ?? '';
      phoneNumber = profile['phoneNumber']?.toString() ?? '';
      roles = profile['roles'] is List
          ? (profile['roles'] as List).map((item) => item.toString()).toList()
          : [];

      if (_isAccessTokenExpired(access)) {
        final refreshed = await ApiClient.instance.refreshSession();
        if (!refreshed) {
          await _storage.clearTokens();
          _clearProfile();
          return false;
        }
      }

      return true;
    } catch (_) {
      await _storage.clearTokens();
      _clearProfile();
      return false;
    }
  }

  bool _isAccessTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(parts[1]))),
      );
      if (payload is! Map || payload['exp'] is! num) return true;

      final expiry = DateTime.fromMillisecondsSinceEpoch(
        (payload['exp'] as num).toInt() * 1000,
      );
      return !expiry.isAfter(DateTime.now().add(const Duration(seconds: 30)));
    } catch (_) {
      return true;
    }
  }

  Future<void> login(String nationalId, String password) async {
    final response = await ApiClient.instance.post(
      '/api/Auth/login',
      body: {'nationalId': nationalId, 'password': password},
      authenticated: false,
    );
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
    final date =
        '${birthDate.year.toString().padLeft(4, '0')}-${birthDate.month.toString().padLeft(2, '0')}-${birthDate.day.toString().padLeft(2, '0')}';
    final response = await ApiClient.instance.post(
      '/api/Auth/register',
      authenticated: false,
      body: {
        'firstName': firstName,
        'middleName': middleName,
        'lastName': lastName,
        'nationalId': nationalId,
        'birthDate': date,
        'phone': phone,
        'email': email,
        'password': password,
      },
    );
    await _accept(response);
  }

  Future<void> logout() async {
    try {
      await ApiClient.instance.logout();
    } catch (_) {
      // Always clear the local session, including when offline.
    }
    await _storage.clearTokens();
    _clearProfile();
  }

  Future<void> changeEmail(String value) async {
    await ApiClient.instance.put('/api/Users/me/email', body: {'email': value});
    email = value;
    await _saveProfile();
  }

  Future<void> changePhone(String value) async {
    await ApiClient.instance.put(
      '/api/Users/me/phone',
      body: {'phoneNumber': value},
    );
    phoneNumber = value;
    await _saveProfile();
  }

  Future<void> changePassword(String current, String next) async {
    await ApiClient.instance.put(
      '/api/Users/me/password',
      body: {'currentPassword': current, 'newPassword': next},
    );
  }
}
