// dio_utils.dart
// Dio request helper that maps failures to shared error codes
library;

import 'package:dio/dio.dart';

import 'constants.dart';

class DioUtils {
  static Future<DioUtilsResponse<T>> request<T>({
    required DioUtilsRequest<T> futureFunction,
    bool preventUnauthorization = true,
  }) async {
    // execute the request and map failures
    try {
      return DioUtilsResponse<T>(response: await futureFunction.call());
    } catch (e) {
      if (e is DioException) {
        return DioUtilsResponse<T>(error: dioUtilsError(dioException: e));
      }
      return DioUtilsResponse<T>(error: AppErrorCode.unknown);
    }
  }
}

class DioUtilsRequest<T> {
  DioUtilsRequest(this.f);

  final Future<T?> Function() f;

  Future<T?> call() => f();
}

class DioUtilsResponse<T> {
  const DioUtilsResponse({this.response, this.error});

  final T? response;
  final AppErrorCode? error;
}

// map dio exceptions to app error codes
AppErrorCode dioUtilsError({required DioException dioException}) {
  switch (dioException.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
      return AppErrorCode.serverNotReachable;
    case DioExceptionType.badResponse:
      final status = dioException.response?.statusCode;
      if (status == 401 || status == 403 || status == 407) {
        return AppErrorCode.notLoggedIn;
      }
      return AppErrorCode.unknown;

    case DioExceptionType.connectionError:
      return AppErrorCode.noInternet;
    default:
      return AppErrorCode.unknown;
  }
}
