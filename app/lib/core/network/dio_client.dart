import 'package:dio/dio.dart';

/// @repograph
/// version: 1
/// node: DioClient
/// type: client
/// tags:
///   - network
/// @end
class DioClient {
  static Dio create() {
    return Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
  }
}

Dio createDioClient() => DioClient.create();
