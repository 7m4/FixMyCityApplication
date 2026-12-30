import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fix_my_city_application/core/services/secure_token_storage.dart';
import 'api_exception.dart';


class ApiClient {
  ApiClient._() : dio = Dio(_options) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: _addAccessToken,
        onResponse: _checkResponse,
        onError: _handleError,
      ),
    );
  }

  static final ApiClient instance = ApiClient._();

  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.5:5150',
  );

  static String _baseUrl = defaultBaseUrl;
  static String get baseUrl => _baseUrl;

  static const _config = FlutterSecureStorage();
  static const _urlKey = 'fixmycity_api_url';

  static final _options = BaseOptions(
    baseUrl: defaultBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 45),
    sendTimeout: const Duration(seconds: 90),
    followRedirects: false,
  );

  final Dio dio;
  final _storage = const SecureTokenStorage();
  Future<bool>? _refreshInFlight;

  static Future<void> loadBaseUrl() async {
    _baseUrl = await _config.read(key: _urlKey) ?? defaultBaseUrl;
    instance.dio.options.baseUrl = _baseUrl;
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
    instance.dio.options.baseUrl = value;
  }

  Future<void> _addAccessToken(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (options.extra['skipAuth'] == true) {
      handler.next(options);
      return;
    }

    final token = await _storage.readAccessToken();
    if (token == null || token.isEmpty) {
      handler.reject(
        ApiDioException(
          requestOptions: options,
          apiException: const ApiException('يرجى تسجيل الدخول أولاً.', 401),
        ),
      );
      return;
    }

    options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  void _checkResponse(
    Response response,
    ResponseInterceptorHandler handler,
  ) {
    final data = response.data;
    if (data is Map && data['isSuccessed'] == false) {
      final error = _apiException(data, response.statusCode);
      handler.reject(
        ApiDioException(
          requestOptions: response.requestOptions,
          response: response,
          apiException: error,
          type: DioExceptionType.badResponse,
        ),
      );
      return;
    }

    handler.next(response);
  }

  Future<void> _handleError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final request = error.requestOptions;
    final canRefresh = error.response?.statusCode == 401 &&
        request.extra['skipRefresh'] != true &&
        request.extra['retried'] != true &&
        request.extra['skipAuth'] != true;

    if (canRefresh) {
      final failedToken = request.headers['Authorization']
          ?.toString()
          .replaceFirst('Bearer ', '');

      if (await _refreshAfterUnauthorized(failedToken)) {
        final token = await _storage.readAccessToken();
        if (token != null && token.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $token';
          request.extra['retried'] = true;

          final retryBody = request.extra['retryBody'];
          final data = retryBody is Future<FormData> Function()
              ? await retryBody()
              : request.data;

          if (data is FormData) {
            request.headers[Headers.contentTypeHeader] =
                'multipart/form-data; boundary=${data.boundary}';
          }

          try {
            final response = await dio.fetch(request.copyWith(data: data));
            final body = response.data;

            if (body is Map && body['isSuccessed'] == false) {
              final exception = _apiException(body, response.statusCode);
              handler.reject(
                ApiDioException(
                  requestOptions: response.requestOptions,
                  response: response,
                  apiException: exception,
                  type: DioExceptionType.badResponse,
                ),
              );
              return;
            }

            handler.resolve(response);
            return;
          } on DioException catch (retryError) {
            handler.reject(_withApiException(retryError));
            return;
          }
        }
      }
    }

    handler.reject(_withApiException(error));
  }

  DioException _withApiException(DioException error) {
    if (error is ApiDioException) return error;

    final exception = error.error is ApiException
        ? error.error as ApiException
        : error.response == null
            ? const ApiException('تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.')
            : _apiException(error.response!.data, error.response!.statusCode);

    return ApiDioException(
      requestOptions: error.requestOptions,
      response: error.response,
      apiException: exception,
      type: error.type,
    );
  }

  ApiException _apiException(dynamic data, int? statusCode) {
    final messages = <String>[];

    if (data is Map) {
      final errors = data['errors'];

      if (errors is List) {
        for (final error in errors) {
          if (error is Map && error['message'] != null) {
            messages.add(error['message'].toString());
          } else if (error != null) {
            messages.add(error.toString());
          }
        }
      }

      if (errors is Map) {
        for (final value in errors.values) {
          if (value is List) {
            messages.addAll(value.map((item) => item.toString()));
          } else if (value != null) {
            messages.add(value.toString());
          }
        }
      }

      final message = data['message'] ?? data['title'];
      if (messages.isEmpty && message != null) {
        messages.add(message.toString());
      }
    }

    return ApiException(
      messages.isEmpty
          ? 'تعذر إتمام الطلب${statusCode == null ? '.' : ' (HTTP $statusCode).'}'
          : messages.join('\n'),
      statusCode,
    );
  }

  Future<bool> _refreshAfterUnauthorized(String? failedToken) async {
    final currentToken = await _storage.readAccessToken();

    if (currentToken != null &&
        currentToken.isNotEmpty &&
        currentToken != failedToken) {
      return true;
    }

    if (_refreshInFlight != null) return _refreshInFlight!;

    final refresh = _refreshToken();
    _refreshInFlight = refresh;

    try {
      return await refresh;
    } finally {
      _refreshInFlight = null;
    }
  }

  Future<bool> _refreshToken() async {
    final refreshToken = await _storage.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return false;

    final server = baseUrl;

    try {
      final response = await dio.post(
        '/api/Auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(extra: {'skipAuth': true, 'skipRefresh': true}),
      );

      final body = response.data;
      final data = body is Map ? body['data'] : null;
      if (data is! Map) return false;

      final access = data['accessToken']?.toString();
      final refresh = data['refreshToken']?.toString();

      if (access == null ||
          access.isEmpty ||
          refresh == null ||
          refresh.isEmpty ||
          server != baseUrl ||
          await _storage.readRefreshToken() != refreshToken) {
        return false;
      }

      await _storage.saveAccessToken(access);
      await _storage.saveRefreshToken(refresh);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> refreshSession() async {
    final currentToken = await _storage.readAccessToken();
    return _refreshAfterUnauthorized(currentToken);
  }
}
