import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:go2rtcviewer/l10n/generated/app_localizations.dart';
import 'package:go2rtcviewer/models/app_settings.dart';
import 'package:go2rtcviewer/models/camera.dart';
import 'package:go2rtcviewer/models/server_account.dart';
import 'package:go2rtcviewer/screens/camera_view_screen.dart';
import 'package:go2rtcviewer/services/settings_service.dart';
import 'package:go2rtcviewer/services/webrtc_service.dart';
import 'package:go2rtcviewer/state/settings/settings_cubit.dart';
import 'package:go2rtcviewer/state/viewer/viewer_cubit.dart';
import 'package:go2rtcviewer/utils/constants.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'cubits_test.dart'
    show FakeAccountService, Fakego2rtc, FakeSnapshotService, account;

class AudioWebRTCService extends WebRTCService {
  AudioWebRTCService()
    : super(go2rtc: Fakego2rtc(), snapshots: FakeSnapshotService());

  bool enabled = true;
  bool connected = false;
  final List<bool> enabledOnConnect = [];
  Completer<void>? pendingCapture;
  Completer<void>? captureStarted;

  @override
  bool get isConnected => connected;

  @override
  void setAudioEnabled(bool enabled) => this.enabled = enabled;

  @override
  Future<void> connect(ServerAccount account, String streamName) async {
    await stop();
    connected = true;
    enabledOnConnect.add(enabled);
    onAudioAvailableChanged?.call(streamName != 'silent');
  }

  @override
  Future<void> capture(ServerAccount account, String streamName) async {
    captureStarted?.complete();
    await pendingCapture?.future;
  }

  @override
  Future<void> stop() async {
    connected = false;
    onAudioAvailableChanged?.call(false);
  }
}

class DelayedAudioWebRTCService extends AudioWebRTCService {
  final Map<String, Completer<void>> pending = {};
  final Map<String, Completer<void>> started = {};

  @override
  Future<void> connect(ServerAccount account, String streamName) async {
    started[streamName]!.complete();
    await pending[streamName]!.future;
  }
}

class FailingAudioSettingsService extends SettingsService {
  bool fail = false;

  @override
  Future<void> save(AppSettings settings) async {
    if (fail) throw StateError('Storage unavailable');
    await super.save(settings);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const cameras = [
    Camera(name: 'audio', accountId: 'a'),
    Camera(name: 'silent', accountId: 'a'),
    Camera(name: 'other audio', accountId: 'a'),
  ];

  late SettingsCubit settings;
  late AudioWebRTCService webrtc;
  late ViewerCubit viewer;

  void createViewer(SettingsService service, {AudioWebRTCService? connection}) {
    settings = SettingsCubit(service);
    webrtc = connection ?? AudioWebRTCService();
    viewer = ViewerCubit(
      webrtc: webrtc,
      accounts: FakeAccountService(initial: [account('a')]),
      snapshots: FakeSnapshotService(),
      settings: settings,
    );
    addTearDown(() async {
      await viewer.close();
      await settings.close();
    });
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('mute is shared across cameras, silent streams, and reopen', () async {
    createViewer(SettingsService());
    await viewer.open(cameras, 0);
    expect(viewer.state.hasAudio, isTrue);
    await viewer.toggleAudio();
    expect(webrtc.enabled, isFalse);
    expect(viewer.state.audioEnabled, isFalse);

    await viewer.next();
    expect(viewer.state.hasAudio, isFalse);
    await viewer.toggleAudio();
    expect(settings.state.audioEnabled, isFalse);
    await viewer.next();
    expect(viewer.state.hasAudio, isTrue);
    expect(webrtc.enabledOnConnect, [true, false, false]);

    await viewer.leave();
    expect(webrtc.connected, isFalse);
    expect(viewer.state.hasAudio, isFalse);
    await viewer.open(cameras, 0);
    expect(webrtc.enabledOnConnect.last, isFalse);
    await viewer.toggleAudio();
    expect(webrtc.enabled, isTrue);
    expect((await SettingsService().load()).audioEnabled, isTrue);
  });

  for (final fail in [false, true]) {
    test(
      'late connection ${fail ? 'failure' : 'success'} cannot undo leave',
      () async {
        final delayed = DelayedAudioWebRTCService()
          ..pending['audio'] = Completer<void>()
          ..started['audio'] = Completer<void>();
        createViewer(SettingsService(), connection: delayed);
        final opening = viewer.open(cameras, 0);
        await delayed.started['audio']!.future;
        await viewer.leave();
        if (fail) {
          delayed.pending['audio']!.completeError(
            const WebRTCFailure(AppErrorCode.webrtcFailed),
          );
        } else {
          delayed.pending['audio']!.complete();
        }
        await opening;
        expect(viewer.state.status, ViewerStatus.initial);
        expect(viewer.current, isNull);
      },
    );
  }

  test('a superseded failure cannot replace the next camera state', () async {
    final delayed = DelayedAudioWebRTCService();
    for (final name in ['audio', 'silent']) {
      delayed.pending[name] = Completer<void>();
      delayed.started[name] = Completer<void>();
    }
    createViewer(SettingsService(), connection: delayed);
    final first = viewer.open(cameras, 0);
    await delayed.started['audio']!.future;
    final second = viewer.open(cameras, 1);
    await delayed.started['silent']!.future;
    delayed.pending['silent']!.complete();
    await second;
    delayed.pending['audio']!.completeError(
      const WebRTCFailure(AppErrorCode.webrtcFailed),
    );
    await first;
    expect(viewer.state.status, ViewerStatus.playing);
    expect(viewer.state.index, 1);
    expect(viewer.current, cameras[1]);
    expect(viewer.state.error, isNull);
  });

  test('reopening waits for the previous capture and teardown', () async {
    createViewer(SettingsService());
    await viewer.open(cameras, 0);
    final capture = Completer<void>();
    webrtc
      ..pendingCapture = capture
      ..captureStarted = Completer<void>();
    final leaving = viewer.leave();
    await webrtc.captureStarted!.future;
    final opening = viewer.open(cameras, 1);
    expect(webrtc.enabledOnConnect, hasLength(1));
    capture.complete();
    await Future.wait([leaving, opening]);
    expect(webrtc.enabledOnConnect, hasLength(2));
    expect(viewer.state.status, ViewerStatus.playing);
    expect(viewer.current, cameras[1]);
    webrtc
      ..captureStarted = null
      ..pendingCapture = null;
  });

  test('leaving again cancels a reopen waiting for teardown', () async {
    createViewer(SettingsService());
    await viewer.open(cameras, 0);
    final capture = Completer<void>();
    webrtc
      ..pendingCapture = capture
      ..captureStarted = Completer<void>();
    final leaving = viewer.leave();
    await webrtc.captureStarted!.future;
    final opening = viewer.open(cameras, 1);
    final leavingAgain = viewer.leave();
    capture.complete();
    await Future.wait([leaving, opening, leavingAgain]);
    expect(webrtc.enabledOnConnect, hasLength(1));
    expect(viewer.state.status, ViewerStatus.initial);
    expect(viewer.current, isNull);
    expect(webrtc.connected, isFalse);
    webrtc
      ..captureStarted = null
      ..pendingCapture = null;
  });

  testWidgets(
    'Stretch uses the cross-platform video view and fills the viewport',
    (tester) async {
      createViewer(SettingsService());
      await settings.setAspectRatio(AppAspectRatioMode.stretch);
      webrtc.renderer.value = const RTCVideoValue(width: 1920, height: 1080);
      await tester.pumpWidget(
        BlocProvider.value(
          value: viewer,
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const CameraViewScreen(
              args: CameraViewArguments(cameras: cameras, index: 0),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final video = find.byType(RTCVideoView);
      expect(video, findsOneWidget);
      final viewport = find
          .ancestor(of: video, matching: find.byType(GestureDetector))
          .first;
      expect(tester.getRect(video), tester.getRect(viewport));

      webrtc.renderer.value = const RTCVideoValue(
        width: 1920,
        height: 1080,
        rotation: 90,
      );
      await tester.pump();
      expect(tester.getRect(video), tester.getRect(viewport));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('speaker button reflects availability, mute, and save failure', (
    tester,
  ) async {
    final service = FailingAudioSettingsService();
    createViewer(service);
    await tester.pumpWidget(
      BlocProvider.value(
        value: viewer,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: const CameraViewScreen(
            args: CameraViewArguments(cameras: cameras, index: 0),
          ),
        ),
      ),
    );
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(find.byTooltip('No compatible audio available'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_up), findsOneWidget);
    await tester.tap(find.byTooltip('Mute audio'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.volume_mute), findsOneWidget);
    expect(webrtc.enabled, isFalse);

    service.fail = true;
    await tester.tap(find.byTooltip('Enable audio'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not save the audio preference. Please try again.'),
      findsOneWidget,
    );
    expect(settings.state.audioEnabled, isFalse);
    expect(webrtc.enabled, isFalse);

    await viewer.next();
    await tester.pumpAndSettle();
    expect(find.byTooltip('No compatible audio available'), findsOneWidget);
    expect(
      tester.widget<IconButton>(find.byType(IconButton)).onPressed,
      isNull,
    );
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
