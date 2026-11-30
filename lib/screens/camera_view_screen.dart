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
import '../widgets/app_drawer.dart';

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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_started && mounted) {
        _started = true;
        context.read<ViewerCubit>().open(
          widget.args.cameras,
          widget.args.index,
        );
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      context.read<ViewerCubit>().capture();
    }
  }

  Future<void> _close() async {
    if (_closed) return;
    _closed = true;
    await context.read<ViewerCubit>().leave();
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
        endDrawer: const AppDrawer(),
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
          actions: const <Widget>[MenuButton()],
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
            ? ClipRect(child: Texture(textureId: renderer.textureId ?? 0))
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
