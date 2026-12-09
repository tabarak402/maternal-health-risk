import 'package:dio/dio.dart';

import 'config.dart';
import 'token_storage.dart';

/// Error shown to the user. `message` comes from the API's `detail` field
/// when there is one.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;

  static ApiException from(Object error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final response = error.response;
      if (response == null) {
        return const ApiException(
          'Cannot reach the server. Is the API running?',
        );
      }
      final data = response.data;
      String message = 'Request failed (${response.statusCode})';
      if (data is Map && data['detail'] != null) {
        final detail = data['detail'];
        if (detail is String) {
          message = detail;
        } else if (detail is List && detail.isNotEmpty) {
          final first = detail.first;
          message = first is Map && first['msg'] != null
              ? (first['msg'] as String).replaceFirst('Value error, ', '')
              : detail.toString();
        }
      }
      return ApiException(message, statusCode: response.statusCode);
    }
    return ApiException(error.toString());
  }
}

/// Thin wrapper around Dio that adds the bearer token and maps errors.
class ApiClient {
  ApiClient(this._store, {Dio? dio, void Function()? onUnauthorized})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 30),
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _store.readToken();
          if (token != null) options.headers['Authorization'] = 'Bearer $token';
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) onUnauthorized?.call();
          handler.next(error);
        },
      ),
    );
  }

  final Dio _dio;
  final SecureStore _store;

  Future<T> _wrap<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
  }) => _wrap(
    () async => (await _dio.get<Map<String, dynamic>>(
      path,
      queryParameters: query,
    )).data!,
  );

  Future<Map<String, dynamic>> post(String path, Object? body) => _wrap(
    () async => (await _dio.post<Map<String, dynamic>>(path, data: body)).data!,
  );

  Future<Map<String, dynamic>> put(String path, Object? body) => _wrap(
    () async => (await _dio.put<Map<String, dynamic>>(path, data: body)).data!,
  );

  Future<void> delete(String path) => _wrap(() => _dio.delete<void>(path));

  Future<List<int>> getBytes(String path, {Map<String, dynamic>? query}) =>
      _wrap(
        () async => (await _dio.get<List<int>>(
          path,
          queryParameters: query,
          options: Options(responseType: ResponseType.bytes),
        )).data!,
      );

  Future<Map<String, dynamic>> upload(
    String path,
    List<int> bytes,
    String filename,
  ) => _wrap(
    () async => (await _dio.post<Map<String, dynamic>>(
      path,
      data: FormData.fromMap({
        'file': MultipartFile.fromBytes(bytes, filename: filename),
      }),
    )).data!,
  );
}
