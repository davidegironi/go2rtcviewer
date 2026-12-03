/// A camera row or tile with a snapshot and the exact stream name.
library;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/camera.dart';
import '../services/snapshot_service.dart';
import 'camera_snapshot.dart';

class CameraListItem extends StatelessWidget {
  const CameraListItem({
    super.key,
    required this.camera,
    required this.snapshots,
    required this.accountId,
    required this.onTap,
    this.tile = false,
  });

  final Camera camera;
  final SnapshotService snapshots;
  final String accountId;
  final VoidCallback? onTap;
  final bool tile;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: tile
        ? InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: ColoredBox(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest,
                    child: CameraSnapshot(
                      snapshots: snapshots,
                      accountId: accountId,
                      streamName: camera.name,
                      expanded: true,
                      placeholder: SnapshotPlaceholder(
                        text: AppLocalizations.of(context).noSnapshot,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    camera.name,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: onTap == null
                        ? TextStyle(color: Theme.of(context).disabledColor)
                        : null,
                  ),
                ),
              ],
            ),
          )
        : ListTile(
            onTap: onTap,
            enabled: onTap != null,
            leading: CameraSnapshot(
              snapshots: snapshots,
              accountId: accountId,
              streamName: camera.name,
              placeholder: SnapshotPlaceholder(
                text: AppLocalizations.of(context).noSnapshot,
              ),
            ),
            title: Text(
              camera.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: onTap == null ? null : const Icon(Icons.chevron_right),
          ),
  );
}
