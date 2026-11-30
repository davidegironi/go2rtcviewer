/// A camera row: snapshot thumbnail on the left, exact stream name on the right.
library;

import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/camera.dart';
import 'camera_snapshot.dart';

class CameraListItem extends StatelessWidget {
  const CameraListItem({
    super.key,
    required this.camera,
    required this.snapshotFile,
    required this.onTap,
  });

  final Camera camera;
  final File? snapshotFile;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      onTap: onTap,
      enabled: onTap != null,
      leading: CameraSnapshot(
        file: snapshotFile,
        placeholder: SnapshotPlaceholder(
          text: AppLocalizations.of(context).noSnapshot,
        ),
      ),
      title: Text(camera.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
    ),
  );
}
