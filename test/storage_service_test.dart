import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/services/storage_service.dart';

import 'cubits_test.dart' show account;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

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
