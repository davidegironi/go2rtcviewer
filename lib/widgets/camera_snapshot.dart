/// Snapshot thumbnail: reads the local JPEG saved by SnapshotService.
library;

import 'dart:io';

import 'package:material_ui/material_ui.dart';

class CameraSnapshot extends StatelessWidget {
  const CameraSnapshot({
    super.key,
    required this.file,
    this.placeholder,
    this.expanded = false,
  });

  final File? file;
  final Widget? placeholder;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final image = file;
    if (image != null && image.existsSync()) {
      return ClipRect(
        child: SizedBox(
          width: expanded ? double.infinity : SnapshotSize.width,
          height: expanded ? double.infinity : SnapshotSize.height,
          child: Image(
            key: ValueKey(image.lastModifiedSync()),
            image: FileImage(image),
            fit: expanded ? BoxFit.contain : BoxFit.cover,
          ),
        ),
      );
    }
    return placeholder ?? const SizedBox.shrink();
  }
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
