/// Multi-account management: persistence, selection, addition and removal.
library;

import '../models/server_account.dart';
import '../services/auth_service.dart';
import '../services/snapshot_service.dart';
import '../services/storage_service.dart';
import '../utils/constants.dart';
import '../utils/dio_utils.dart';

class AccountService {
  AccountService({
    required this.storage,
    required this.auth,
    required this.snapshots,
  });

  final StorageService storage;
  final AuthService auth;
  final SnapshotService snapshots;

  List<ServerAccount> _accounts = <ServerAccount>[];
  String? _activeId;

  List<ServerAccount> get accounts =>
      List<ServerAccount>.unmodifiable(_accounts);
  ServerAccount? get activeAccount {
    for (final account in _accounts) {
      if (account.id == _activeId) return account;
    }
    return _accounts.isEmpty ? null : _accounts.first;
  }

  ServerAccount? byId(String id) {
    for (final account in _accounts) {
      if (account.id == id) return account;
    }
    return null;
  }

  Future<void> load() async {
    _accounts = await storage.loadAccounts();
    final savedActive = await storage.loadActiveId();
    _activeId =
        byId(savedActive ?? '')?.id ??
        (_accounts.isEmpty ? null : _accounts.first.id);
  }

  Future<DioUtilsResponse<List<String>>> add(ServerAccount account) async {
    // Verified once before saving; a second verification would be redundant.
    final result = await auth.verify(account);
    if (result.error != null) return result;
    final updated = List<ServerAccount>.from(_accounts);
    final index = updated.indexWhere((item) => item.id == account.id);
    if (index < 0) {
      updated.add(account);
    } else {
      updated[index] = account;
    }
    await storage.saveAccounts(updated);
    await storage.saveActiveId(account.id);
    _accounts = updated;
    _activeId = account.id;
    return result;
  }

  Future<DioUtilsResponse<List<String>>> select(String id) async {
    final account = byId(id);
    if (account == null) {
      return const DioUtilsResponse<List<String>>(
        error: AppErrorCode.notLoggedIn,
      );
    }
    final result = await auth.verify(account);
    if (result.error != null) return result;
    _activeId = id;
    await storage.saveActiveId(id);
    return result;
  }

  // Mark an account active without re-verifying it (used after restore).
  Future<void> setActive(String id) async {
    if (byId(id) == null) return;
    _activeId = id;
    await storage.saveActiveId(id);
  }

  Future<List<ServerAccount>> remove(String id) async {
    final account = byId(id);
    if (account == null) return accounts;
    _accounts.removeWhere((item) => item.id == id);
    await snapshots.deleteAccount(id);
    await storage.deleteStreams(id);
    if (_activeId == id) {
      _activeId = _accounts.isEmpty ? null : _accounts.first.id;
      await storage.saveActiveId(_activeId);
    }
    await storage.saveAccounts(_accounts);
    return accounts;
  }
}
