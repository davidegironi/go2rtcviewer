/// WebRTC session: one PeerConnection at a time, SDP signaling over dio and
/// explicit release of the renderer/tracks when leaving a camera.
library;

import 'dart:async';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../models/server_account.dart';
import '../services/go2rtc_service.dart';
import '../services/snapshot_service.dart';
import '../utils/constants.dart';

class WebRTCService {
  WebRTCService({required this.go2rtc, required this.snapshots});

  final Go2RTCService go2rtc;
  final SnapshotService snapshots;

  RTCPeerConnection? _peer;
  RTCVideoRenderer? _renderer;
  MediaStreamTrack? _videoTrack;
  RTCVideoRenderer? _audioRenderer;
  final List<MediaStreamTrack> _audioTracks = <MediaStreamTrack>[];
  bool _audioEnabled = true;

  void Function(bool available)? onAudioAvailableChanged;

  void setAudioEnabled(bool enabled) {
    _audioEnabled = enabled;
    for (final track in _audioTracks) {
      track.enabled = enabled;
    }
  }

  RTCVideoRenderer get renderer => _renderer ??= RTCVideoRenderer();
  bool get isConnected => _peer != null;

  Future<void> connect(ServerAccount account, String streamName) async {
    // Never leave a previous peer connection running.
    await stop();

    final videoRenderer = renderer;
    await videoRenderer.initialize();
    // Native WebRTC plays remote audio directly; web needs an audio element.
    final audioRenderer = kIsWeb ? RTCVideoRenderer() : null;
    _audioRenderer = audioRenderer;
    await audioRenderer?.initialize();

    final peer = await createPeerConnection(<String, dynamic>{
      'iceServers': <Map<String, dynamic>>[
        <String, dynamic>{
          'urls': <String>[
            'stun:stun.cloudflare.com:3478',
            'stun:stun.l.google.com:19302',
          ],
        },
      ],
    });
    _peer = peer;
    final iceCandidatesReady = Completer<void>();
    peer.onIceConnectionState = (state) {
      developer.log('ICE connection state: $state', name: 'WebRTC');
    };
    peer.onConnectionState = (state) {
      developer.log('Peer connection state: $state', name: 'WebRTC');
    };
    peer.onIceCandidate = (candidate) {
      final candidateSdp = candidate.candidate;
      if (candidateSdp == null || candidateSdp.isEmpty) {
        developer.log('ICE candidate gathering finished', name: 'WebRTC');
        if (!iceCandidatesReady.isCompleted) {
          iceCandidatesReady.complete();
        }
        return;
      }
      final candidateType =
          RegExp(r'\btyp\s+(\w+)').firstMatch(candidateSdp)?.group(1) ??
          'unknown';
      developer.log(
        'Local ICE candidate gathered: $candidateType',
        name: 'WebRTC',
      );
      if (candidateType == 'srflx' && !iceCandidatesReady.isCompleted) {
        developer.log(
          'Server-reflexive ICE candidate is ready for signaling',
          name: 'WebRTC',
        );
        iceCandidatesReady.complete();
      }
    };
    final pendingTracks = <RTCTrackEvent>[];
    var remoteDescriptionSet = false;
    Future<void> attachTrack(RTCTrackEvent event) async {
      if (_peer != peer) return;
      if (event.track.kind == 'video') {
        for (final stream in event.streams) {
          await videoRenderer.setSrcObject(
            stream: stream,
            trackId: event.track.id,
          );
          // A separate web renderer handles audio, including separate streams.
          if (kIsWeb) videoRenderer.muted = true;
        }
      } else if (event.track.kind == 'audio') {
        for (final stream in event.streams) {
          await audioRenderer?.setSrcObject(
            stream: stream,
            trackId: event.track.id,
          );
        }
        if (_peer == peer) onAudioAvailableChanged?.call(true);
      }
    }

    peer.onTrack = (RTCTrackEvent event) {
      if (_peer != peer) return;
      if (event.track.kind == 'video') {
        _videoTrack = event.track;
      } else if (event.track.kind == 'audio') {
        event.track.enabled = _audioEnabled;
        _audioTracks.add(event.track);
      } else {
        return;
      }
      if (remoteDescriptionSet) {
        unawaited(
          attachTrack(event).catchError((Object error, StackTrace stack) {
            developer.log(
              'Unable to attach remote ${event.track.kind} track',
              name: 'WebRTC',
              error: error,
              stackTrace: stack,
            );
          }),
        );
      } else {
        pendingTracks.add(event);
      }
    };

    peer.onIceGatheringState = (state) {
      developer.log('ICE gathering state: $state', name: 'WebRTC');
      if (state == RTCIceGatheringState.RTCIceGatheringStateComplete &&
          !iceCandidatesReady.isCompleted) {
        iceCandidatesReady.complete();
      }
    };

    await peer.addTransceiver(
      kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
      init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
    );
    await peer.addTransceiver(
      kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
      init: RTCRtpTransceiverInit(direction: TransceiverDirection.RecvOnly),
    );
    final offer = await peer.createOffer();
    await peer.setLocalDescription(offer);
    try {
      if (await peer.getIceGatheringState() !=
          RTCIceGatheringState.RTCIceGatheringStateComplete) {
        await iceCandidatesReady.future.timeout(const Duration(seconds: 15));
      }
    } on TimeoutException {
      developer.log(
        'No usable ICE candidate was gathered within 15 seconds',
        name: 'WebRTC',
      );
      await stop();
      throw const WebRTCFailure(AppErrorCode.webrtcFailed);
    }
    final localDescription = await peer.getLocalDescription();
    final offerSdp = localDescription?.sdp;
    if (offerSdp == null || offerSdp.isEmpty) {
      await stop();
      throw const WebRTCFailure(AppErrorCode.webrtcFailed);
    }
    developer.log('Local offer SDP: ${_sdpSummary(offerSdp)}', name: 'WebRTC');

    final result = await go2rtc.createWebRTCOffer(
      account,
      streamName,
      offerSdp,
    );
    if (result.error != null ||
        result.response == null ||
        result.response!.isEmpty) {
      final code = result.error ?? AppErrorCode.webrtcFailed;
      developer.log(
        'go2rtc WebRTC signaling failed with code: $code',
        name: 'WebRTC',
      );
      await stop();
      throw WebRTCFailure(code);
    }
    final answerSdp = result.response!;
    final answerSummary = _sdpSummary(answerSdp);
    developer.log('go2rtc answer SDP: $answerSummary', name: 'WebRTC');
    try {
      await peer.setRemoteDescription(
        RTCSessionDescription(answerSdp, 'answer'),
      );
    } catch (error, stackTrace) {
      Error.throwWithStackTrace(
        FormatException('Remote SDP rejected ($answerSummary): $error'),
        stackTrace,
      );
    }
    // Windows registers native remote streams before setRemoteDescription completes.
    remoteDescriptionSet = true;
    for (final event in pendingTracks) {
      await attachTrack(event);
    }
  }

  String _sdpSummary(String sdp) {
    final lines = sdp.split(RegExp(r'\r?\n'));
    final sections = <List<String>>[];
    var sessionLines = <String>[];
    for (final line in lines) {
      if (line.startsWith('m=')) {
        sections.add(<String>[line]);
      } else if (sections.isEmpty) {
        sessionLines.add(line);
      } else {
        sections.last.add(line);
      }
    }
    final media = sections
        .map((section) {
          final fields = section.first.split(RegExp(r'\s+'));
          String value(String prefix) => section
              .firstWhere(
                (line) => line.startsWith(prefix),
                orElse: () => '$prefix-',
              )
              .substring(prefix.length);
          final direction = const <String>[
            'a=recvonly',
            'a=sendonly',
            'a=sendrecv',
            'a=inactive',
          ].firstWhere(section.contains, orElse: () => 'direction-');
          return '${fields[0]}/${fields.length > 2 ? fields[2] : '-'}'
              ':port=${fields.length > 1 ? fields[1] : '-'}'
              ':mid=${value('a=mid:')}'
              ':${direction.replaceFirst('a=', '')}'
              ':ice=${section.any((line) => line.startsWith('a=ice-ufrag:')) && section.any((line) => line.startsWith('a=ice-pwd:'))}'
              ':rtcpMux=${section.contains('a=rtcp-mux')}'
              ':candidates=${section.where((line) => line.startsWith('a=candidate:')).length}';
        })
        .join(',');
    final crlfCount = RegExp(r'\r\n').allMatches(sdp).length;
    final bareLfCount = RegExp(r'(?<!\r)\n').allMatches(sdp).length;
    return 'version=${lines.isNotEmpty && lines.first == 'v=0'}, '
        'media=[$media], '
        'sessionGroups=${sessionLines.where((line) => line.startsWith('a=group:')).length}, '
        'fingerprints=${lines.where((line) => line.startsWith('a=fingerprint:')).length}, '
        'candidates=${lines.where((line) => line.startsWith('a=candidate:')).length}, '
        'lineEndings=crlf:$crlfCount,bareLf:$bareLfCount, '
        'containsNul=${sdp.contains('\u0000')}, '
        'characters=${sdp.length}';
  }

  Future<void> capture(ServerAccount account, String streamName) =>
      snapshots.capture(_videoTrack, account, streamName);

  Future<void> stop() async {
    final peer = _peer;
    final videoRenderer = _renderer;
    final audioRenderer = _audioRenderer;
    for (final track in _audioTracks) {
      track.enabled = false;
    }
    _audioTracks.clear();
    onAudioAvailableChanged?.call(false);
    _audioRenderer = null;
    _peer = null;
    _videoTrack = null;
    _renderer = null;
    if (peer == null && videoRenderer == null && audioRenderer == null) return;
    if (audioRenderer != null) {
      try {
        await audioRenderer.setSrcObject();
      } catch (error, stackTrace) {
        developer.log(
          'Unable to detach remote audio',
          name: 'WebRTC',
          error: error,
          stackTrace: stackTrace,
        );
      }
      try {
        await audioRenderer.dispose();
      } catch (error, stackTrace) {
        developer.log(
          'Unable to dispose remote audio renderer',
          name: 'WebRTC',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
    try {
      await videoRenderer?.setSrcObject();
    } catch (_) {}
    try {
      await peer?.close();
      await peer?.dispose();
    } catch (_) {}
    try {
      await videoRenderer?.dispose();
    } catch (_) {}
  }
}

class WebRTCFailure implements Exception {
  const WebRTCFailure(this.code);

  final AppErrorCode code;
}
