import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../services/secure_token_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  const ApiException(this.message, [this.statusCode]);
  @override
  String toString() => message;
}

class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL', defaultValue: 'http://192.168.1.5:5150',
  );
  static String _baseUrl = defaultBaseUrl;
  static String get baseUrl => _baseUrl;
  static const _config = FlutterSecureStorage();
  static const _urlKey = 'fixmycity_api_url';

  static Future<void> loadBaseUrl() async {
    _baseUrl = await _config.read(key: _urlKey) ?? defaultBaseUrl;
  }

  static Future<void> configureBaseUrl(String input) async {
    final uri = Uri.tryParse(input.trim());
    if (uri == null || !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty || uri.userInfo.isNotEmpty ||
        uri.hasQuery || uri.hasFragment) {
      throw const FormatException('Enter a valid HTTP or HTTPS server URL.');
    }
    final value = uri.toString().replaceFirst(RegExp(r'/+ = const SecureTokenStorage();

  Future<Map<String, dynamic>> get(String path,
      {Map<String, String>? query, bool authenticated = true}) =>
      _request('GET', path, query: query, authenticated: authenticated);

  Future<Map<String, dynamic>> post(String path,
      {Map<String, dynamic>? body, bool authenticated = true}) =>
      _request('POST', path, body: body, authenticated: authenticated);

  Future<Map<String, dynamic>> patch(String path,
      {Map<String, dynamic>? body}) => _request('PATCH', path, body: body);

  Future<Map<String, dynamic>> put(String path,
      {Map<String, dynamic>? body}) => _request('PUT', path, body: body);

  Future<Map<String, dynamic>> _request(String method, String path,
      {Map<String, String>? query, Map<String, dynamic>? body,
      bool authenticated = true, bool retry = true}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.openUrl(method, uri).timeout(const Duration(seconds: 20));
      request.headers.contentType = ContentType.json;
      if (authenticated) {
        final token = await _storage.readAccessToken();
        if (token == null || token.isEmpty) {
          throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
        }
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close().timeout(const Duration(seconds: 45));
      final responseText = await response.transform(utf8.decoder).join();
      final decoded = _decode(responseText);
      if (response.statusCode == 401 && authenticated && retry && await _refresh()) {
        return await _request(method, path, query: query, body: body,
            authenticated: authenticated, retry: false);
      }
      return _unwrap(decoded, response.statusCode);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException('تعذر الاتصال بالخادم. تحقق من عنوان API والشبكة.');
    } on TimeoutException {
      throw const ApiException('انتهت مهلة الاتصال بالخادم.');
    } on HandshakeException {
      throw const ApiException('تعذر التحقق من شهادة اتصال الخادم.');
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> uploadReport({
    required int organizationId, required int issueTypeId,
    required double latitude, required double longitude,
    required String description, required String imagePath,
  }) async {
    // Never retry an unconfirmed submission automatically: it could duplicate a report.
    final token = await _storage.readAccessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
    }
    final image = File(imagePath);
    if (!await image.exists()) throw const ApiException('الصورة المختارة لم تعد متاحة.');
    if (await image.length() > 5 * 1024 * 1024) {
      throw const ApiException('حجم الصورة يتجاوز 5 ميغابايت.');
    }
    final boundary = 'fixmycity-${DateTime.now().microsecondsSinceEpoch}';
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.postUrl(Uri.parse('$baseUrl/api/Reports/create'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.contentTypeHeader,
        'multipart/form-data; boundary=$boundary');
      void field(String name, String value) {
        request.add(utf8.encode('--$boundary\r\n'
          'Content-Disposition: form-data; name="$name"\r\n\r\n$value\r\n'));
      }
      field('OrganizationId', '$organizationId');
      field('IssueTypeId', '$issueTypeId');
      field('Latitude', '$latitude');
      field('Longitude', '$longitude');
      field('Description', description);
      final fileName = image.uri.pathSegments.last.replaceAll('"', '');
      request.add(utf8.encode('--$boundary\r\n'
        'Content-Disposition: form-data; name="Image"; filename="$fileName"\r\n'
        'Content-Type: image/jpeg\r\n\r\n'));
      await request.addStream(image.openRead());
      request.add(utf8.encode('\r\n--$boundary--\r\n'));
      final response = await request.close().timeout(const Duration(seconds: 90));
      final responseText = await response.transform(utf8.decoder).join();
      return _unwrap(_decode(responseText), response.statusCode);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException('تعذر الوصول إلى الخادم. تحقق من الشبكة قبل إعادة الإرسال.');
    } on TimeoutException {
      throw const ApiException('انتهت مهلة الإرسال. تحقق من بلاغاتك قبل إعادة المحاولة حتى لا يتكرر البلاغ.');
    } finally {
      client.close(force: true);
    }
  }

  Map<String, dynamic> _decode(String source) {
    if (source.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(source);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      throw const ApiException('استجابة غير صالحة من الخادم.');
    }
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic> response, int status) {
    if (status < 200 || status >= 300 || response['isSuccessed'] == false) {
      final errors = response['errors'];
      final messages = <String>[];
      if (errors is List) {
        for (final error in errors) {
          if (error is Map && error['message'] != null) {
            messages.add(error['message'].toString());
          }
        }
      }
      throw ApiException(messages.isNotEmpty ? messages.join('\n')
        : 'تعذر إتمام الطلب (HTTP $status).', status);
    }
    return response;
  }

  Future<bool> _refresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final result = await post('/api/Auth/refresh',
          body: {'refreshToken': refreshToken}, authenticated: false);
      final data = result['data'];
      if (data is! Map) return false;
      final access = data['accessToken']?.toString();
      final refresh = data['refreshToken']?.toString();
      if (access == null || access.isEmpty || refresh == null || refresh.isEmpty) return false;
      await _storage.saveAccessToken(access);
      await _storage.saveRefreshToken(refresh);
      return true;
    } catch (_) {
      return false;
    }
  }
}
), '');
    if (value != _baseUrl) {
      await const SecureTokenStorage().clearTokens();
    }
    await _config.write(key: _urlKey, value: value);
    _baseUrl = value;
  }

  final SecureTokenStorage _storage = const SecureTokenStorage();

  Future<Map<String, dynamic>> get(String path,
      {Map<String, String>? query, bool authenticated = true}) =>
      _request('GET', path, query: query, authenticated: authenticated);

  Future<Map<String, dynamic>> post(String path,
      {Map<String, dynamic>? body, bool authenticated = true}) =>
      _request('POST', path, body: body, authenticated: authenticated);

  Future<Map<String, dynamic>> put(String path,
      {Map<String, dynamic>? body}) => _request('PUT', path, body: body);

  Future<Map<String, dynamic>> _request(String method, String path,
      {Map<String, String>? query, Map<String, dynamic>? body,
      bool authenticated = true, bool retry = true}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.openUrl(method, uri).timeout(const Duration(seconds: 20));
      request.headers.contentType = ContentType.json;
      if (authenticated) {
        final token = await _storage.readAccessToken();
        if (token == null || token.isEmpty) {
          throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
        }
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close().timeout(const Duration(seconds: 45));
      final responseText = await response.transform(utf8.decoder).join();
      final decoded = _decode(responseText);
      if (response.statusCode == 401 && authenticated && retry && await _refresh()) {
        return await _request(method, path, query: query, body: body,
            authenticated: authenticated, retry: false);
      }
      return _unwrap(decoded, response.statusCode);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException('تعذر الاتصال بالخادم. تحقق من عنوان API والشبكة.');
    } on TimeoutException {
      throw const ApiException('انتهت مهلة الاتصال بالخادم.');
    } on HandshakeException {
      throw const ApiException('تعذر التحقق من شهادة اتصال الخادم.');
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> uploadReport({
    required int organizationId, required int issueTypeId,
    required double latitude, required double longitude,
    required String description, required String imagePath,
  }) async {
    // Never retry an unconfirmed submission automatically: it could duplicate a report.
    final token = await _storage.readAccessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
    }
    final image = File(imagePath);
    if (!await image.exists()) throw const ApiException('الصورة المختارة لم تعد متاحة.');
    if (await image.length() > 5 * 1024 * 1024) {
      throw const ApiException('حجم الصورة يتجاوز 5 ميغابايت.');
    }
    final boundary = 'fixmycity-${DateTime.now().microsecondsSinceEpoch}';
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.postUrl(Uri.parse('$baseUrl/api/Reports/create'));
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(HttpHeaders.contentTypeHeader,
        'multipart/form-data; boundary=$boundary');
      void field(String name, String value) {
        request.add(utf8.encode('--$boundary\r\n'
          'Content-Disposition: form-data; name="$name"\r\n\r\n$value\r\n'));
      }
      field('OrganizationId', '$organizationId');
      field('IssueTypeId', '$issueTypeId');
      field('Latitude', '$latitude');
      field('Longitude', '$longitude');
      field('Description', description);
      final fileName = image.uri.pathSegments.last.replaceAll('"', '');
      request.add(utf8.encode('--$boundary\r\n'
        'Content-Disposition: form-data; name="Image"; filename="$fileName"\r\n'
        'Content-Type: image/jpeg\r\n\r\n'));
      await request.addStream(image.openRead());
      request.add(utf8.encode('\r\n--$boundary--\r\n'));
      final response = await request.close().timeout(const Duration(seconds: 90));
      final responseText = await response.transform(utf8.decoder).join();
      return _unwrap(_decode(responseText), response.statusCode);
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException('تعذر الوصول إلى الخادم. تحقق من الشبكة قبل إعادة الإرسال.');
    } on TimeoutException {
      throw const ApiException('انتهت مهلة الإرسال. تحقق من بلاغاتك قبل إعادة المحاولة حتى لا يتكرر البلاغ.');
    } finally {
      client.close(force: true);
    }
  }

  Map<String, dynamic> _decode(String source) {
    if (source.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(source);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      throw const ApiException('استجابة غير صالحة من الخادم.');
    }
  }

  Map<String, dynamic> _unwrap(Map<String, dynamic> response, int status) {
    if (status < 200 || status >= 300 || response['isSuccessed'] == false) {
      final errors = response['errors'];
      final messages = <String>[];
      if (errors is List) {
        for (final error in errors) {
          if (error is Map && error['message'] != null) {
            messages.add(error['message'].toString());
          }
        }
      }
      throw ApiException(messages.isNotEmpty ? messages.join('\n')
        : 'تعذر إتمام الطلب (HTTP $status).', status);
    }
    return response;
  }

  Future<bool> _refresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final result = await post('/api/Auth/refresh',
          body: {'refreshToken': refreshToken}, authenticated: false);
      final data = result['data'];
      if (data is! Map) return false;
      final access = data['accessToken']?.toString();
      final refresh = data['refreshToken']?.toString();
      if (access == null || access.isEmpty || refresh == null || refresh.isEmpty) return false;
      await _storage.saveAccessToken(access);
      await _storage.saveRefreshToken(refresh);
      return true;
    } catch (_) {
      return false;
    }
  }
}
