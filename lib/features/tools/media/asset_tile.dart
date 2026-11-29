import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/pressable.dart';
import '../../motion/widgets/format_time.dart';
import '../../timeline/model/media_asset.dart';
import '../../timeline/state/tracks_provider.dart';
import 'asset_thumb.dart';
import 'asset_tile_buttons.dart';
import 'library_actions.dart';
import 'screen_media_provider.dart';

/// One file in the Media or Audio panel. A tap puts a screenshot or
/// recording on the device (a sound goes in at the playhead); + adds it after
/// the last clip; drag drops it anywhere on the timeline.
class AssetTile extends ConsumerStatefulWidget {
  const AssetTile({super.key, required this.asset});

  final MediaAsset asset;

  @override
  ConsumerState<AssetTile> createState() => _AssetTileState();
}

class _AssetTileState extends ConsumerState<AssetTile> {
  bool _hover = false;
  bool _confirming = false;

  void _remove() {
    final actions = LibraryActions(ref);
    if (actions.clipsUsing(widget.asset) == 0) return actions.remove(widget.asset);
    setState(() => _confirming = true);
  }

  @override
  Widget build(BuildContext context) {
    final asset = widget.asset;
    final isAudio = asset.kind == AssetKind.audio;
    final inUse = ref.watch(tracksProvider.select((t) =>
        [...t.screens, ...t.audio].where((c) => c.assetId == asset.id).length));
    // The file the device shows right now gets the accent ring.
    final onScreen = !isAudio && ref.watch(screenTargetProvider.select((c) => c?.assetId == asset.id));
    final kind = switch (asset.kind) {
      AssetKind.image => 'Image',
      AssetKind.video => formatClipTime(asset.duration ?? 0),
      AssetKind.audio => formatClipTime(asset.duration ?? 0),
    };
    final status = onScreen ? 'On the device' : inUse > 0 ? 'On the timeline' : null;
    // Without a mouse there is no hover, so the buttons always show.
    final showButtons = _hover || !RendererBinding.instance.mouseTracker.mouseIsConnected;

    final row = AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: onScreen ? BezelColors.accentSoft : _hover ? BezelColors.hover : null,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: onScreen ? BezelColors.accentLine : Colors.transparent),
      ),
      child: Row(children: [
        AssetThumb(asset: asset),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(asset.name,
                style: BezelType.label, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 3),
            Text(status == null ? kind : '$kind · $status', style: BezelType.caption),
          ]),
        ),
        AssetTileButtons(
          visible: showButtons && !_confirming,
          onAdd: isAudio ? null : () => LibraryActions(ref).append(asset),
          onRemove: _remove,
        ),
      ]),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedSize(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Draggable<MediaAsset>(
            data: asset,
            dragAnchorStrategy: pointerDragAnchorStrategy,
            feedback: AssetDragChip(asset: asset),
            childWhenDragging: Opacity(opacity: 0.4, child: row),
            child: Pressable(
              onTap: () => LibraryActions(ref).use(asset),
              label: isAudio ? 'Add ${asset.name} at the playhead' : 'Show ${asset.name} on the device',
              pressedScale: 0.98,
              child: row,
            ),
          ),
          if (_confirming)
            RemoveConfirm(
              clips: inUse,
              onCancel: () => setState(() => _confirming = false),
              onRemove: () => LibraryActions(ref).remove(asset),
            ),
        ]),
      ),
    );
  }
}
