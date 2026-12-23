// تخزين Access Token وRefresh Token بشكل آمن بعيداً عن ملفات الواجهات.
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Storage reserved for access and refresh tokens once API authentication exists.
/// Do not store a placeholder/demo token here.
class SecureTokenStorage {
  const SecureTokenStorage();

  static const _storage = FlutterSecureStorage();
  static const _accessKey = 'fixmycity_access_token';
  static const _refreshKey = 'fixmycity_refresh_token';

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: _accessKey, value: token);

  Future<String?> readAccessToken() => _storage.read(key: _accessKey);

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: _refreshKey, value: token);

  Future<String?> readRefreshToken() => _storage.read(key: _refreshKey);

  Future<void> clearTokens() async {
    await _storage.delete(key: _accessKey);
    await _storage.delete(key: _refreshKey);
  }
}
