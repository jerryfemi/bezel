import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../timeline/model/media_asset.dart';

/// A file's small preview in the library.
class AssetThumb extends StatelessWidget {
  const AssetThumb({super.key, required this.asset});

  final MediaAsset asset;

  @override
  Widget build(BuildContext context) {
    final isAudio = asset.kind == AssetKind.audio;
    // Images show from their blob URL; a video shows its first filmstrip
    // frame, which arrives as a data URL.
    final Widget? image = switch (asset.kind) {
      AssetKind.image => Image.network(asset.url, fit: BoxFit.cover),
      AssetKind.video when asset.filmstrip.isNotEmpty => Image.memory(
          UriData.parse(asset.filmstrip.first).contentAsBytes(),
          fit: BoxFit.cover,
          gaplessPlayback: true),
      _ => null,
    };
    return Container(
      width: isAudio ? 36 : 24,
      height: isAudio ? 36 : 48,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: isAudio ? const Color(0xFF173A24) : const Color(0xFF26262B),
        borderRadius: BorderRadius.circular(5),
      ),
      child: image ??
          Icon(isAudio ? BezelIcons.audio : BezelIcons.screenClip,
              size: 14, color: isAudio ? const Color(0xFF52C77E) : BezelColors.textTertiary),
    );
  }
}

/// What follows the pointer while dragging a file to the timeline.
class AssetDragChip extends StatelessWidget {
  const AssetDragChip({super.key, required this.asset});

  final MediaAsset asset;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 220),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: BezelColors.surfaceRaised,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: BezelColors.accentLine),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 20, offset: Offset(0, 8))],
        ),
        child: Text(asset.name,
            style: BezelType.label, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
    );
  }
}
