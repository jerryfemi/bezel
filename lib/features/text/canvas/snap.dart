import 'dart:ui';

/// Where a dragged box lands after snapping, and the lines it snapped to.
typedef Snapped = ({double x, double y, List<double> xs, List<double> ys});

/// Snaps [box] (fractions of the frame) so its left, centre or right edge
/// meets the frame's edges or centre, or another box's edges or centre; the
/// same for top, middle and bottom. [px] is how close counts, on screen.
Snapped snapBox(Rect box, List<Rect> others, Size frame, {double px = 6}) {
  final x = _axis(
    [box.left, box.center.dx, box.right],
    [0, 0.5, 1, for (final o in others) ...[o.left, o.center.dx, o.right]],
    px / frame.width,
  );
  final y = _axis(
    [box.top, box.center.dy, box.bottom],
    [0, 0.5, 1, for (final o in others) ...[o.top, o.center.dy, o.bottom]],
    px / frame.height,
  );
  return (
    x: box.left + x.shift,
    y: box.top + y.shift,
    xs: [if (x.line != null) x.line!],
    ys: [if (y.line != null) y.line!],
  );
}

/// The smallest move that lines one of [edges] up with one of [targets].
({double shift, double? line}) _axis(List<double> edges, List<double> targets, double within) {
  double? best;
  double? line;
  for (final e in edges) {
    for (final t in targets) {
      final d = t - e;
      if (d.abs() <= within && (best == null || d.abs() < best.abs())) {
        best = d;
        line = t;
      }
    }
  }
  return (shift: best ?? 0, line: line);
}
