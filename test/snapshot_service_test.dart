import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:go2rtcviewer/models/server_account.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:image/image.dart' as img;

class FakeCaptureTrack implements MediaStreamTrack {
  FakeCaptureTrack(this.frame);

  final Uint8List frame;
  int captureCalls = 0;

  @override
  Future<ByteBuffer> captureFrame() async {
    captureCalls++;
    return frame.buffer;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class UnsupportedSnapshotService extends SnapshotService {
  @override
  bool get isSupported => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const account = ServerAccount(
    id: 'test-account',
    url: 'https://example.invalid',
    username: '',
    password: '',
  );
  const stream = 'Test camera';
  late Directory root;
  late SnapshotService snapshots;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('snapshot_test_');
    snapshots = SnapshotService(root: root);
    await snapshots.init();
  });

  tearDown(() async {
    PaintingBinding.instance.imageCache.clear();
    PaintingBinding.instance.imageCache.clearLiveImages();
    await root.delete(recursive: true);
  });

  test(
    'unsupported storage skips platform initialization and file operations',
    () async {
      final unsupported = UnsupportedSnapshotService();
      final track = FakeCaptureTrack(Uint8List(0));

      await unsupported.init();
      await unsupported.capture(track, account, stream);
      await unsupported.prune(account.id, [stream]);
      await unsupported.deleteAccount(account.id);

      expect(track.captureCalls, 0);
    },
  );

  for (final format in ['JPEG', 'PNG']) {
    test('saves $format capture data as a JPEG snapshot', () async {
      final image = img.Image(width: 8, height: 6);
      img.fill(image, color: img.ColorRgb8(200, 30, 20));
      final frame = format == 'JPEG'
          ? img.encodeJpg(image)
          : img.encodePng(image);

      await snapshots.capture(FakeCaptureTrack(frame), account, stream);

      final bytes = await snapshots.fileFor(account.id, stream).readAsBytes();
      final saved = img.decodeJpg(bytes);
      expect(saved, isNotNull);
      expect(saved!.width, 8);
      expect(saved.height, 6);
      expect(saved.getPixel(0, 0).r, closeTo(200, 10));
    });
  }

  test('an undecodable frame keeps the previous snapshot', () async {
    final frame = img.encodePng(img.Image(width: 8, height: 6));
    await snapshots.capture(FakeCaptureTrack(frame), account, stream);
    final file = snapshots.fileFor(account.id, stream);
    final previous = await file.readAsBytes();

    await snapshots.capture(
      FakeCaptureTrack(Uint8List.fromList([1, 2, 3])),
      account,
      stream,
    );

    expect(await file.readAsBytes(), previous);
  });

  test(
    'similar and case-only stream names keep independent snapshots',
    () async {
      const names = ['front.door', 'front door', 'front_door', 'FRONT_DOOR'];
      for (var i = 0; i < names.length; i++) {
        await snapshots.capture(
          FakeCaptureTrack(img.encodePng(img.Image(width: 8 + i, height: 6))),
          account,
          names[i],
        );
      }
      for (var i = 0; i < names.length; i++) {
        final file = snapshots.fileFor(account.id, names[i]);
        expect(img.decodeJpg(await file.readAsBytes())!.width, 8 + i);
      }

      await snapshots.prune(account.id, [names.first]);
      expect(snapshots.fileFor(account.id, names.first).existsSync(), isTrue);
      for (final name in names.skip(1)) {
        expect(snapshots.fileFor(account.id, name).existsSync(), isFalse);
      }
    },
  );

  test('an overwritten snapshot invalidates the cached thumbnail', () async {
    Future<void> capture(int width) => snapshots.capture(
      FakeCaptureTrack(img.encodePng(img.Image(width: width, height: 6))),
      account,
      stream,
    );

    await capture(8);
    final file = snapshots.fileFor(account.id, stream);
    final key = FileImage(file);
    final cache = PaintingBinding.instance.imageCache;
    final image = Completer<ImageInfo>();
    cache.putIfAbsent(key, () => OneFrameImageStreamCompleter(image.future));
    expect(cache.containsKey(key), isTrue);

    await capture(12);

    expect(cache.containsKey(key), isFalse);
    expect(img.decodeJpg(await file.readAsBytes())!.width, 12);
  });
}
