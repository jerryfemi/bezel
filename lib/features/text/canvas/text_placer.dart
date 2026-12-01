import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../core/widgets/pointer_shield.dart';
import '../state/text_actions.dart';

/// Covers the frame while the Text tool is on. Click drops a box that grows
/// as you type; drag draws a box of that width, where lines wrap.
class TextPlacer extends ConsumerStatefulWidget {
  const TextPlacer({super.key, required this.frame});

  final Size frame;

  @override
  ConsumerState<TextPlacer> createState() => _TextPlacerState();
}

class _TextPlacerState extends ConsumerState<TextPlacer> {
  Offset? _from;
  Offset? _to;

  void _add(Offset at, {double? width}) {
    final f = widget.frame;
    TextActions(ref).addBox(at.dx / f.width, at.dy / f.height, width: width == null ? null : width / f.width);
  }

  @override
  Widget build(BuildContext context) {
    final from = _from, to = _to;
    return PointerShield(
      child: MouseRegion(
        cursor: SystemMouseCursors.text,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _add(d.localPosition),
          onPanStart: (d) => setState(() => _from = _to = d.localPosition),
          onPanUpdate: (d) => setState(() => _to = d.localPosition),
          onPanEnd: (_) {
            final a = _from, b = _to;
            setState(() => _from = _to = null);
            if (a == null || b == null) return;
            final left = a.dx < b.dx ? a.dx : b.dx;
            final top = a.dy < b.dy ? a.dy : b.dy;
            final width = (a.dx - b.dx).abs();
            _add(Offset(left, top), width: width > 24 ? width : null);
          },
          child: Stack(children: [
            const SizedBox.expand(),
            if (from != null && to != null)
              Positioned.fromRect(
                rect: Rect.fromPoints(from, to),
                child: DecoratedBox(
                  decoration: BoxDecoration(border: Border.all(color: BezelColors.accentLine, width: 1.5)),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
