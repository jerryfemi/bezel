import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../editor/state/scene_provider.dart';
import '../../timeline/state/tracks_provider.dart';
import '../model/text_box.dart';
import '../state/text_selection.dart';
import 'text_box_frame.dart';
import 'text_guides.dart';
import 'text_placer.dart';

/// Everything about text over the 3D view: a frame per box drawn in the
/// scene (to select, move, resize and type in it), the snap lines, and the
/// click-to-place layer while the Text tool is on.
class TextLayer extends ConsumerWidget {
  const TextLayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scene = ref.watch(sceneControllerProvider);
    if (scene == null) return const SizedBox.shrink();
    final placing = ref.watch(textPlacingProvider);
    final captions = ref.watch(tracksProvider.select((t) => t.captions));

    TextBox? boxOf(String clipId, String boxId) {
      for (final c in captions) {
        if (c.id == clipId) return c.spec.box(boxId);
      }
      return null;
    }

    return LayoutBuilder(builder: (context, constraints) {
      final frame = constraints.biggest;
      return ValueListenableBuilder(
        valueListenable: scene.textBounds,
        builder: (context, bounds, _) => Stack(children: [
          const Positioned.fill(child: TextGuides()),
          for (final b in bounds)
            if (boxOf(b.clipId, b.boxId) case final box?)
              TextBoxFrame(
                key: ValueKey('${b.clipId}/${b.boxId}'),
                bounds: b,
                box: box,
                frame: frame,
                others: [
                  for (final o in bounds)
                    if (o.boxId != b.boxId || o.clipId != b.clipId) o.rect,
                ],
              ),
          if (placing) Positioned.fill(child: TextPlacer(frame: frame)),
        ]),
      );
    });
  }
}
