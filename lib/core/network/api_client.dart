// عميل HTTP موحد: Base URL وJWT وJSON ورفع الصور ومعالجة أخطاء الخادم.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:fix_my_city_application/core/services/secure_token_storage.dart';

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
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.5:5150',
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
    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException('Enter a valid HTTP or HTTPS server URL.');
    }
    final value = uri.toString().replaceFirst(RegExp(r'/+$'), '');
    if (value != _baseUrl) {
      await const SecureTokenStorage().clearTokens();
    }
    await _config.write(key: _urlKey, value: value);
    _baseUrl = value;
  }

  final SecureTokenStorage _storage = const SecureTokenStorage();

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = true,
  }) => _request('GET', path, query: query, authenticated: authenticated);

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
    bool retry = true,
  }) => _request('POST', path, body: body, authenticated: authenticated, retry: retry);

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) => _request('PATCH', path, body: body);

  Future<Map<String, dynamic>> delete(String path) => _request('DELETE', path);

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) =>
      _request('PUT', path, body: body);

  // جميع طلبات JSON تمر هنا: نكوّن الرابط ونضيف JWT ثم نفك استجابة الخادم.
  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool authenticated = true,
    bool retry = true,
  }) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client
          .openUrl(method, uri)
          .timeout(const Duration(seconds: 20));
      request.followRedirects = false;
      request.headers.contentType = ContentType.json;
      String? token;
      if (authenticated) {
        token = await _storage.readAccessToken();
        if (token == null || token.isEmpty) {
          throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
        }
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      }
      if (body != null) request.add(utf8.encode(jsonEncode(body)));
      final response = await request.close().timeout(
        const Duration(seconds: 45),
      );
      final responseText = await response.transform(utf8.decoder).join();
      if (response.statusCode == 401 &&
          authenticated &&
          retry &&
          await _refreshAfterUnauthorized(token)) {
        return await _request(
          method,
          path,
          query: query,
          body: body,
          authenticated: authenticated,
          retry: false,
        );
      }
      return _unwrap(
        _decode(responseText, response.statusCode),
        response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'تعذر الاتصال بالخادم. تحقق من عنوان API والشبكة.',
      );
    } on TimeoutException {
      throw const ApiException('انتهت مهلة الاتصال بالخادم.');
    } on HandshakeException {
      throw const ApiException('تعذر التحقق من شهادة اتصال الخادم.');
    } finally {
      client.close(force: true);
    }
  }

  /// Downloads a protected attachment as bytes, not as a JSON response.
  Future<Uint8List> getImage(String path, {bool retry = true}) async {
    final token = await _storage.readAccessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
    }
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(Uri.parse('$baseUrl$path'));
      request.followRedirects = false;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      final response = await request.close().timeout(const Duration(seconds: 45));
      if (response.statusCode == 401 && retry) {
        await response.drain<void>();
        if (await _refreshAfterUnauthorized(token)) {
          return await getImage(path, retry: false);
        }
        throw const ApiException('انتهت الجلسة. يرجى تسجيل الدخول.', 401);
      }
      if (response.statusCode != 200) {
        final raw = await response.transform(utf8.decoder).join();
        _unwrap(_decode(raw, response.statusCode), response.statusCode);
        throw ApiException('تعذر تحميل الصورة.', response.statusCode);
      }
      if (response.headers.contentType?.primaryType != 'image') {
        throw const ApiException('استجابة الصورة غير صالحة.');
      }
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response.timeout(const Duration(seconds: 45))) {
        bytes.add(chunk);
        if (bytes.length > 15 * 1024 * 1024) {
          throw const ApiException('حجم الصورة أكبر من الحد المسموح.');
        }
      }
      return bytes.takeBytes();
    } on SocketException {
      throw const ApiException('تعذر الاتصال بالخادم.');
    } on TimeoutException {
      throw const ApiException('انتهت مهلة تحميل الصورة.');
    } finally {
      client.close(force: true);
    }
  }

  /// Revoke the currently stored refresh token using authenticated logout.
  Future<void> logout() async {
    final token = await _storage.readAccessToken();
    final refresh = await _storage.readRefreshToken();
    if (refresh == null || refresh.isEmpty) return;
    try {
      await post('/api/Auth/logout', body: {'refreshToken': refresh}, retry: false);
    } on ApiException catch (error) {
      if (error.statusCode != 401 || !await _refreshAfterUnauthorized(token)) rethrow;
      // Refresh rotates the refresh token; revoke the new token, not the old one.
      final current = await _storage.readRefreshToken();
      if (current != null && current.isNotEmpty) {
        await post('/api/Auth/logout', body: {'refreshToken': current}, retry: false);
      }
    }
  }

  Future<bool>? _refreshInFlight;

  // عند انتهاء Access Token نحاول تجديده، ثم إعادة الطلب مرة واحدة.
  Future<bool> _refreshAfterUnauthorized(String? failedToken) async {
    final current = await _storage.readAccessToken();
    final pending = _refreshInFlight;
    if (pending != null) return pending;
    if (current != null && current.isNotEmpty && current != failedToken) return true;
    final future = _refresh();
    _refreshInFlight = future;
    try {
      return await future;
    } finally {
      if (identical(_refreshInFlight, future)) _refreshInFlight = null;
    }
  }

  // رفع البلاغ يختلف عن JSON: نرسل الحقول مع محتوى الملف في طلب Multipart.
  Future<Map<String, dynamic>> uploadReport({
    required int organizationId,
    required int issueTypeId,
    required double latitude,
    required double longitude,
    required String description,
    required String imagePath,
    bool retry = true,
  }) async {
    // Never retry an unconfirmed submission automatically: it could duplicate a report.
    final token = await _storage.readAccessToken();
    if (token == null || token.isEmpty) {
      throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
    }
    final image = File(imagePath);
    if (!await image.exists()) {
      throw const ApiException('الصورة المختارة لم تعد متاحة.');
    }
    if (await image.length() > 5 * 1024 * 1024) {
      throw const ApiException('حجم الصورة يتجاوز 5 ميغابايت.');
    }
    final boundary = 'fixmycity-${DateTime.now().microsecondsSinceEpoch}';
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.postUrl(
        Uri.parse('$baseUrl/api/Reports/create'),
      );
      request.followRedirects = false;
      request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $token');
      request.headers.set(
        HttpHeaders.contentTypeHeader,
        'multipart/form-data; boundary=$boundary',
      );
      void field(String name, String value) {
        request.add(
          utf8.encode(
            '--$boundary\r\n'
            'Content-Disposition: form-data; name="$name"\r\n\r\n$value\r\n',
          ),
        );
      }

      field('OrganizationId', '$organizationId');
      field('IssueTypeId', '$issueTypeId');
      field('Latitude', '$latitude');
      field('Longitude', '$longitude');
      field('Description', description);
      final fileName = image.uri.pathSegments.last.replaceAll('"', '');
      request.add(
        utf8.encode(
          '--$boundary\r\n'
          'Content-Disposition: form-data; name="Image"; filename="$fileName"\r\n'
          'Content-Type: image/jpeg\r\n\r\n',
        ),
      );
      await request.addStream(image.openRead());
      request.add(utf8.encode('\r\n--$boundary--\r\n'));
      final response = await request.close().timeout(
        const Duration(seconds: 90),
      );
      final responseText = await response.transform(utf8.decoder).join();
      if (response.statusCode == 401 && retry && await _refreshAfterUnauthorized(token)) {
        return await uploadReport(organizationId: organizationId, issueTypeId: issueTypeId,
          latitude: latitude, longitude: longitude, description: description,
          imagePath: imagePath, retry: false);
      }
      return _unwrap(
        _decode(responseText, response.statusCode),
        response.statusCode,
      );
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'تعذر الوصول إلى الخادم. تحقق من الشبكة قبل إعادة الإرسال.',
      );
    } on TimeoutException {
      throw const ApiException(
        'انتهت مهلة الإرسال. تحقق من بلاغاتك قبل إعادة المحاولة حتى لا يتكرر البلاغ.',
      );
    } finally {
      client.close(force: true);
    }
  }

  // تحويل النص إلى Map؛ إذا كانت الاستجابة غير صالحة نرجع خطأ مفهوماً.
  Map<String, dynamic> _decode(String source, int status) {
    if (source.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(source);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      if (status < 200 || status >= 300) return {};
      throw ApiException('استجابة غير صالحة من الخادم.', status);
    }
  }

  // تفسير الاستجابة العامة من .NET وتحويل الأخطاء إلى ApiException.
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
      if (errors is Map) {
        for (final fieldErrors in errors.values) {
          if (fieldErrors is List) {
            messages.addAll(fieldErrors.whereType<String>());
          }
        }
      }
      throw ApiException(
        messages.isNotEmpty
            ? messages.join('\n')
            : 'تعذر إتمام الطلب (HTTP $status).',
        status,
      );
    }
    return response;
  }

  Future<bool> _refresh() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;
    try {
      final result = await post(
        '/api/Auth/refresh',
        body: {'refreshToken': refreshToken},
        authenticated: false,
      );
      final data = result['data'];
      if (data is! Map) return false;
      final access = data['accessToken']?.toString();
      final refresh = data['refreshToken']?.toString();
      if (access == null ||
          access.isEmpty ||
          refresh == null ||
          refresh.isEmpty) {
        return false;
      }
      // Do not restore tokens if the session was cleared or changed meanwhile.
      if (await _storage.readRefreshToken() != refreshToken) return false;
      await _storage.saveRefreshToken(refresh);
      await _storage.saveAccessToken(access);
      return true;
    } catch (_) {
      return false;
    }
  }
}
