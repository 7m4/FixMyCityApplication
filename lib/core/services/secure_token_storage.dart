// تخزين رموز الجلسة وبياناتها وحالة إكمال الترحيب بشكل آمن.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureTokenStorage {
  const SecureTokenStorage();

  static const _storage = FlutterSecureStorage();
  static const _accessKey = 'fixmycity_access_token';
  static const _refreshKey = 'fixmycity_refresh_token';
  static const _profileKey = 'fixmycity_user_profile';
  static const _onboardingKey = 'fixmycity_onboarding_completed';

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _accessKey, value: token);

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _refreshKey, value: token);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> saveUserProfile(String json) =>
      _storage.write(key: _profileKey, value: json);

  Future<String?> readUserProfile() => _storage.read(key: _profileKey);

  Future<void> saveOnboardingCompleted() =>
      _storage.write(key: _onboardingKey, value: 'true');

  Future<bool> hasSeenOnboarding() async =>
      await _storage.read(key: _onboardingKey) == 'true';

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
    await _storage.delete(key: _profileKey);
  }
}
