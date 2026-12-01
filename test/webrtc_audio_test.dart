import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go2rtcviewer/models/server_account.dart';
import 'package:go2rtcviewer/services/go2rtc_service.dart';
import 'package:go2rtcviewer/services/snapshot_service.dart';
import 'package:go2rtcviewer/services/webrtc_service.dart';
import 'package:go2rtcviewer/utils/dio_utils.dart';

class AudioSignalingService extends Go2rtcService {
  Completer<DioUtilsResponse<String>>? pending;
  Completer<void>? started;

  @override
  Future<DioUtilsResponse<String>> createWebRTCOffer(
    ServerAccount account,
    String streamName,
    String offerSdp,
  ) async {
    started?.complete();
    return pending == null
        ? const DioUtilsResponse(response: 'v=0\r\n')
        : await pending!.future;
  }
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('FlutterWebRTC.Method');
  const peerEvents = 'FlutterWebRTC/peerConnectionEventpeer';
  const textureEvents = 'FlutterWebRTC/Texture1';
  const account = ServerAccount(
    id: 'a',
    url: 'http://camera.local:1984',
    username: '',
    password: '',
  );
  const parameters = <String, Object>{
    'encodings': <Object>[],
    'headerExtensions': <Object>[],
    'codecs': <Object>[],
    'rtcp': <String, Object>{'reducedSize': true},
  };
  final calls = <MethodCall>[];
  late WebRTCService service;
  late AudioSignalingService signaling;
  var audioOffered = true;
  String? blockedMethod;
  late Completer<void> methodStarted;
  late Completer<void> releaseMethod;
  var rejectAnswer = false;

  Map<String, Object> track(String kind) => {
    'id': kind,
    'label': kind,
    'kind': kind,
    'enabled': true,
  };

  Future<void> sendTrack(String kind) async {
    await binding.defaultBinaryMessenger.handlePlatformMessage(
      peerEvents,
      const StandardMethodCodec().encodeSuccessEnvelope({
        'event': 'onTrack',
        'track': track(kind),
        'receiver': {
          'receiverId': kind,
          'track': track(kind),
          'rtpParameters': parameters,
        },
        'streams': [
          {
            'streamId': 'stream',
            'ownerTag': 'peer',
            'audioTracks': audioOffered ? [track('audio')] : <Object>[],
            'videoTracks': [track('video')],
          },
        ],
      }),
      (_) {},
    );
  }

  setUp(() {
    calls.clear();
    audioOffered = true;
    blockedMethod = null;
    methodStarted = Completer<void>();
    releaseMethod = Completer<void>();
    rejectAnswer = false;
    for (final name in [peerEvents, textureEvents]) {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(name),
        (_) async => null,
      );
    }
    binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
      call,
    ) async {
      calls.add(call);
      if (call.method == blockedMethod) {
        methodStarted.complete();
        await releaseMethod.future;
      }
      switch (call.method) {
        case 'createVideoRenderer':
          return {'textureId': 1};
        case 'createPeerConnection':
          return {'peerConnectionId': 'peer'};
        case 'addTransceiver':
          return {
            'direction': 'recvonly',
            'sender': {
              'senderId': 'sender',
              'track': <String, Object>{},
              'rtpParameters': parameters,
              'ownsTrack': false,
            },
            'receiver': {
              'receiverId': 'receiver',
              'track': track('video'),
              'rtpParameters': parameters,
            },
          };
        case 'createOffer':
        case 'getLocalDescription':
          return {'sdp': 'v=0\r\n', 'type': 'offer'};
        case 'getIceGatheringState':
          return {'state': 'complete'};
        case 'setRemoteDescription':
          if (rejectAnswer) throw PlatformException(code: 'invalid-sdp');
          await sendTrack('video');
          if (audioOffered) await sendTrack('audio');
          return null;
        default:
          return null;
      }
    });
    signaling = AudioSignalingService();
    service = WebRTCService(go2rtc: signaling, snapshots: SnapshotService());
  });

  tearDown(() async {
    await service.stop();
    for (final name in [peerEvents, textureEvents, channel.name]) {
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        MethodChannel(name),
        null,
      );
    }
  });

  test(
    'requests audio and applies saved mute before attaching tracks',
    () async {
      final availability = <bool>[];
      service.onAudioAvailableChanged = availability.add;
      service.setAudioEnabled(false);
      await service.connect(account, 'camera');

      final transceivers = calls
          .where((call) => call.method == 'addTransceiver')
          .map((call) => call.arguments as Map);
      expect(transceivers.map((args) => args['mediaType']), ['video', 'audio']);
      expect(
        transceivers.map((args) => args['transceiverInit']['direction']),
        everyElement('recvonly'),
      );
      expect(availability.last, isTrue);

      Iterable<bool> audioEnabledCalls() => calls
          .where((call) => call.method == 'mediaStreamTrackSetEnable')
          .map((call) => (call.arguments as Map)['enabled'] as bool);
      expect(audioEnabledCalls(), [false]);
      service.setAudioEnabled(true);
      await Future<void>.delayed(Duration.zero);
      expect(audioEnabledCalls(), [false, true]);
      await service.stop();
      expect(audioEnabledCalls(), [false, true, false]);
      expect(availability.last, isFalse);
      expect(service.isConnected, isFalse);
      final attached = calls
          .where((call) => call.method == 'videoRendererSetSrcObject')
          .map((call) => call.arguments as Map)
          .where((args) => args['streamId'] == 'stream');
      expect(attached.single['trackId'], 'video');
    },
  );

  test('video-only negotiation leaves audio unavailable', () async {
    audioOffered = false;
    final availability = <bool>[];
    service.onAudioAvailableChanged = availability.add;
    await service.connect(account, 'silent');
    expect(service.isConnected, isTrue);
    expect(availability, isNot(contains(true)));
    expect(
      calls.where((call) => call.method == 'mediaStreamTrackSetEnable'),
      isEmpty,
    );
  });

  for (final method in ['createVideoRenderer', 'createPeerConnection']) {
    test(
      'stopping during $method releases late resources before reopening',
      () async {
        blockedMethod = method;
        final opening = service.connect(account, 'old');
        await methodStarted.future;
        final stopping = service.stop();
        releaseMethod.complete();
        await Future.wait([opening, stopping]);
        expect(service.isConnected, isFalse);
        expect(calls.where((call) => call.method == 'createOffer'), isEmpty);
        expect(
          calls.where((call) => call.method == 'videoRendererDispose'),
          hasLength(1),
        );
        if (method == 'createPeerConnection') {
          expect(
            calls.where((call) => call.method == 'peerConnectionDispose'),
            hasLength(1),
          );
        }

        blockedMethod = null;
        await service.connect(account, 'new');
        expect(service.isConnected, isTrue);
      },
    );
  }

  test(
    'stop cancels signaling and a late answer cannot affect the next peer',
    () async {
      final oldAnswer = Completer<DioUtilsResponse<String>>();
      signaling
        ..pending = oldAnswer
        ..started = Completer<void>();
      final opening = service.connect(account, 'old');
      await signaling.started!.future;
      await service.stop().timeout(const Duration(seconds: 2));
      await opening;
      expect(service.isConnected, isFalse);
      expect(
        calls.where((call) => call.method == 'setRemoteDescription'),
        isEmpty,
      );

      signaling
        ..pending = null
        ..started = null;
      await service.connect(account, 'new');
      oldAnswer.complete(const DioUtilsResponse(response: 'old answer'));
      await Future<void>.delayed(Duration.zero);
      expect(service.isConnected, isTrue);
      expect(
        calls.where((call) => call.method == 'setRemoteDescription'),
        hasLength(1),
      );
    },
  );

  test(
    'a rejected answer releases resources and does not block retry',
    () async {
      rejectAnswer = true;
      await expectLater(
        service.connect(account, 'camera'),
        throwsA(isA<FormatException>()),
      );
      expect(service.isConnected, isFalse);
      expect(
        calls.where((call) => call.method == 'peerConnectionDispose'),
        hasLength(1),
      );
      rejectAnswer = false;
      await service.connect(account, 'camera');
      expect(service.isConnected, isTrue);
    },
  );
}
