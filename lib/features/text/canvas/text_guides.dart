import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../state/text_selection.dart';

/// The thin lines a dragged box snaps to.
class TextGuides extends ConsumerWidget {
  const TextGuides({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final guides = ref.watch(textGuidesProvider);
    if (guides.xs.isEmpty && guides.ys.isEmpty) return const SizedBox.shrink();
    return IgnorePointer(child: CustomPaint(painter: _GuidePainter(guides.xs, guides.ys)));
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter(this.xs, this.ys);

  final List<double> xs;
  final List<double> ys;

  static final _line = Paint()
    ..color = BezelColors.accentLine
    ..strokeWidth = 1;

  @override
  void paint(Canvas canvas, Size size) {
    for (final x in xs) {
      canvas.drawLine(Offset(x * size.width, 0), Offset(x * size.width, size.height), _line);
    }
    for (final y in ys) {
      canvas.drawLine(Offset(0, y * size.height), Offset(size.width, y * size.height), _line);
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) => old.xs != xs || old.ys != ys;
}
