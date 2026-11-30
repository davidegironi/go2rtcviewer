part of 'viewer_cubit.dart';

enum ViewerStatus { initial, connecting, playing, failure }

class ViewerState extends Equatable {
  const ViewerState({
    this.status = ViewerStatus.initial,
    this.error,
    this.index = 0,
    this.total = 0,
    required this.aspectRatio,
    this.snapshotVersion = 0,
    this.hasAudio = false,
    this.audioEnabled = true,
  });

  final ViewerStatus status;
  final AppErrorCode? error;
  final int index;
  final int total;
  final AppAspectRatioMode aspectRatio;
  final int snapshotVersion;
  final bool hasAudio;
  final bool audioEnabled;

  ViewerState copyWith({
    ViewerStatus? status,
    AppErrorCode? error,
    bool clearError = false,
    int? index,
    int? total,
    AppAspectRatioMode? aspectRatio,
    int? snapshotVersion,
    bool? hasAudio,
    bool? audioEnabled,
  }) => ViewerState(
    status: status ?? this.status,
    error: clearError ? null : (error ?? this.error),
    index: index ?? this.index,
    total: total ?? this.total,
    aspectRatio: aspectRatio ?? this.aspectRatio,
    snapshotVersion: snapshotVersion ?? this.snapshotVersion,
    hasAudio: hasAudio ?? this.hasAudio,
    audioEnabled: audioEnabled ?? this.audioEnabled,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    error,
    index,
    total,
    aspectRatio,
    snapshotVersion,
    hasAudio,
    audioEnabled,
  ];
}
