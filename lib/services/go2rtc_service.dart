/// HTTP access to a go2rtc server (stream list + WebRTC signaling).
/// Every request carries the account's internal Basic Auth credentials in a
/// header; credentials are never put in a URL or logged.
library;

import 'dart:convert';

import 'package:dio/dio.dart';

import '../models/server_account.dart';
import '../utils/constants.dart';
import '../utils/dio_get.dart';
import '../utils/dio_utils.dart';
import '../utils/helpers.dart';

class Go2rtcService {
  Map<String, String> _headers(ServerAccount account) => <String, String>{
    'Authorization': Helpers.buildBasicAuth(account.username, account.password),
  };

  // GET /api/streams - schema verified on the test server:
  // {"stream-name": {"producers": [...], "consumers": [...]}}
  Future<DioUtilsResponse<List<String>>> fetchStreams(
    ServerAccount account,
  ) async {
    final result = await DioUtils.request<String>(
      futureFunction: DioUtilsRequest<String>(() async {
        final dio = DioGet.dioRequest(account.url, _headers(account));
        final response = await dio.get<String>('/api/streams');
        return _encodeBody(response.data);
      }),
    );
    if (result.error != null) {
      return DioUtilsResponse<List<String>>(error: result.error);
    }
    final names = _parseStreams(result.response);
    if (names == null) {
      return const DioUtilsResponse<List<String>>(
        error: AppErrorCode.invalidResponse,
      );
    }
    return DioUtilsResponse<List<String>>(response: names);
  }

  // POST /api/webrtc?src=... with an SDP offer in application/sdp.
  // The response body is the SDP answer (a JSON wrapper is also accepted).
  Future<DioUtilsResponse<String>> createWebRTCOffer(
    ServerAccount account,
    String streamName,
    String offerSdp,
  ) => DioUtils.request<String>(
    futureFunction: DioUtilsRequest<String>(() async {
      final dio = DioGet.dioRequest(account.url, _headers(account));
      final response = await dio.post<String>(
        '/api/webrtc',
        queryParameters: <String, String>{'src': streamName},
        data: offerSdp,
        options: Options(contentType: 'application/sdp'),
      );
      return Helpers.parseAnswerSdp(response.data ?? '');
    }),
  );

  String _encodeBody(dynamic body) {
    if (body is String) return body;
    if (body is Map || body is List) return jsonEncode(body);
    return body?.toString() ?? '';
  }

  List<String>? _parseStreams(String? body) {
    if (body == null || body.isEmpty) return null;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map) {
        // Support the verified top-level schema and a {"streams": {...}}
        // wrapper used by some go2rtc versions.
        final source = decoded['streams'] is Map ? decoded['streams'] : decoded;
        if (source is! Map) return null;
        return source.keys.map((key) => key.toString()).toList();
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
