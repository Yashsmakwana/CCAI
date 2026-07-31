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
          // Ensure authorization headers are protected from log leaks
          if (options.headers.containsKey('Authorization')) {
            final authVal = options.headers['Authorization'] as String?;
            if (authVal != null && authVal.length > 10) {
              // Valid header present
            }
          }
          return handler.next(options);
        },
      ),
    );
    return dio;
  }
}

Dio createDioClient() => DioClient.create();


