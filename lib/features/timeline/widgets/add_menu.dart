import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import '../../editor/state/active_tool_provider.dart';
import '../../editor/state/editor_tool.dart';
import '../model/clips.dart';
import '../state/timeline_actions.dart';
import 'track_style.dart';

/// What can be added to the timeline. Each new kind makes its track appear.
enum AddItem {
  screen('Screenshot or recording', TrackKind.screen),
  caption('Caption', TrackKind.caption),
  motion('Motion', TrackKind.motion),
  audio('Audio', TrackKind.audio);

  const AddItem(this.label, this.track);

  final String label;
  final TrackKind track;

  /// Captions and sound start at the playhead; screens open the picker;
  /// motion opens the presets.
  void run(WidgetRef ref) {
    final actions = TimelineActions(ref);
    switch (this) {
      case AddItem.screen:
        actions.importMedia();
      case AddItem.caption:
        actions.addCaption();
      case AddItem.motion:
        ref.read(activeToolProvider.notifier).open(EditorTool.motion);
      case AddItem.audio:
        actions.addAudio();
    }
  }
}

/// The + menu in the timeline toolbar.
class AddMenu extends ConsumerWidget {
  const AddMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<AddItem>(
      tooltip: 'Add to the timeline',
      position: PopupMenuPosition.under,
      color: BezelColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: const BorderSide(color: BezelColors.stroke),
      ),
      onSelected: (item) => item.run(ref),
      itemBuilder: (_) => [
        for (final item in AddItem.values)
          PopupMenuItem(
            value: item,
            height: 36,
            child: Row(children: [
              Icon(TrackStyle.of(item.track).icon, size: 15, color: TrackStyle.of(item.track).edge),
              const SizedBox(width: 10),
              Text(item.label, style: BezelType.label),
            ]),
          ),
      ],
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: BezelColors.accentSoft,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.add, size: 15, color: BezelColors.accentLine),
          const SizedBox(width: 5),
          Text('Add',
              style: BezelType.label.copyWith(
                  color: BezelColors.accentLine, fontWeight: FontWeight.w600)),
        ]),
      ),
    );
  }
}
