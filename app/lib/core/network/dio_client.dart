import 'package:dio/dio.dart';

class DioClient {
  static Dio create() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Sanitize auth headers before any logging — real request is untouched.
          if (options.extra['_logged'] != true &&
              options.headers.containsKey('Authorization')) {
            final sanitized = Map<String, dynamic>.from(options.headers);
            sanitized['Authorization'] = 'Bearer ***REDACTED***';
            options.extra['_sanitizedHeaders'] = sanitized;
          }
          return handler.next(options);
        },
      ),
    );
    return dio;
  }
}

Dio createDioClient() => DioClient.create();


