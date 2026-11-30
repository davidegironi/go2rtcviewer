/// Session / account selection, equivalent to the reference app's AuthBloc.
library;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../models/server_account.dart';
import '../../services/account_service.dart';
import '../../services/snapshot_service.dart';
import '../../utils/constants.dart';
import '../../utils/helpers.dart';

part 'session_state.dart';

class SessionCubit extends Cubit<SessionState> {
  SessionCubit({required this.accounts, required this.snapshots})
    : super(const SessionState.splash());

  final AccountService accounts;
  final SnapshotService snapshots;

  Future<void> initialize() async {
    await snapshots.init();
    await accounts.load();
    _emitReadyOrLogin();
  }

  // Returns an error code for the login form; state change drives navigation.
  Future<AppErrorCode?> signIn(
    String rawUrl,
    String username,
    String password,
  ) async {
    final url = Helpers.normalizeBaseUrl(rawUrl);
    if (url == null) return AppErrorCode.invalidUrl;
    final account = ServerAccount(
      id: Helpers.makeAccountId(url, username.trim()),
      url: url,
      username: username.trim(),
      password: password,
    );
    final result = await accounts.add(account);
    if (result.error != null) {
      if (state.status != SessionStatus.ready) {
        emit(SessionState.login(error: result.error));
      }
      return result.error;
    }
    _emitReadyOrLogin();
    return null;
  }

  // Re-verify the stored account without asking for credentials again.
  Future<AppErrorCode?> retry() async {
    final account = accounts.activeAccount;
    if (account == null) {
      emit(const SessionState.login());
      return null;
    }
    final result = await accounts.select(account.id);
    if (result.error != null) {
      emit(SessionState.retry(error: result.error));
      return result.error;
    }
    _emitReadyOrLogin();
    return null;
  }

  Future<AppErrorCode?> select(String id) async {
    final result = await accounts.select(id);
    return result.error;
  }

  Future<void> remove(String id) async {
    await accounts.remove(id);
    _emitReadyOrLogin();
  }

  void goToLogin() => emit(const SessionState.login());

  void _emitReadyOrLogin() {
    final active = accounts.activeAccount;
    if (active == null) {
      emit(const SessionState.login());
    } else {
      emit(SessionState.ready(active, accounts.accounts));
    }
  }
}
