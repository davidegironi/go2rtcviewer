/// Snapshot thumbnail: reads the local JPEG saved by SnapshotService.
library;

import 'package:material_ui/material_ui.dart';

import '../services/snapshot_service.dart';

class CameraSnapshot extends StatelessWidget {
  const CameraSnapshot({
    super.key,
    required this.snapshots,
    required this.accountId,
    required this.streamName,
    this.placeholder,
    this.expanded = false,
  });

  final SnapshotService snapshots;
  final String accountId;
  final String streamName;
  final Widget? placeholder;
  final bool expanded;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: snapshots,
    builder: (context, _) {
      final bytes = snapshots.isWeb
          ? snapshots.webSnapshotFor(accountId, streamName)
          : null;
      final file = snapshots.isWeb
          ? null
          : snapshots.fileFor(accountId, streamName);
      final image = bytes != null
          ? Image.memory(
              bytes,
              key: ValueKey(identityHashCode(bytes)),
              fit: expanded ? BoxFit.contain : BoxFit.cover,
            )
          : file != null && file.existsSync()
          ? Image(
              key: ValueKey(file.lastModifiedSync()),
              image: FileImage(file),
              fit: expanded ? BoxFit.contain : BoxFit.cover,
            )
          : placeholder ?? const SizedBox.shrink();
      return ClipRect(
        child: SizedBox(
          width: expanded ? double.infinity : SnapshotSize.width,
          height: expanded ? double.infinity : SnapshotSize.height,
          child: image,
        ),
      );
    },
  );
}

class SnapshotPlaceholder extends StatelessWidget {
  const SnapshotPlaceholder({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    width: SnapshotSize.width,
    height: SnapshotSize.height,
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    child: Center(
      child: Icon(
        Icons.no_photography_outlined,
        semanticLabel: text,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    ),
  );
}

class SnapshotSize {
  static const double width = 112;
  static const double height = 72;
}
