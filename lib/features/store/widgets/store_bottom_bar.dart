import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/chip_button.dart';
import '../../../core/widgets/floating_surface.dart';
import '../../../core/widgets/icon_tool_button.dart';
import '../state/store_controller.dart';
import '../store_options.dart';

/// Along the bottom, in place of the timeline: add things, the number of
/// screenshots, and the cut lines.
class StoreBottomBar extends StatelessWidget {
  const StoreBottomBar({super.key, required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) => FloatingSurface(
        radius: 14,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Row(children: [
          ChipButton(icon: BezelIcons.device, label: 'Add phone', onTap: () => c.command('addPhone')),
          const SizedBox(width: 6),
          ChipButton(icon: BezelIcons.text, label: 'Add text', onTap: () => c.command('addText')),
          const SizedBox(width: 6),
          ChipButton(icon: BezelIcons.shape, label: 'Add shape', onTap: () => c.command('addCircle')),
          const SizedBox(width: 14),
          Container(width: 1, height: 20, color: BezelColors.stroke),
          const SizedBox(width: 14),
          Text('Screens', style: BezelType.label.copyWith(color: BezelColors.textSecondary)),
          const SizedBox(width: 8),
          IconToolButton(
            icon: BezelIcons.minus, tooltip: 'One screenshot fewer', size: 30,
            onTap: c.count > 1 ? () => c.update('set', {'count': c.count - 1}) : null,
          ),
          SizedBox(width: 26, child: Text('${c.count}', textAlign: TextAlign.center, style: BezelType.mono)),
          IconToolButton(
            icon: BezelIcons.add, tooltip: 'One more screenshot', size: 30,
            onTap: c.count < maxStoreScreens ? () => c.update('set', {'count': c.count + 1}) : null,
          ),
          Text('of $maxStoreScreens', style: BezelType.caption),
          const Spacer(),
          Text('Tap an empty phone to add a screenshot · double-click text to type',
              style: BezelType.caption),
          const SizedBox(width: 14),
          Text('Cut lines', style: BezelType.label),
          const SizedBox(width: 6),
          Switch(value: c.cutLines, onChanged: c.setCutLines),
        ]),
      ),
    );
  }
}
