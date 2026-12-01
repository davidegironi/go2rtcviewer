/// Verifies go2rtc internal credentials by calling the API with Basic Auth.
library;

import '../models/server_account.dart';
import '../services/go2rtc_service.dart';
import '../utils/constants.dart';
import '../utils/dio_utils.dart';
import '../utils/helpers.dart';

class AuthService {
  AuthService({required this.go2rtcService});

  final Go2rtcService go2rtcService;

  Future<DioUtilsResponse<List<String>>> verify(ServerAccount account) async {
    final normalized = Helpers.normalizeBaseUrl(account.url);
    if (normalized == null) {
      return const DioUtilsResponse<List<String>>(
        error: AppErrorCode.invalidUrl,
      );
    }
    // The verified endpoint accepts Basic credentials directly. A request
    // that returns the stream list proves reachability, auth and API validity.
    return go2rtcService.fetchStreams(account);
  }
}
