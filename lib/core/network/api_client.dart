import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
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

  final _storage = const SecureTokenStorage();

  final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 45),
      sendTimeout: const Duration(seconds: 90),
      followRedirects: false,
    ),
  );

  Future<bool>? _refreshInFlight;

  // ==================== Server Configuration ====================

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
      throw const FormatException('عنوان الخادم غير صالح.');
    }

    final value = uri.toString().replaceFirst(RegExp(r'/+$'), '');

    if (value != _baseUrl) {
      await const SecureTokenStorage().clearTokens();
    }

    await _config.write(key: _urlKey, value: value);
    _baseUrl = value;
  }

  // ==================== HTTP Methods ====================

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = true,
  }) {
    return _request('GET', path, query: query, authenticated: authenticated);
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? body,
    bool authenticated = true,
    bool retry = true,
  }) {
    return _request(
      'POST',
      path,
      body: body,
      authenticated: authenticated,
      retry: retry,
    );
  }

  Future<Map<String, dynamic>> put(String path, {Map<String, dynamic>? body}) {
    return _request('PUT', path, body: body);
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? body,
  }) {
    return _request('PATCH', path, body: body);
  }

  Future<Map<String, dynamic>> delete(String path) {
    return _request('DELETE', path);
  }

  // ==================== Main Request ====================

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, String>? query,
    Object? body,
    bool authenticated = true,
    bool retry = true,
  }) async {
    final response = await _send(
      method,
      path,
      query: query,
      createBody: () async => body,
      authenticated: authenticated,
      retry: retry,
    );
    return _readResponse(response);
  }

  // جميع الطلبات تمر من هنا.
  Future<Response<dynamic>> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Future<Object?> Function()? createBody,
    bool authenticated = true,
    bool retry = true,
    ResponseType responseType = ResponseType.json,
  }) async {
    final server = baseUrl;
    final token = authenticated ? await _storage.readAccessToken() : null;

    if (authenticated && (token == null || token.isEmpty)) {
      throw const ApiException('يرجى تسجيل الدخول أولاً.', 401);
    }

    try {
      return await _dio.request(
        '$server$path',
        data: await createBody?.call(),
        queryParameters: query,
        options: Options(
          method: method,
          responseType: responseType,
          headers: {if (authenticated) 'Authorization': 'Bearer $token'},
        ),
      );
    } on DioException catch (error) {
      // تجديد التوكن وإعادة الطلب مرة واحدة فقط.
      if (error.response?.statusCode == 401 &&
          authenticated &&
          retry &&
          server == baseUrl &&
          await _refreshAfterUnauthorized(token) &&
          server == baseUrl) {
        return _send(
          method,
          path,
          query: query,
          createBody: createBody,
          authenticated: authenticated,
          retry: false,
          responseType: responseType,
        );
      }

      if (error.response != null) {
        _readResponse(error.response!);
      }

      throw ApiException(
        'تعذر إتمام الطلب. تحقق من الاتصال بالخادم.',
        error.response?.statusCode,
      );
    }
  }

  // ==================== Upload Report ====================

  Future<Map<String, dynamic>> uploadReport({
    required int organizationId,
    required int issueTypeId,
    required double latitude,
    required double longitude,
    required String description,
    required String imagePath,
    bool retry = true,
  }) async {
    final image = File(imagePath);

    if (!await image.exists()) {
      throw const ApiException('الصورة غير موجودة.');
    }

    if (await image.length() > 5 * 1024 * 1024) {
      throw const ApiException('حجم الصورة يتجاوز 5 ميغابايت.');
    }

    final response = await _send(
      'POST',
      '/api/Reports/create',
      retry: retry,
      createBody: () async => FormData.fromMap({
        'OrganizationId': organizationId,
        'IssueTypeId': issueTypeId,
        'Latitude': latitude,
        'Longitude': longitude,
        'Description': description,
        'Image': await MultipartFile.fromFile(imagePath),
      }),
    );

    return _readResponse(response);
  }

  // ==================== Download Image ====================

  Future<Uint8List> getImage(String path, {bool retry = true}) async {
    final response = await _send(
      'GET',
      path,
      retry: retry,
      responseType: ResponseType.bytes,
    );

    final contentType = response.headers.value('content-type') ?? '';

    if (response.statusCode != 200 || !contentType.startsWith('image/')) {
      throw const ApiException('استجابة الصورة غير صالحة.');
    }

    final bytes = Uint8List.fromList(response.data as List<int>);

    if (bytes.length > 15 * 1024 * 1024) {
      throw const ApiException('حجم الصورة أكبر من الحد المسموح.');
    }

    return bytes;
  }

  // ==================== Refresh Token ====================

  Future<bool> _refreshAfterUnauthorized(String? failedToken) async {
    final current = await _storage.readAccessToken();

    if (_refreshInFlight != null) {
      return _refreshInFlight!;
    }

    if (current != null && current.isNotEmpty && current != failedToken) {
      return true;
    }

    final future = _refreshToken();
    _refreshInFlight = future;

    try {
      return await future;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.readRefreshToken();

    if (refreshToken == null || refreshToken.isEmpty) {
      return false;
    }

    final server = baseUrl;

    try {
      final response = await post(
        '/api/Auth/refresh',
        body: {'refreshToken': refreshToken},
        authenticated: false,
        retry: false,
      );

      final data = response['data'];

      if (data is! Map) return false;

      final access = data['accessToken']?.toString();
      final refresh = data['refreshToken']?.toString();

      if (access == null ||
          access.isEmpty ||
          refresh == null ||
          refresh.isEmpty) {
        return false;
      }

      if (server != baseUrl ||
          await _storage.readRefreshToken() != refreshToken) {
        return false;
      }

      await _storage.saveRefreshToken(refresh);
      await _storage.saveAccessToken(access);

      return true;
    } catch (_) {
      return false;
    }
  }

  // تجديد الجلسة عند بدء التطبيق إذا انتهت صلاحية Access Token.
  Future<bool> refreshSession() async {
    final currentToken = await _storage.readAccessToken();
    return _refreshAfterUnauthorized(currentToken);
  }

  // ==================== Logout ====================

  Future<void> logout() async {
    final token = await _storage.readAccessToken();
    final refresh = await _storage.readRefreshToken();

    if (refresh == null || refresh.isEmpty) return;

    try {
      await post(
        '/api/Auth/logout',
        body: {'refreshToken': refresh},
        retry: false,
      );
    } on ApiException catch (error) {
      if (error.statusCode != 401 || !await _refreshAfterUnauthorized(token)) {
        rethrow;
      }

      final current = await _storage.readRefreshToken();

      if (current != null && current.isNotEmpty) {
        await post(
          '/api/Auth/logout',
          body: {'refreshToken': current},
          retry: false,
        );
      }
    }
  }

  // ==================== Response Handling ====================

  Map<String, dynamic> _readResponse(Response response) {
    final status = response.statusCode ?? 0;

    final data = response.data is Map
        ? Map<String, dynamic>.from(response.data)
        : <String, dynamic>{};

    if (status >= 200 && status < 300 && data['isSuccessed'] != false) {
      return data;
    }

    final messages = <String>[];
    final errors = data['errors'];

    if (errors is List) {
      for (final error in errors) {
        if (error is Map && error['message'] != null) {
          messages.add(error['message'].toString());
        }
      }
    }

    if (errors is Map) {
      for (final value in errors.values) {
        if (value is List) {
          messages.addAll(value.whereType<String>());
        }
      }
    }

    throw ApiException(
      messages.isEmpty
          ? 'تعذر إتمام الطلب (HTTP $status).'
          : messages.join('\n'),
      status,
    );
  }
}
