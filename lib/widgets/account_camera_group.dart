/// One go2rtc account section inside the camera list.
library;

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../models/camera.dart';
import '../models/server_account.dart';
import '../services/snapshot_service.dart';
import '../state/cameras/cameras_cubit.dart';
import '../utils/constants.dart';
import 'camera_list_item.dart';
import 'connection_status.dart';

class AccountCameraGroup extends StatelessWidget {
  const AccountCameraGroup({
    super.key,
    required this.account,
    required this.state,
    required this.cameras,
    required this.snapshots,
    required this.onOpen,
    required this.onRetry,
    this.emptyMessage,
    this.viewMode = CameraViewMode.list,
  });

  final ServerAccount account;
  final CamerasState state;
  final List<Camera> cameras;
  final SnapshotService snapshots;
  final void Function(int index) onOpen;
  final VoidCallback onRetry;
  final String? emptyMessage;
  final CameraViewMode viewMode;

  Widget _cameraItem(int index, CameraLoadStatus status) => CameraListItem(
    camera: cameras[index],
    snapshotFile: snapshots.isSupported
        ? snapshots.fileFor(account.id, cameras[index].name)
        : null,
    onTap: status.status == AppAccountStatus.ok ? () => onOpen(index) : null,
    tile: viewMode != CameraViewMode.list,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final status =
        state.statuses[account.id] ??
        const CameraLoadStatus(AppAccountStatus.unknown);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          color: Theme.of(context).colorScheme.secondaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  account.url,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 2),
                Row(
                  children: <Widget>[
                    ConnectionStatus(
                      status: status.status,
                      error: status.error,
                    ),
                    if (status.status == AppAccountStatus.error ||
                        status.status == AppAccountStatus.noConnection)
                      TextButton(onPressed: onRetry, child: Text(l10n.retry)),
                  ],
                ),
              ],
            ),
          ),
        ),
        if (status.status == AppAccountStatus.loading)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          ),
        if (status.status == AppAccountStatus.ok && cameras.isEmpty)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(emptyMessage ?? l10n.noStreams),
          )
        else if (viewMode == CameraViewMode.list)
          for (var i = 0; i < cameras.length; i++) _cameraItem(i, status)
        else if (cameras.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) {
              final targetWidth = switch (viewMode) {
                CameraViewMode.smallTiles => 160.0,
                CameraViewMode.mediumTiles => 240.0,
                CameraViewMode.largeTiles => 360.0,
                CameraViewMode.list => 160.0,
              };
              const spacing = 8.0;
              final columns = math.max(
                1,
                ((constraints.maxWidth + spacing) / (targetWidth + spacing))
                    .floor(),
              );
              final width =
                  (constraints.maxWidth - spacing * (columns - 1)) / columns;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: <Widget>[
                  for (var i = 0; i < cameras.length; i++)
                    SizedBox(width: width, child: _cameraItem(i, status)),
                ],
              );
            },
          ),
        const SizedBox(height: 8),
      ],
    );
  }
}
