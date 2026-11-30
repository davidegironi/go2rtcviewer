import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:go2rtcviewer/utils/dio_utils.dart';

DioException exception(DioExceptionType type, {int? status}) => DioException(
  type: type,
  requestOptions: RequestOptions(path: '/api/streams'),
  response: status == null
      ? null
      : Response<String>(
          statusCode: status,
          requestOptions: RequestOptions(path: '/api/streams'),
        ),
);

void main() {
  test('maps timeouts to serverNotReachable', () {
    expect(
      dioUtilsError(
        dioException: exception(DioExceptionType.connectionTimeout),
      ),
      AppErrorCode.serverNotReachable,
    );
    expect(
      dioUtilsError(dioException: exception(DioExceptionType.receiveTimeout)),
      AppErrorCode.serverNotReachable,
    );
  });

  test('maps 401/403/407 to notLoggedIn', () {
    for (final status in [401, 403, 407]) {
      expect(
        dioUtilsError(
          dioException: exception(DioExceptionType.badResponse, status: status),
        ),
        AppErrorCode.notLoggedIn,
      );
    }
  });

  test('maps other statuses and connection errors', () {
    expect(
      dioUtilsError(
        dioException: exception(DioExceptionType.badResponse, status: 500),
      ),
      AppErrorCode.unknown,
    );
    expect(
      dioUtilsError(dioException: exception(DioExceptionType.connectionError)),
      AppErrorCode.noInternet,
    );
    expect(
      dioUtilsError(dioException: exception(DioExceptionType.cancel)),
      AppErrorCode.unknown,
    );
  });

  test('request wraps success and failures', () async {
    final ok = await DioUtils.request<String>(
      futureFunction: DioUtilsRequest<String>(() async => 'body'),
    );
    expect(ok.response, 'body');
    expect(ok.error, isNull);

    final failed = await DioUtils.request<String>(
      futureFunction: DioUtilsRequest<String>(
        () async => throw exception(DioExceptionType.badResponse, status: 401),
      ),
    );
    expect(failed.response, isNull);
    expect(failed.error, AppErrorCode.notLoggedIn);
  });
}
