/// Secure storage of accounts plus the id of the last active account.
library;

import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/server_account.dart';

class StorageService {
  StorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  static const String _accountsKey = 'go2rtcviewer.accounts';
  static const String _activeKey = 'go2rtcviewer.activeaccount';
  static String _streamsKey(String accountId) =>
      'go2rtcviewer.streams.$accountId';

  Future<List<String>> loadStreams(String accountId) async {
    final raw = await _storage.read(key: _streamsKey(accountId));
    if (raw == null) return <String>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List || decoded.any((item) => item is! String)) {
        throw const FormatException('Invalid saved camera list');
      }
      return decoded.cast<String>();
    } on FormatException catch (_, stackTrace) {
      developer.log(
        'Saved camera list is invalid',
        name: 'Storage',
        level: 1000,
        stackTrace: stackTrace,
      );
      return <String>[];
    }
  }

  Future<void> saveStreams(String accountId, List<String> streams) =>
      _storage.write(key: _streamsKey(accountId), value: jsonEncode(streams));

  Future<void> deleteStreams(String accountId) =>
      _storage.delete(key: _streamsKey(accountId));

  Future<List<ServerAccount>> loadAccounts() async {
    final raw = await _storage.read(key: _accountsKey);
    if (raw == null || raw.isEmpty) return <ServerAccount>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <ServerAccount>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ServerAccount.fromMap)
          .whereType<ServerAccount>()
          .toList();
    } catch (_) {
      return <ServerAccount>[];
    }
  }

  Future<void> saveAccounts(List<ServerAccount> accounts) async {
    final encoded = jsonEncode(
      accounts.map((account) => account.toMap()).toList(),
    );
    await _storage.write(key: _accountsKey, value: encoded);
  }

  Future<String?> loadActiveId() => _storage.read(key: _activeKey);

  Future<void> saveActiveId(String? id) async {
    if (id == null) {
      await _storage.delete(key: _activeKey);
    } else {
      await _storage.write(key: _activeKey, value: id);
    }
  }

  Future<void> deleteAllCredentials() async {
    for (final account in await loadAccounts()) {
      await deleteStreams(account.id);
    }
    await _storage.delete(key: _accountsKey);
    await _storage.delete(key: _activeKey);
  }
}
