/// Dio configuration shared by every Go2RTC request.
///
/// Each account gets its own Dio instance with its own base URL and Basic Auth
/// header. Credentials are never cached in plain SharedPreferences and never
/// placed in a URL.
library;

import 'package:dio/dio.dart';

class DioGet {
  static const Duration timeout = Duration(seconds: 10);

  static Dio dioRequest(String baseUrl, Map<String, String> headers) => Dio(
    BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: timeout,
      receiveTimeout: timeout,
      sendTimeout: timeout,
      headers: headers,
    ),
  );
}
