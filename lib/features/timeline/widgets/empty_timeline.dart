import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/chip_button.dart';
import '../model/media_asset.dart';
import '../state/timeline_actions.dart';
import 'add_menu.dart';
import 'track_style.dart';

/// A new project's timeline: one short row offering the first thing to add.
/// Files dragged from the Media or Audio panel can be dropped here too.
class EmptyTimeline extends ConsumerWidget {
  const EmptyTimeline({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DragTarget<MediaAsset>(
      onAcceptWithDetails: (d) => TimelineActions(ref).placeAsset(d.data, at: 0),
      builder: (context, candidates, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: TrackStyle.emptyHeight,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: candidates.isEmpty ? const Color(0x08FFFFFF) : BezelColors.accentSoft,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: candidates.isEmpty ? Colors.transparent : BezelColors.accentLine),
        ),
        child: Row(children: [
          Text('Nothing here yet. Add',
              style: BezelType.label.copyWith(color: BezelColors.textSecondary)),
          const SizedBox(width: 10),
          for (final item in AddItem.values) ...[
            ChipButton(
              icon: TrackStyle.of(item.track).icon,
              label: item == AddItem.screen ? 'Screen' : item.label,
              onTap: () => item.run(ref),
            ),
            const SizedBox(width: 6),
          ],
        ]),
      ),
    );
  }
}
