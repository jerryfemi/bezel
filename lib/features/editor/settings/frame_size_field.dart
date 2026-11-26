import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import '../../export/export_settings.dart';
import '../state/frame_shape.dart';

/// The video's shape as one dropdown (16:9 ⌄) with its pixel size beside it.
class FrameSizeField extends ConsumerWidget {
  const FrameSizeField({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(frameShapeProvider);
    final (w, h) = const ExportSettings().sizeFor(current);
    return Row(children: [
      Expanded(
        child: PopupMenuButton<FrameShape>(
          tooltip: 'Video size',
          position: PopupMenuPosition.under,
          color: BezelColors.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: BezelColors.stroke),
          ),
          onSelected: (s) => ref.read(frameShapeProvider.notifier).state = s,
          itemBuilder: (_) => [
            for (final s in FrameShape.values)
              PopupMenuItem(
                value: s,
                height: 34,
                child: Row(children: [
                  SizedBox(width: 20, child: Center(child: ShapeOutline(shape: s))),
                  const SizedBox(width: 10),
                  Text(s.label, style: BezelType.mono),
                ]),
              ),
          ],
          child: Container(
            height: 30,
            padding: const EdgeInsets.symmetric(horizontal: 9),
            decoration: BoxDecoration(
              color: BezelColors.hover,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Row(children: [
              ShapeOutline(shape: current),
              const SizedBox(width: 8),
              Text(current.label, style: BezelType.mono),
              const Spacer(),
              const Icon(Icons.expand_more, size: 16, color: BezelColors.textSecondary),
            ]),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Text('$w × $h', style: BezelType.caption),
    ]);
  }
}

/// A small outline in the shape's proportions.
class ShapeOutline extends StatelessWidget {
  const ShapeOutline({super.key, required this.shape});

  final FrameShape shape;

  @override
  Widget build(BuildContext context) {
    const box = 14.0;
    final w = shape.aspect >= 1 ? box : box * shape.aspect;
    final h = shape.aspect >= 1 ? box / shape.aspect : box;
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        border: Border.all(color: BezelColors.textSecondary, width: 1.3),
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}
