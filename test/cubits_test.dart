import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/models/camera.dart';
import 'package:go2rtcviewer/models/server_account.dart';
import 'package:go2rtcviewer/services/account_service.dart';
import 'package:go2rtcviewer/services/auth_service.dart';
import 'package:go2rtcviewer/services/go2rtc_service.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:go2rtcviewer/services/storage_service.dart';
import 'package:go2rtcviewer/state/cameras/cameras_cubit.dart';
import 'package:go2rtcviewer/state/session/session_cubit.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:go2rtcviewer/utils/dio_utils.dart';

class MemoryStorageService extends StorageService {
  final Map<String, List<String>> streams = {};

  @override
  Future<List<String>> loadStreams(String accountId) async =>
      List<String>.from(streams[accountId] ?? []);

  @override
  Future<void> saveStreams(String accountId, List<String> value) async {
    streams[accountId] = List<String>.from(value);
  }
}

ServerAccount account(String id) => ServerAccount(
  id: id,
  url: 'http://$id.local:1984',
  username: 'user',
  password: 'secret',
);

class FakeAccountService extends AccountService {
  FakeAccountService({List<ServerAccount>? initial, StorageService? storage})
    : _items = initial ?? <ServerAccount>[],
      super(
        storage: storage ?? MemoryStorageService(),
        auth: AuthService(go2rtcService: Go2rtcService()),
        snapshots: SnapshotService(),
      );

  final List<ServerAccount> _items;
  String? _active;
  AppErrorCode? addError;
  AppErrorCode? selectError;
  int snapshotDeletes = 0;

  @override
  List<ServerAccount> get accounts => List<ServerAccount>.unmodifiable(_items);

  @override
  ServerAccount? get activeAccount {
    if (_items.isEmpty) return null;
    return _items.firstWhere(
      (item) => item.id == _active,
      orElse: () => _items.first,
    );
  }

  @override
  ServerAccount? byId(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  @override
  Future<void> load() async {}

  @override
  Future<DioUtilsResponse<List<String>>> add(ServerAccount value) async {
    if (addError != null) {
      return DioUtilsResponse<List<String>>(error: addError);
    }
    _items.add(value);
    _active = value.id;
    return DioUtilsResponse<List<String>>(response: const <String>[]);
  }

  @override
  Future<DioUtilsResponse<List<String>>> select(String id) async {
    if (selectError != null) {
      return DioUtilsResponse<List<String>>(error: selectError);
    }
    _active = id;
    return DioUtilsResponse<List<String>>(response: const <String>[]);
  }

  @override
  Future<List<ServerAccount>> remove(String id) async {
    _items.removeWhere((item) => item.id == id);
    snapshotDeletes++;
    if (_active == id) _active = _items.isEmpty ? null : _items.first.id;
    return accounts;
  }
}

class FakeSnapshotService extends SnapshotService {
  FakeSnapshotService({super.root});

  final List<String> pruned = <String>[];

  @override
  Future<void> init() async {}

  @override
  Future<void> prune(String accountId, List<String> streamNames) async =>
      pruned.add(accountId);
}

class Fakego2rtc extends Go2rtcService {
  final List<String> requests = [];
  final Map<String, DioUtilsResponse<List<String>>> results =
      <String, DioUtilsResponse<List<String>>>{};

  @override
  Future<DioUtilsResponse<List<String>>> fetchStreams(
    ServerAccount value,
  ) async {
    requests.add(value.id);
    return results[value.id] ??
        const DioUtilsResponse<List<String>>(response: <String>[]);
  }
}

void main() {
  test(
    'session restores the active account and keeps other accounts listed',
    () async {
      final service = FakeAccountService(initial: [account('a'), account('b')]);
      final cubit = SessionCubit(
        accounts: service,
        snapshots: FakeSnapshotService(),
      );
      await cubit.initialize();
      expect(cubit.state.status, SessionStatus.ready);
      expect(cubit.state.account?.id, 'a');
      expect(cubit.state.accounts.length, 2);

      await cubit.remove('a');
      expect(cubit.state.account?.id, 'b');
      expect(service.snapshotDeletes, 1);

      await cubit.remove('b');
      expect(cubit.state.status, SessionStatus.login);
      await cubit.close();
    },
  );

  test(
    'failed addition preserves the session and retry reports errors',
    () async {
      final service = FakeAccountService(initial: [account('a')]);
      final cubit = SessionCubit(
        accounts: service,
        snapshots: FakeSnapshotService(),
      );
      await cubit.initialize();

      service.addError = AppErrorCode.notLoggedIn;
      expect(
        await cubit.signIn('http://new:1984', 'u', 'p'),
        AppErrorCode.notLoggedIn,
      );
      expect(cubit.state.status, SessionStatus.ready);
      expect(cubit.state.account?.id, 'a');
      expect(cubit.state.accounts, service.accounts);

      service.selectError = AppErrorCode.serverNotReachable;
      expect(await cubit.retry(), AppErrorCode.serverNotReachable);
      expect(cubit.state.status, SessionStatus.retry);
      expect(cubit.state.error, AppErrorCode.serverNotReachable);

      service.selectError = null;
      expect(await cubit.retry(), isNull);
      expect(cubit.state.status, SessionStatus.ready);
      await cubit.close();
    },
  );

  test(
    'cameras load each account independently and prune removed streams',
    () async {
      final first = account('a');
      final second = account('b');
      final fakego2rtc = Fakego2rtc()
        ..results[first.id] = const DioUtilsResponse<List<String>>(
          response: <String>['Entrance'],
        )
        ..results[second.id] = const DioUtilsResponse<List<String>>(
          error: AppErrorCode.notLoggedIn,
        );
      final snapshots = FakeSnapshotService();
      final cubit = CamerasCubit(
        accounts: FakeAccountService(initial: [first, second]),
        go2rtc: fakego2rtc,
        snapshots: snapshots,
      );
      await cubit.load();

      expect(cubit.state.statuses[first.id]?.status, AppAccountStatus.ok);
      expect(cubit.state.statuses[second.id]?.status, AppAccountStatus.error);
      expect(cubit.state.statuses[second.id]?.error, AppErrorCode.notLoggedIn);
      expect(cubit.camerasFor(first.id), [
        const Camera(name: 'Entrance', accountId: 'a'),
      ]);
      expect(snapshots.pruned, ['a']);
      await cubit.close();
    },
  );

  test('retrying one account leaves the other accounts untouched', () async {
    final first = account('a');
    final second = account('b');
    final go2rtc = Fakego2rtc()
      ..results[first.id] = const DioUtilsResponse<List<String>>(
        response: <String>['Entrance'],
      )
      ..results[second.id] = const DioUtilsResponse<List<String>>(
        error: AppErrorCode.serverNotReachable,
      );
    final snapshots = FakeSnapshotService();
    final cubit = CamerasCubit(
      accounts: FakeAccountService(initial: [first, second]),
      go2rtc: go2rtc,
      snapshots: snapshots,
    );
    await cubit.load();

    go2rtc.results[second.id] = const DioUtilsResponse<List<String>>(
      response: <String>['Kitchen'],
    );
    await cubit.loadAccount(second);

    expect(cubit.state.statuses[second.id]?.status, AppAccountStatus.ok);
    expect(cubit.camerasFor(second.id), [
      const Camera(name: 'Kitchen', accountId: 'b'),
    ]);
    expect(cubit.camerasFor(first.id), [
      const Camera(name: 'Entrance', accountId: 'a'),
    ]);
    expect(snapshots.pruned, ['a', 'b']);
    await cubit.close();
  });

  test('noInternet is shown as noConnection in the camera list', () async {
    final first = account('a');
    final cubit = CamerasCubit(
      accounts: FakeAccountService(initial: [first]),
      go2rtc: Fakego2rtc()
        ..results[first.id] = const DioUtilsResponse<List<String>>(
          error: AppErrorCode.noInternet,
        ),
      snapshots: FakeSnapshotService(),
    );
    await cubit.load();
    expect(
      cubit.state.statuses[first.id]?.status,
      AppAccountStatus.noConnection,
    );
    await cubit.close();
  });

  test('last successful lists survive restart and failed refreshes', () async {
    final storage = MemoryStorageService();
    final accounts = FakeAccountService(
      initial: [account('a'), account('b')],
      storage: storage,
    );
    final go2rtc = Fakego2rtc()
      ..results['a'] = const DioUtilsResponse(response: ['Entrance'])
      ..results['b'] = const DioUtilsResponse(response: ['Garage']);
    CamerasCubit createCubit() => CamerasCubit(
      accounts: accounts,
      go2rtc: go2rtc,
      snapshots: FakeSnapshotService(),
    );
    final first = createCubit();
    await first.load();
    await first.close();

    go2rtc.results['a'] = const DioUtilsResponse(
      error: AppErrorCode.noInternet,
    );
    go2rtc.results['b'] = const DioUtilsResponse(
      error: AppErrorCode.notLoggedIn,
    );
    final restored = createCubit();
    final states = <CamerasState>[];
    final subscription = restored.stream.listen(states.add);
    await restored.ensureLoaded();
    expect(restored.camerasFor('a').single.name, 'Entrance');
    expect(restored.camerasFor('b').single.name, 'Garage');
    expect(restored.state.statuses['a']?.status, AppAccountStatus.noConnection);
    expect(restored.state.statuses['b']?.status, AppAccountStatus.error);
    expect(states.first.streams['a'], ['Entrance']);
    expect(states.first.statuses['a']?.status, AppAccountStatus.loading);
    await restored.ensureLoaded();
    expect(go2rtc.requests, ['a', 'b', 'a', 'b']);
    expect(storage.streams['a'], ['Entrance']);

    go2rtc.results['a'] = const DioUtilsResponse(response: <String>[]);
    await restored.refresh();
    expect(restored.camerasFor('a'), isEmpty);
    expect(storage.streams['a'], isEmpty);
    expect(restored.camerasFor('b').single.name, 'Garage');
    await subscription.cancel();
    await restored.close();
  });
}
