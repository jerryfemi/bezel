import 'package:flutter/painting.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/color/color_code.dart';
import 'text_font.dart';
import 'text_run.dart';

/// Flutter text styles matching how web/scene/caption.js draws a run, for
/// typing in place and for the typeface previews.
abstract final class TextStyles {
  /// [unit] is the frame's shorter side on screen, in logical pixels.
  static TextStyle run(TextRun r, double unit, {double lineHeight = 1.05}) {
    final size = r.size * unit;
    return font(r.font, TextStyle(
      fontSize: size,
      letterSpacing: r.font.tracking * size,
      height: lineHeight,
      leadingDistribution: TextLeadingDistribution.even,
      color: parseColorCode(r.color) ?? const Color(0xFFF5F5F7),
    ));
  }

  static TextStyle font(TextFont f, TextStyle base) {
    final styled = base.copyWith(fontWeight: FontWeight.values[(f.weight ~/ 100 - 1).clamp(0, 8)]);
    try {
      return GoogleFonts.getFont(f.family, textStyle: styled);
    } catch (_) {
      return GoogleFonts.inter(textStyle: styled); // a family google_fonts doesn't know
    }
  }
}
