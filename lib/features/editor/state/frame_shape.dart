import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The shape of the exported clip, and of the frame on the canvas.
enum FrameShape {
  landscape('16:9', 16 / 9),
  square('1:1', 1),
  portrait('4:5', 4 / 5),
  vertical('9:16', 9 / 16);

  const FrameShape(this.label, this.aspect);

  final String label;
  final double aspect;
}

final frameShapeProvider = StateProvider<FrameShape>((ref) => FrameShape.landscape);
