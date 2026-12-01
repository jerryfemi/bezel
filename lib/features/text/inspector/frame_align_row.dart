import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/widgets/icon_tool_button.dart';
import '../../editor/state/scene_provider.dart';
import '../state/text_actions.dart';
import '../state/text_selection.dart';

/// Lines a box up with the frame: left, centre or right, and top, middle or
/// bottom, keeping a small margin at the edges.
class FrameAlignRow extends ConsumerWidget {
  const FrameAlignRow({super.key, required this.target});

  final TextRef target;

  static const _margin = 0.05;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    void place({double? x, double? y}) {
      final scene = ref.read(sceneControllerProvider);
      Rect? rect;
      for (final b in scene?.textBounds.value ?? const []) {
        if (b.clipId == target.clipId && b.boxId == target.boxId) rect = b.rect;
      }
      if (rect == null) return;
      final w = rect.width, h = rect.height;
      double to(double? at, double now, double size) {
        if (at == null) return now;
        if (at <= 0) return _margin;
        if (at >= 1) return 1 - _margin - size;
        return 0.5 - size / 2;
      }

      TextActions(ref).moveTo(target, to(x, rect.left, w), to(y, rect.top, h));
    }

    Widget button(IconData icon, String tip, VoidCallback onTap) =>
        IconToolButton(icon: icon, tooltip: tip, size: 32, onTap: onTap);

    return Row(children: [
      button(Icons.align_horizontal_left, 'Left', () => place(x: 0)),
      button(Icons.align_horizontal_center, 'Centre', () => place(x: 0.5)),
      button(Icons.align_horizontal_right, 'Right', () => place(x: 1)),
      const Spacer(),
      button(Icons.align_vertical_top, 'Top', () => place(y: 0)),
      button(Icons.align_vertical_center, 'Middle', () => place(y: 0.5)),
      button(Icons.align_vertical_bottom, 'Bottom', () => place(y: 1)),
    ]);
  }
}
