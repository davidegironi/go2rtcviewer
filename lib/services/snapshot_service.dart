/// Capture the displayed frame and keep one local JPEG per account/stream.
library;

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show ChangeNotifier, kIsWeb;
import 'package:flutter/painting.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/server_account.dart';
import '../utils/helpers.dart';

class SnapshotService extends ChangeNotifier {
  // ignore: prefer_initializing_formals
  SnapshotService({Directory? root}) : _root = root;

  static const _webSnapshotPrefix = 'go2rtcviewer.snapshot.';

  Directory? _root;
  final Map<String, Uint8List> _webSnapshots = <String, Uint8List>{};

  bool get isSupported => true;
  bool get isWeb => kIsWeb;

  Future<void> init() async {
    if (!isSupported) return;
    if (kIsWeb) {
      final preferences = await SharedPreferences.getInstance();
      for (final key in preferences.getKeys()) {
        if (!key.startsWith(_webSnapshotPrefix)) continue;
        final value = preferences.getString(key);
        if (value == null) continue;
        try {
          _webSnapshots[key] = base64Decode(value);
        } on FormatException {
          developer.log(
            'Ignoring an invalid saved browser snapshot',
            name: 'Snapshot',
            level: 1000,
          );
          await preferences.remove(key);
        }
      }
      return;
    }
    _root ??= await getApplicationDocumentsDirectory();
  }

  Directory get _snapshots =>
      Directory('${(_root ?? Directory.systemTemp).path}/snapshots');

  File fileFor(String accountId, String streamName) => File(
    '${_snapshots.path}/${Helpers.makeSafeIdentifier(accountId)}/'
    '${_streamIdentifier(streamName)}.jpg',
  );

  String _streamIdentifier(String streamName) =>
      sha256.convert(utf8.encode(streamName)).toString();

  String _webKey(String accountId, String streamName) =>
      '$_webSnapshotPrefix'
      '${sha256.convert(utf8.encode(accountId))}.'
      '${_streamIdentifier(streamName)}';

  Uint8List? webSnapshotFor(String accountId, String streamName) =>
      _webSnapshots[_webKey(accountId, streamName)];

  // Capture from a remote video track. Failure leaves the previous file.
  Future<void> capture(
    MediaStreamTrack? track,
    ServerAccount account,
    String streamName,
  ) async {
    if (!isSupported) return;
    if (track == null) {
      developer.log('No video track available for snapshot', name: 'Snapshot');
      return;
    }
    try {
      final bytes = await track.captureFrame();
      final decoded = img.decodeImage(Uint8List.view(bytes));
      if (decoded == null) {
        developer.log(
          'Captured frame has an unsupported image format',
          name: 'Snapshot',
          level: 1000,
        );
        return;
      }
      final jpeg = img.JpegEncoder(quality: 80)
          .encode(kIsWeb ? _webThumbnail(decoded) : decoded);
      if (kIsWeb) {
        final key = _webKey(account.id, streamName);
        final preferences = await SharedPreferences.getInstance();
        if (!await preferences.setString(key, base64Encode(jpeg))) {
          throw StateError('Browser storage rejected the snapshot');
        }
        _webSnapshots[key] = Uint8List.fromList(jpeg);
      } else {
        final file = fileFor(account.id, streamName);
        await file.parent.create(recursive: true);
        await file.writeAsBytes(jpeg, flush: true);
        await FileImage(file).evict();
      }
      notifyListeners();
    } catch (error, stackTrace) {
      developer.log(
        'Snapshot capture failed (${error.runtimeType})',
        name: 'Snapshot',
        level: 1000,
        stackTrace: stackTrace,
      );
    }
  }

  img.Image _webThumbnail(img.Image image) {
    const maxWidth = 640;
    const maxHeight = 360;
    final scale = [
      1.0,
      maxWidth / image.width,
      maxHeight / image.height,
    ].reduce((a, b) => a < b ? a : b);
    if (scale >= 1) return image;
    return img.copyResize(
      image,
      width: (image.width * scale).round(),
      height: (image.height * scale).round(),
    );
  }

  Future<void> deleteAccount(String accountId) async {
    if (!isSupported) return;
    if (kIsWeb) {
      final prefix =
          '$_webSnapshotPrefix${sha256.convert(utf8.encode(accountId))}.';
      final preferences = await SharedPreferences.getInstance();
      for (final key
          in _webSnapshots.keys
              .where((key) => key.startsWith(prefix))
              .toList()) {
        _webSnapshots.remove(key);
        await preferences.remove(key);
      }
      notifyListeners();
      return;
    }
    final dir = Directory(
      '${_snapshots.path}/${Helpers.makeSafeIdentifier(accountId)}',
    );
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

  Future<void> prune(String accountId, List<String> streamNames) async {
    if (!isSupported) return;
    if (kIsWeb) {
      final prefix =
          '$_webSnapshotPrefix${sha256.convert(utf8.encode(accountId))}.';
      final valid = streamNames.map(_streamIdentifier).toSet();
      final preferences = await SharedPreferences.getInstance();
      for (final key
          in _webSnapshots.keys
              .where((key) => key.startsWith(prefix))
              .toList()) {
        final streamIdentifier = key.substring(prefix.length);
        if (valid.contains(streamIdentifier)) continue;
        _webSnapshots.remove(key);
        await preferences.remove(key);
      }
      notifyListeners();
      return;
    }
    final dir = Directory(
      '${_snapshots.path}/${Helpers.makeSafeIdentifier(accountId)}',
    );
    if (!dir.existsSync()) return;
    final valid = streamNames.map(_streamIdentifier).toSet();
    for (final entity in dir.listSync()) {
      if (entity is File &&
          !valid.contains(
            entity.uri.pathSegments.last.replaceAll('.jpg', ''),
          )) {
        await entity.delete();
      }
    }
  }
}
