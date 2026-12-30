import 'package:dio/dio.dart';

/// A readable error returned by the API.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

/// Keeps Dio's request context while showing the API message to the UI.
class ApiDioException extends DioException {
  ApiDioException({
    required RequestOptions requestOptions,
    required this.apiException,
    Response? response,
    DioExceptionType type = DioExceptionType.unknown,
  }) : super(
         requestOptions: requestOptions,
         response: response,
         error: apiException,
         message: apiException.message,
         type: type,
       );

  final ApiException apiException;

  @override
  String toString() => apiException.message;
}
