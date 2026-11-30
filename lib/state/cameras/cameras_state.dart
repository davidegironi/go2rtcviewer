part of 'cameras_cubit.dart';

class CameraLoadStatus extends Equatable {
  const CameraLoadStatus(this.status, {this.error});

  final AppAccountStatus status;
  final AppErrorCode? error;

  @override
  List<Object?> get props => <Object?>[status, error];
}

class CamerasState extends Equatable {
  const CamerasState({
    this.accounts = const <ServerAccount>[],
    this.streams = const <String, List<String>>{},
    this.statuses = const <String, CameraLoadStatus>{},
  });

  final List<ServerAccount> accounts;
  final Map<String, List<String>> streams;
  final Map<String, CameraLoadStatus> statuses;

  CamerasState copyWith({
    List<ServerAccount>? accounts,
    Map<String, List<String>>? streams,
    Map<String, CameraLoadStatus>? statuses,
  }) => CamerasState(
    accounts: accounts ?? this.accounts,
    streams: streams ?? this.streams,
    statuses: statuses ?? this.statuses,
  );

  @override
  List<Object?> get props => <Object?>[accounts, streams, statuses];
}
