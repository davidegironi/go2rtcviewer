/// Full-screen WebRTC view with capture, swipe navigation and aspect modes.
library;

import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/camera.dart';
import '../state/viewer/viewer_cubit.dart';
import '../utils/constants.dart';
import '../utils/error_messages.dart';

class CameraViewArguments extends Equatable {
  const CameraViewArguments({required this.cameras, required this.index});

  final List<Camera> cameras;
  final int index;

  @override
  List<Object?> get props => <Object?>[cameras, index];
}

class CameraViewScreen extends StatefulWidget {
  const CameraViewScreen({super.key, required this.args});

  static const String routeName = '/cameraview';

  final CameraViewArguments args;

  @override
  State<CameraViewScreen> createState() => _CameraViewScreenState();
}

class _CameraViewScreenState extends State<CameraViewScreen>
    with WidgetsBindingObserver {
  bool _started = false;
  bool _closed = false;
  bool _isFullScreen = false;
  bool _pinchOccurred = false;
  bool _pinchMessageShown = false;
  double _zoomScale = 1;
  double _panOffsetX = 0;
  double _panOffsetY = 0;
  double _pinchStartDistance = 0;
  double _pinchStartScale = 1;
  final Map<int, Offset> _activePointers = <int, Offset>{};
  late final ViewerCubit _viewer;

  bool get _supportsPinchZoom =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android;

  @override
  void initState() {
    super.initState();
    _viewer = context.read<ViewerCubit>();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_started && mounted) {
        _started = true;
        _viewer.open(widget.args.cameras, widget.args.index);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      if (state == AppLifecycleState.paused && _isFullScreen) {
        unawaited(_setFullScreen(false));
      }
      _viewer.capture();
    }
  }

  Future<void> _setFullScreen(bool enabled) async {
    if (_isFullScreen == enabled) return;
    setState(() {
      _isFullScreen = enabled;
      _activePointers.clear();
      _pinchStartDistance = 0;
      _pinchOccurred = false;
      _zoomScale = 1;
      _panOffsetX = 0;
      _panOffsetY = 0;
    });
    await SystemChrome.setEnabledSystemUIMode(
      enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
    );
  }

  void _beginPinch() {
    if (_activePointers.length < 2) return;
    final points = _activePointers.values.take(2).toList();
    _pinchStartDistance = (points[0] - points[1]).distance;
    _pinchStartScale = _zoomScale;
  }

  void _handlePointerDown(PointerDownEvent event, AppLocalizations l10n) {
    if (_activePointers.isEmpty) {
      _pinchOccurred = false;
      _pinchMessageShown = false;
    }
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length != 2) return;

    _pinchOccurred = true;
    _beginPinch();
    if (!_isFullScreen && _supportsPinchZoom && !_pinchMessageShown) {
      _pinchMessageShown = true;
      final messenger = ScaffoldMessenger.maybeOf(context);
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.zoomFullscreenOnly)));
    }
  }

  void _handlePointerMove(PointerMoveEvent event, BoxConstraints constraints) {
    final previousPosition = _activePointers[event.pointer];
    if (previousPosition == null) return;
    _activePointers[event.pointer] = event.localPosition;
    if (_activePointers.length == 1) {
      if (!_isFullScreen || !_supportsPinchZoom || _zoomScale <= 1.001) {
        return;
      }
      final delta = event.localPosition - previousPosition;
      final maxOffsetX = constraints.maxWidth * (_zoomScale - 1) / 2;
      final maxOffsetY = constraints.maxHeight * (_zoomScale - 1) / 2;
      setState(() {
        _panOffsetX = (_panOffsetX + delta.dx)
            .clamp(-maxOffsetX, maxOffsetX)
            .toDouble();
        _panOffsetY = (_panOffsetY + delta.dy)
            .clamp(-maxOffsetY, maxOffsetY)
            .toDouble();
      });
      return;
    }
    if (!_isFullScreen ||
        !_supportsPinchZoom ||
        _activePointers.length < 2 ||
        _pinchStartDistance == 0) {
      return;
    }

    final points = _activePointers.values.take(2).toList();
    final scale =
        (_pinchStartScale *
                (points[0] - points[1]).distance /
                _pinchStartDistance)
            .clamp(1.0, 4.0)
            .toDouble();
    if (scale != _zoomScale) {
      setState(() {
        _zoomScale = scale;
        if (scale == 1) {
          _panOffsetX = 0;
          _panOffsetY = 0;
        }
      });
    }
  }

  void _handleDoubleTap() {
    if (!_supportsPinchZoom) return;
    if (!_isFullScreen) {
      unawaited(_setFullScreen(true));
      setState(() => _zoomScale = 2);
      return;
    }
    setState(() {
      _zoomScale = _zoomScale > 1.001 ? 1 : 2;
      _panOffsetX = 0;
      _panOffsetY = 0;
    });
  }

  void _handlePointerUp(PointerEvent event) {
    _activePointers.remove(event.pointer);
    if (_activePointers.length >= 2) {
      _beginPinch();
    } else {
      _pinchStartDistance = 0;
    }
    if (_activePointers.isEmpty) {
      scheduleMicrotask(() {
        if (_activePointers.isEmpty) _pinchOccurred = false;
      });
    }
  }

  Future<void> _close() async {
    if (_closed) return;
    _closed = true;
    await _viewer.leave();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (_isFullScreen) {
      unawaited(SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge));
    }
    _close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocListener<ViewerCubit, ViewerState>(
      listener: (context, state) {
        if (state.status == ViewerStatus.connecting && _zoomScale != 1) {
          setState(() {
            _zoomScale = 1;
            _panOffsetX = 0;
            _panOffsetY = 0;
          });
        }
      },
      child: PopScope<Object?>(
        canPop: !_isFullScreen,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) {
            _close();
          } else if (_isFullScreen) {
            unawaited(_setFullScreen(false));
          }
        },
        child: Scaffold(
          appBar: _isFullScreen
              ? null
              : AppBar(
                  title: BlocBuilder<ViewerCubit, ViewerState>(
                    builder: (context, state) => Text(
                      state.total == 0
                          ? l10n.camerasTitle
                          : l10n.cameraPosition(
                              state.index < widget.args.cameras.length
                                  ? widget.args.cameras[state.index].name
                                  : '',
                              state.index + 1,
                              state.total,
                            ),
                    ),
                  ),
                  actions: <Widget>[
                    BlocBuilder<ViewerCubit, ViewerState>(
                      builder: (context, state) {
                        final available =
                            state.status == ViewerStatus.playing &&
                            state.hasAudio;
                        return IconButton(
                          tooltip: !available
                              ? l10n.audioUnavailable
                              : state.audioEnabled
                              ? l10n.muteAudio
                              : l10n.enableAudio,
                          icon: Icon(
                            !available
                                ? Icons.volume_off
                                : state.audioEnabled
                                ? Icons.volume_up
                                : Icons.volume_mute,
                          ),
                          onPressed: !available
                              ? null
                              : () async {
                                  try {
                                    await context
                                        .read<ViewerCubit>()
                                        .toggleAudio();
                                  } catch (_) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(l10n.audioSaveFailed),
                                      ),
                                    );
                                  }
                                },
                        );
                      },
                    ),
                    BlocBuilder<ViewerCubit, ViewerState>(
                      builder: (context, state) => IconButton(
                        tooltip: l10n.enterFullscreen,
                        icon: const Icon(Icons.fullscreen),
                        onPressed: state.status != ViewerStatus.playing
                            ? null
                            : () => unawaited(_setFullScreen(true)),
                      ),
                    ),
                  ],
                ),
          body: SafeArea(
            top: !_isFullScreen,
            bottom: !_isFullScreen,
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                BlocBuilder<ViewerCubit, ViewerState>(
                  builder: (context, state) {
                    if (state.status == ViewerStatus.failure) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(l10n.streamError),
                            if (state.error != null) ...<Widget>[
                              const SizedBox(height: 8),
                              Text(errorMessage(l10n, state.error)),
                            ],
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: () =>
                                  context.read<ViewerCubit>().retry(),
                              child: Text(l10n.retryStream),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(l10n.backToCameras),
                            ),
                          ],
                        ),
                      );
                    }
                    if (state.status != ViewerStatus.playing) {
                      return Center(child: Text(l10n.streamLoading));
                    }
                    return LayoutBuilder(
                      builder: (context, constraints) => GestureDetector(
                        onDoubleTap: _handleDoubleTap,
                        onHorizontalDragEnd: (details) {
                          if (_pinchOccurred ||
                              (_isFullScreen && _zoomScale > 1.001)) {
                            return;
                          }
                          final velocity = details.primaryVelocity ?? 0;
                          if (velocity < -100) {
                            context.read<ViewerCubit>().next();
                          } else if (velocity > 100) {
                            context.read<ViewerCubit>().previous();
                          }
                        },
                        child: Listener(
                          behavior: HitTestBehavior.opaque,
                          onPointerDown: (event) =>
                              _handlePointerDown(event, l10n),
                          onPointerMove: (event) =>
                              _handlePointerMove(event, constraints),
                          onPointerUp: _handlePointerUp,
                          onPointerCancel: _handlePointerUp,
                          child: ClipRect(
                            child: Transform.translate(
                              offset: Offset(_panOffsetX, _panOffsetY),
                              child: Transform.scale(
                                scale: _isFullScreen && _supportsPinchZoom
                                    ? _zoomScale
                                    : 1,
                                child: _Video(mode: state.aspectRatio),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                if (_isFullScreen)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: SafeArea(
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          tooltip: l10n.exitFullscreen,
                          icon: const Icon(
                            Icons.fullscreen_exit,
                            color: Colors.white,
                          ),
                          onPressed: () => unawaited(_setFullScreen(false)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Video extends StatelessWidget {
  const _Video({required this.mode});

  final AppAspectRatioMode mode;

  @override
  Widget build(BuildContext context) {
    final renderer = context.read<ViewerCubit>().renderer;
    return LayoutBuilder(
      builder: (context, constraints) => SizedBox.expand(
        child: mode == AppAspectRatioMode.stretch
            ? ValueListenableBuilder<RTCVideoValue>(
                valueListenable: renderer,
                builder: (context, value, child) => FittedBox(
                  fit: BoxFit.fill,
                  clipBehavior: Clip.hardEdge,
                  child: SizedBox(
                    width: constraints.maxHeight * value.aspectRatio,
                    height: constraints.maxHeight,
                    child: child,
                  ),
                ),
                child: RTCVideoView(renderer),
              )
            : RTCVideoView(
                renderer,
                objectFit: mode == AppAspectRatioMode.cover
                    ? RTCVideoViewObjectFit.RTCVideoViewObjectFitCover
                    : RTCVideoViewObjectFit.RTCVideoViewObjectFitContain,
              ),
      ),
    );
  }
}
