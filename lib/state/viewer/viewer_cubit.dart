/// WebRTC camera view: one connection at a time, swipe navigation inside the
/// current account and snapshot capture before every switch/leave.
library;

import 'dart:async';
import 'dart:developer' as developer;

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import '../../models/app_settings.dart';
import '../../models/camera.dart';
import '../../services/account_service.dart';
import '../../services/snapshot_service.dart';
import '../../services/webrtc_service.dart';
import '../../state/settings/settings_cubit.dart';
import '../../utils/constants.dart';

part 'viewer_state.dart';

class ViewerCubit extends Cubit<ViewerState> {
  ViewerCubit({
    required this.webrtc,
    required this.accounts,
    required this.snapshots,
    required this.settings,
  }) : super(
         ViewerState(
           aspectRatio: settings.state.aspectRatio,
           audioEnabled: settings.state.audioEnabled,
         ),
       ) {
    webrtc.setAudioEnabled(settings.state.audioEnabled);
    webrtc.onAudioAvailableChanged = (available) {
      if (!isClosed) emit(state.copyWith(hasAudio: available));
    };
    _settingsSubscription = settings.stream.listen(_applySettings);
  }

  final WebRTCService webrtc;
  final AccountService accounts;
  final SnapshotService snapshots;
  final SettingsCubit settings;

  StreamSubscription<dynamic>? _settingsSubscription;
  List<Camera> _cameras = <Camera>[];
  int _index = 0;
  int _request = 0;
  Future<void>? _leaving;

  RTCVideoRenderer get renderer => webrtc.renderer;

  Camera? get current =>
      (_index >= 0 && _index < _cameras.length) ? _cameras[_index] : null;

  void _applySettings(AppSettings value) {
    webrtc.setAudioEnabled(value.audioEnabled);
    if (!isClosed) {
      emit(
        state.copyWith(
          aspectRatio: value.aspectRatio,
          audioEnabled: value.audioEnabled,
        ),
      );
    }
  }

  Future<void> open(List<Camera> cameras, int index) async {
    final request = ++_request;
    await _leaving;
    if (isClosed || request != _request) return;
    _cameras = cameras;
    await _show(index, captureCurrent: false);
  }

  Future<void> next() => _show(_index + 1);

  Future<void> previous() => _show(_index - 1);

  Future<void> _show(int index, {bool captureCurrent = true}) async {
    if (_leaving != null || index < 0 || index >= _cameras.length) return;
    final camera = _cameras[index];
    final account = accounts.byId(camera.accountId);
    if (account == null) return;
    final request = ++_request;

    final previousCamera = current;
    final previousAccount = previousCamera == null
        ? null
        : accounts.byId(previousCamera.accountId);
    if (captureCurrent &&
        webrtc.isConnected &&
        previousCamera != null &&
        previousAccount != null) {
      await webrtc.capture(previousAccount, previousCamera.name);
    }

    if (isClosed || request != _request) return;
    _index = index;
    emit(
      state.copyWith(
        status: ViewerStatus.connecting,
        clearError: true,
        hasAudio: false,
        index: index,
        total: _cameras.length,
        aspectRatio: settings.state.aspectRatio,
      ),
    );

    try {
      await webrtc.connect(account, camera.name);
      if (!isClosed && request == _request) {
        emit(state.copyWith(status: ViewerStatus.playing));
      }
    } on WebRTCFailure catch (failure) {
      developer.log(
        'WebRTC connection failed with code: ${failure.code}',
        name: 'ViewerCubit',
      );
      if (!isClosed && request == _request) {
        emit(state.copyWith(status: ViewerStatus.failure, error: failure.code));
      }
    } catch (error, stackTrace) {
      developer.log(
        'WebRTC connection threw ${error.runtimeType}: $error',
        name: 'ViewerCubit',
        error: error,
        stackTrace: stackTrace,
      );
      if (!isClosed && request == _request) {
        emit(
          state.copyWith(
            status: ViewerStatus.failure,
            error: AppErrorCode.webrtcFailed,
          ),
        );
      }
    }
  }

  Future<void> retry() => _show(_index, captureCurrent: false);

  Future<void> toggleAudio() async {
    if (state.status != ViewerStatus.playing || !state.hasAudio) return;
    await settings.setAudioEnabled(!state.audioEnabled);
    _applySettings(settings.state);
  }

  Future<void> capture() async {
    final camera = current;
    final account = camera == null ? null : accounts.byId(camera.accountId);
    if (camera == null || account == null) return;
    await webrtc.capture(account, camera.name);
    if (!isClosed) {
      emit(state.copyWith(snapshotVersion: state.snapshotVersion + 1));
    }
  }

  // Called when leaving the view: save the last frame and release resources.
  // The cubit itself stays open so it can be reused by the next camera view.
  Future<void> leave() {
    _request++;
    if (_leaving != null) return _leaving!;
    return _leaving = _leave();
  }

  Future<void> _leave() async {
    try {
      final camera = current;
      final account = camera == null ? null : accounts.byId(camera.accountId);
      if (camera != null && account != null && webrtc.isConnected) {
        await webrtc.capture(account, camera.name);
      }
      await webrtc.stop();
      _cameras = <Camera>[];
      _index = 0;
      if (!isClosed) {
        emit(
          ViewerState(
            aspectRatio: settings.state.aspectRatio,
            audioEnabled: settings.state.audioEnabled,
          ),
        );
      }
    } finally {
      _leaving = null;
    }
  }

  @override
  Future<void> close() async {
    await leave();
    webrtc.onAudioAvailableChanged = null;
    await _settingsSubscription?.cancel();
    await super.close();
  }
}
