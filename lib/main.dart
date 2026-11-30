/// Application entry point: initialize platform services and register the
/// GetIt singletons following the reference app's dependency injection style.
library;

import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'main/app.dart';
import 'services/account_service.dart';
import 'services/auth_service.dart';
import 'services/go2rtc_service.dart';
import 'services/settings_service.dart';
import 'services/snapshot_service.dart';
import 'services/storage_service.dart';
import 'services/webrtc_service.dart';
import 'utils/dio_get.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final dioGet = DioGet();
  final prefs = await SharedPreferences.getInstance();

  final go2rtc = Go2RTCService();
  final auth = AuthService(go2rtcService: go2rtc);
  final snapshots = SnapshotService();
  final storage = StorageService();

  GetIt.instance
    ..registerSingleton<DioGet>(dioGet)
    ..registerSingleton<SharedPreferences>(prefs)
    ..registerSingleton<SettingsService>(SettingsService(prefs: prefs))
    ..registerSingleton<Go2RTCService>(go2rtc)
    ..registerSingleton<AuthService>(auth)
    ..registerSingleton<SnapshotService>(snapshots)
    ..registerSingleton<StorageService>(storage)
    ..registerSingleton<AccountService>(
      AccountService(storage: storage, auth: auth, snapshots: snapshots),
    )
    ..registerSingleton<WebRTCService>(
      WebRTCService(go2rtc: go2rtc, snapshots: snapshots),
    );

  runApp(const App());
}
