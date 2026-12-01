/// Stream list of every configured account; each account loads independently.
library;

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/camera.dart';
import '../../models/server_account.dart';
import '../../services/account_service.dart';
import '../../services/go2rtc_service.dart';
import '../../services/snapshot_service.dart';
import '../../utils/constants.dart';

part 'cameras_state.dart';

class CamerasCubit extends Cubit<CamerasState> {
  CamerasCubit({
    required this.accounts,
    required this.go2rtc,
    required this.snapshots,
  }) : super(const CamerasState());

  final AccountService accounts;
  final Go2rtcService go2rtc;
  final SnapshotService snapshots;
  bool _loaded = false;

  Future<void> ensureLoaded() async {
    if (!_loaded || !listEquals(state.accounts, accounts.accounts)) {
      await load();
    }
  }

  Future<void> load() async {
    _loaded = true;
    final list = accounts.accounts;
    if (list.isEmpty) {
      emit(const CamerasState());
      return;
    }
    final streams = <String, List<String>>{
      for (final account in list)
        account.id:
            state.streams[account.id] ??
            await accounts.storage.loadStreams(account.id),
    };
    emit(
      state.copyWith(
        accounts: list,
        streams: streams,
        statuses: <String, CameraLoadStatus>{
          for (final account in list)
            account.id: const CameraLoadStatus(AppAccountStatus.loading),
        },
      ),
    );
    for (final account in list) {
      await loadAccount(account);
    }
  }

  /// Reloads a single account without affecting the others.
  Future<void> loadAccount(ServerAccount account) async {
    final accounts = List<ServerAccount>.from(state.accounts);
    final index = accounts.indexWhere((item) => item.id == account.id);
    if (index < 0) {
      accounts.add(account);
    } else {
      accounts[index] = account;
    }
    emit(
      state.copyWith(
        accounts: accounts,
        statuses: <String, CameraLoadStatus>{
          ...state.statuses,
          account.id: const CameraLoadStatus(AppAccountStatus.loading),
        },
      ),
    );
    final result = await go2rtc.fetchStreams(account);
    final status = result.error == null
        ? const CameraLoadStatus(AppAccountStatus.ok)
        : CameraLoadStatus(
            result.error == AppErrorCode.noInternet
                ? AppAccountStatus.noConnection
                : AppAccountStatus.error,
            error: result.error,
          );
    final streams = <String, List<String>>{...state.streams};
    if (result.error == null) {
      streams[account.id] = result.response ?? <String>[];
      await this.accounts.storage.saveStreams(account.id, streams[account.id]!);
      await snapshots.prune(account.id, result.response ?? <String>[]);
    }
    emit(
      state.copyWith(
        streams: streams,
        statuses: <String, CameraLoadStatus>{
          ...state.statuses,
          account.id: status,
        },
      ),
    );
  }

  Future<void> refresh() => load();

  List<Camera> camerasFor(String accountId) =>
      (state.streams[accountId] ?? <String>[])
          .map((name) => Camera(name: name, accountId: accountId))
          .toList();
}
