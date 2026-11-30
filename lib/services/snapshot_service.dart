/// Local snapshot storage: capture the displayed frame, encode it as JPEG and
/// keep at most one file per account/stream in app-private storage.
library;

import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/painting.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../models/server_account.dart';
import '../utils/helpers.dart';

class SnapshotService {
  // ignore: prefer_initializing_formals
  SnapshotService({Directory? root}) : _root = root;

  Directory? _root;

  bool get isSupported => !kIsWeb;

  Future<void> init() async {
    if (!isSupported) {
      developer.log(
        'Local snapshot storage is unavailable on web; thumbnails are disabled',
        name: 'Snapshot',
      );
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
      final file = fileFor(account.id, streamName);
      await file.parent.create(recursive: true);
      final jpeg = img.JpegEncoder(quality: 80).encode(decoded);
      await file.writeAsBytes(jpeg, flush: true);
      await FileImage(file).evict();
    } catch (error, stackTrace) {
      developer.log(
        'Snapshot capture failed (${error.runtimeType})',
        name: 'Snapshot',
        level: 1000,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> deleteAccount(String accountId) async {
    if (!isSupported) return;
    final dir = Directory(
      '${_snapshots.path}/${Helpers.makeSafeIdentifier(accountId)}',
    );
    if (dir.existsSync()) await dir.delete(recursive: true);
  }

  Future<void> prune(String accountId, List<String> streamNames) async {
    if (!isSupported) return;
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
