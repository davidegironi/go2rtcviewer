import 'dart:typed_data';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:go2rtcviewer/models/server_account.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:image/image.dart' as img;

class _FakeCaptureTrack implements MediaStreamTrack {
  _FakeCaptureTrack(this.frame);

  final Uint8List frame;

  @override
  Future<ByteBuffer> captureFrame() async => frame.buffer;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'browser snapshots persist and are pruned with streams and accounts',
    () async {
      if (!kIsWeb) return;

      final account = ServerAccount(
        id: 'web-snapshot-test-${DateTime.now().microsecondsSinceEpoch}',
        url: 'https://example.invalid',
        username: '',
        password: '',
      );
      const streamName = 'Front Door';
      final snapshots = SnapshotService();
      await snapshots.init();
      final frame = img.encodePng(img.Image(width: 800, height: 450));

      await snapshots.capture(_FakeCaptureTrack(frame), account, streamName);

      final saved = snapshots.webSnapshotFor(account.id, streamName);
      expect(saved, isNotNull);
      expect(img.decodeJpg(saved!)!.width, 640);

      final restored = SnapshotService();
      await restored.init();
      expect(restored.webSnapshotFor(account.id, streamName), isNotNull);

      await restored.prune(account.id, const <String>[]);
      expect(restored.webSnapshotFor(account.id, streamName), isNull);

      await snapshots.capture(_FakeCaptureTrack(frame), account, streamName);
      await snapshots.deleteAccount(account.id);
      expect(snapshots.webSnapshotFor(account.id, streamName), isNull);
    },
  );
}
