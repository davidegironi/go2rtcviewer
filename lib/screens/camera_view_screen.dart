/// Full-screen WebRTC view with capture, swipe navigation and aspect modes.
library;

import 'package:equatable/equatable.dart';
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
  late final ViewerCubit _viewer;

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
      _viewer.capture();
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
    _close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope<Object?>(
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) _close();
      },
      child: Scaffold(
        appBar: AppBar(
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
                    state.status == ViewerStatus.playing && state.hasAudio;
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
                            await context.read<ViewerCubit>().toggleAudio();
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.audioSaveFailed)),
                            );
                          }
                        },
                );
              },
            ),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<ViewerCubit, ViewerState>(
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
                        onPressed: () => context.read<ViewerCubit>().retry(),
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
              return GestureDetector(
                onHorizontalDragEnd: (details) {
                  final velocity = details.primaryVelocity ?? 0;
                  if (velocity < -100) {
                    context.read<ViewerCubit>().next();
                  } else if (velocity > 100) {
                    context.read<ViewerCubit>().previous();
                  }
                },
                child: _Video(mode: state.aspectRatio),
              );
            },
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
