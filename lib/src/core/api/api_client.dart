import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_exception.dart';

typedef TokenReader = Future<String?> Function();
typedef TokenClearer = Future<void> Function();

/// Satu pintu HTTP untuk semua repository mobile.
class ApiClient {
  ApiClient({
    required String baseUrl,
    required TokenReader readToken,
    TokenClearer? clearToken,
    Dio? dio,
  }) :
       // ignore: prefer_initializing_formals
       _readToken = readToken,
       // ignore: prefer_initializing_formals
       _clearToken = clearToken,
       _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = baseUrl
      ..connectTimeout = const Duration(seconds: 10)
      ..receiveTimeout = const Duration(seconds: 20)
      ..contentType = Headers.jsonContentType
      ..headers['Accept'] = 'application/json';

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) {
          if (kDebugMode) {
            // Hanya method/path/status: header Authorization dan body auth jangan dicetak.
            debugPrint(
              '[api] ${error.requestOptions.method} ${error.requestOptions.path} '
              '-> ${error.response?.statusCode ?? error.type.name}',
            );
          }
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final TokenReader _readToken;
  final TokenClearer? _clearToken;

  Future<Map<String, dynamic>> getJson(String path) =>
      _send(() => _dio.get<dynamic>(path));

  /// Endpoint list (mis. `/modules`) mengembalikan array JSON langsung.
  Future<List<dynamic>> getList(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get<dynamic>(path, queryParameters: query);
      final data = response.data;
      return data is List ? data : const [];
    } on DioException catch (error) {
      throw await _mapError(error);
    }
  }

  Future<Map<String, dynamic>> postJson(
    String path, [
    Map<String, dynamic>? body,
  ]) => _send(() => _dio.post<dynamic>(path, data: body));

  Future<Map<String, dynamic>> patchJson(
    String path, [
    Map<String, dynamic>? body,
  ]) => _send(() => _dio.patch<dynamic>(path, data: body));

  Future<Map<String, dynamic>> deleteJson(String path) =>
      _send(() => _dio.delete<dynamic>(path));

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final response = await request();
      final data = response.data;
      return data is Map
          ? Map<String, dynamic>.from(data)
          : <String, dynamic>{};
    } on DioException catch (error) {
      throw await _mapError(error);
    }
  }

  Future<ApiException> _mapError(DioException error) async {
    final status = error.response?.statusCode;
    final body = error.response?.data;
    final serverMessage = body is Map ? body['message'] as String? : null;
    String messageOr(String fallback) =>
        (serverMessage != null && serverMessage.isNotEmpty)
        ? serverMessage
        : fallback;

    if (status == 401) {
      await _clearToken?.call();
      return const ApiException(
        'Sesi berakhir. Silakan login lagi.',
        sessionExpired: true,
        statusCode: 401,
      );
    }

    if (status == 422) {
      final fields = <String, String>{};
      final raw = body is Map ? body['errors'] : null;
      if (raw is Map) {
        for (final entry in raw.entries) {
          final value = entry.value;
          if (value is List && value.isNotEmpty) {
            fields['${entry.key}'] = '${value.first}';
          } else if (value != null) {
            fields['${entry.key}'] = '$value';
          }
        }
      }
      return ApiException(
        messageOr('Data belum valid.'),
        fieldErrors: fields,
        statusCode: 422,
      );
    }

    if (status == null || status >= 500) {
      return ApiException(
        'Server tidak bisa dihubungi. Coba lagi.',
        offline: true,
        statusCode: status,
      );
    }

    return ApiException(
      messageOr('Permintaan gagal ($status).'),
      statusCode: status,
    );
  }
}
