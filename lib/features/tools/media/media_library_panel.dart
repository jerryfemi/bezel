import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../timeline/model/media_asset.dart';
import '../../timeline/state/assets_provider.dart';
import '../../timeline/state/timeline_actions.dart';
import 'add_file_button.dart';
import 'asset_tile.dart';
import 'library_hint.dart';

/// The Media panel: every screenshot and recording in the project. Adding a
/// file only puts it here; tap it to use it.
class MediaLibraryPanel extends ConsumerStatefulWidget {
  const MediaLibraryPanel({super.key});

  @override
  ConsumerState<MediaLibraryPanel> createState() => _MediaLibraryPanelState();
}

class _MediaLibraryPanelState extends ConsumerState<MediaLibraryPanel> {
  bool _busy = false;

  Future<void> _add() async {
    setState(() => _busy = true);
    try {
      await TimelineActions(ref).importMedia();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final files = ref
        .watch(assetsProvider)
        .values
        .where((a) => a.kind != AssetKind.audio)
        .toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      AddFileButton(label: 'Add screenshot or recording', onTap: _add, busy: _busy),
      const SizedBox(height: 10),
      if (files.isNotEmpty) ...[
        const LibraryHint('Tap a file to show it on the device, or + to add it after the last clip.'),
        const SizedBox(height: 10),
      ],
      for (final asset in files.reversed) AssetTile(key: ValueKey(asset.id), asset: asset),
    ]);
  }
}
