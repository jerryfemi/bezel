import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../core/widgets/floating_surface.dart';
import '../../export/state/export_provider.dart';
import '../state/active_tool_provider.dart';
import '../state/editor_tool.dart';
import '../state/scene_commands.dart';
import '../state/scene_provider.dart';
import 'rail_button.dart';
import '../../text/state/text_selection.dart';

/// The left rail: one button per tool (its panel opens beside the rail),
/// then the Move toggle. The video's shape is in the right panel.
class ToolRail extends ConsumerWidget {
  const ToolRail({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(activeToolProvider);
    final placing = ref.watch(textPlacingProvider);
    final moving =
        ref.watch(sceneInteractionModeProvider) == SceneInteractionMode.move;

    final toggleMove = SceneCommands(ref).toggleMove;

    return FloatingSurface(
      radius: 14,
      padding: const EdgeInsets.all(6),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final tool in EditorTool.values)
            RailButton(
              icon: tool.icon,
              label: tool.label,
              selected: tool == EditorTool.text ? placing : tool == active,
              tooltip:
                  '${tool.label}  ·  ${EditorTool.values.indexOf(tool) + 1}',
              onTap: () {
                ref.read(exportSheetOpenProvider.notifier).state = false;
                ref.read(activeToolProvider.notifier).toggle(tool);
              },
            ),
          Container(
            height: 1,
            width: 28,
            color: BezelColors.stroke,
            margin: const EdgeInsets.symmetric(vertical: 6),
          ),
          Tooltip(
            message: moving
                ? 'Back to turning the device  ·  M'
                : 'Move the device  ·  M',
            waitDuration: const Duration(milliseconds: 400),
            child: RailButton(
              icon: BezelIcons.move,
              label: 'Move',
              selected: moving,
              onTap: toggleMove,
            ),
          ),
        ],
      ),
    );
  }
}
