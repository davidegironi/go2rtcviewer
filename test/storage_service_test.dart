import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/models/server_account.dart';
import 'package:go2rtcviewer/services/account_service.dart';
import 'package:go2rtcviewer/services/auth_service.dart';
import 'package:go2rtcviewer/services/storage_service.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:go2rtcviewer/utils/dio_utils.dart';

import 'cubits_test.dart' show account, Fakego2rtc, FakeSnapshotService;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  test(
    'verified replacement credentials survive reload without duplicates',
    () async {
      final storage = StorageService();
      final go2rtc = Fakego2rtc();
      final accounts = AccountService(
        storage: storage,
        auth: AuthService(go2rtcService: go2rtc),
        snapshots: FakeSnapshotService(),
      );
      final original = account('a');
      final replacement = ServerAccount(
        id: original.id,
        url: original.url,
        username: original.username,
        password: 'replacement',
      );
      await accounts.add(original);
      await accounts.add(account('b'));
      go2rtc.results['a'] = const DioUtilsResponse(
        error: AppErrorCode.notLoggedIn,
      );
      expect((await accounts.add(replacement)).error, AppErrorCode.notLoggedIn);
      expect(accounts.byId('a')!.password, original.password);

      go2rtc.results['a'] = const DioUtilsResponse(response: <String>[]);
      expect((await accounts.add(replacement)).error, isNull);
      expect(accounts.activeAccount!.password, replacement.password);
      await accounts.load();
      expect(accounts.accounts, hasLength(2));
      expect(accounts.activeAccount!.password, replacement.password);
      expect(accounts.byId('b'), account('b'));
    },
  );

  test('camera lists persist independently and support empty lists', () async {
    final storage = StorageService();
    await storage.saveStreams('a', ['Entrance', 'Camera / 2']);
    await storage.saveStreams('b', ['Garage']);
    final restored = StorageService();
    expect(await restored.loadStreams('a'), ['Entrance', 'Camera / 2']);
    expect(await restored.loadStreams('b'), ['Garage']);
    expect(await restored.loadStreams('missing'), isEmpty);
    await restored.saveStreams('a', []);
    expect(await storage.loadStreams('a'), isEmpty);
    expect(await storage.loadStreams('b'), ['Garage']);
    await restored.deleteStreams('b');
    expect(await storage.loadStreams('b'), isEmpty);
  });

  test(
    'clearing credentials also removes the associated camera lists',
    () async {
      final storage = StorageService();
      await storage.saveAccounts([account('a'), account('b')]);
      await storage.saveStreams('a', ['Entrance']);
      await storage.saveStreams('b', ['Garage']);
      await storage.deleteAllCredentials();
      expect(await storage.loadAccounts(), isEmpty);
      expect(await storage.loadStreams('a'), isEmpty);
      expect(await storage.loadStreams('b'), isEmpty);
    },
  );

  test('invalid saved lists do not prevent dashboard loading', () async {
    FlutterSecureStorage.setMockInitialValues({
      'go2rtcviewer.streams.a': '["Entrance", 123]',
      'go2rtcviewer.streams.b': '{',
    });
    final storage = StorageService();
    expect(await storage.loadStreams('a'), isEmpty);
    expect(await storage.loadStreams('b'), isEmpty);
  });
}
