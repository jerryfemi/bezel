import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/icon_tool_button.dart';
import '../../../core/widgets/pressable.dart';

/// The + and trash buttons at the end of a library row. They fade in on
/// hover, and take no taps while hidden.
class AssetTileButtons extends StatelessWidget {
  const AssetTileButtons({
    super.key,
    required this.visible,
    required this.onAdd,
    required this.onRemove,
  });

  final bool visible;

  /// Null hides the + button (sounds are added with a tap).
  final VoidCallback? onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !visible,
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 120),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          if (onAdd != null)
            IconToolButton(icon: BezelIcons.add, tooltip: 'Add after the last clip', onTap: onAdd, size: 26),
          IconToolButton(icon: BezelIcons.delete, tooltip: 'Remove from media', onTap: onRemove, size: 26),
        ]),
      ),
    );
  }
}

/// Shown under a row whose file is on the timeline, before removing it.
class RemoveConfirm extends StatelessWidget {
  const RemoveConfirm({
    super.key,
    required this.clips,
    required this.onCancel,
    required this.onRemove,
  });

  final int clips;
  final VoidCallback onCancel;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final what = clips == 1 ? 'its clip' : 'its $clips clips';
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 8),
      child: Row(children: [
        Expanded(child: Text('This also removes $what from the timeline.', style: BezelType.caption)),
        const SizedBox(width: 8),
        _TextButton(label: 'Cancel', color: BezelColors.textSecondary, onTap: onCancel),
        _TextButton(label: 'Remove', color: BezelColors.danger, onTap: onRemove),
      ]),
    );
  }
}

class _TextButton extends StatelessWidget {
  const _TextButton({required this.label, required this.color, required this.onTap});

  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: label,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Text(label, style: BezelType.label.copyWith(color: color)),
      ),
    );
  }
}
