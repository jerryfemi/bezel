import 'package:flutter/material.dart';

import '../../../app/theme/bezel_type.dart';

/// The Bezel icon: a cobalt rounded square with a tilted lime phone and
/// three motion streaks. [glass] swaps the cobalt for a frosted white tint,
/// for use on the cobalt header.
class BezelMark extends StatelessWidget {
  const BezelMark({super.key, this.size = 26, this.glass = false});

  final double size;
  final bool glass;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _MarkPainter(glass: glass));
}

class _MarkPainter extends CustomPainter {
  _MarkPainter({required this.glass});

  final bool glass;

  static const _lime = Color(0xFFC8FF3D);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 64; // drawn on a 64-unit grid, like the SVG
    final box = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(15 * s));
    final fill = Paint();
    if (glass) {
      fill.color = const Color(0x29FFFFFF);
    } else {
      fill.shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF2F62E0), Color(0xFF0A2378)],
      ).createShader(Offset.zero & size);
    }
    canvas.drawRRect(box, fill);

    final stroke = Paint()
      ..color = _lime
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    // Small sizes drop the streaks so the phone stays readable.
    if (size.width >= 24) {
      stroke.strokeWidth = 2.6 * s;
      final streak = Paint()
        ..color = _lime.withValues(alpha: 0.85)
        ..strokeWidth = 2.6 * s
        ..strokeCap = StrokeCap.round;
      canvas
        ..drawLine(Offset(14 * s, 27 * s), Offset(21 * s, 27 * s), streak)
        ..drawLine(Offset(11 * s, 33 * s), Offset(20 * s, 33 * s), streak)
        ..drawLine(Offset(14 * s, 39 * s), Offset(20 * s, 39 * s), streak);
    }
    stroke.strokeWidth = (size.width >= 24 ? 3.6 : 5) * s;
    canvas
      ..save()
      ..translate(37 * s, 32 * s)
      ..rotate(12 * 3.1415926535 / 180)
      ..drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: 20 * s, height: 38 * s),
            Radius.circular(5.5 * s)),
        stroke,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.glass != glass;
}

/// The icon with "bezel" set in the wordmark font.
class BezelWordmark extends StatelessWidget {
  const BezelWordmark({super.key, this.size = 30, this.glass = false});

  final double size;
  final bool glass;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      BezelMark(size: size, glass: glass),
      SizedBox(width: size * 0.35),
      Text('bezel', style: _style(size)),
    ]);
  }

  static TextStyle _style(double size) => BezelType.wordmark.copyWith(fontSize: size * 0.95);
}
