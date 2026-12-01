/// Typefaces a text run can use. Each is one family at one weight, so the
/// editor and the 3D canvas always have the same file. [name]s are what the
/// scene reads (FONTS in web/scene/caption.js).
enum TextFont {
  bricolage('Bricolage', 'Bricolage Grotesque', 800, -0.035),
  archivo('Archivo Black', 'Archivo', 900, -0.03, expanded: true),
  interBold('Inter Bold', 'Inter', 700, -0.025),
  inter('Inter', 'Inter', 400, -0.01),
  instrumentSerif('Instrument Serif', 'Instrument Serif', 400, -0.01),
  instrumentSans('Instrument Sans', 'Instrument Sans', 400, 0);

  const TextFont(this.label, this.family, this.weight, this.tracking, {this.expanded = false});

  final String label;
  final String family;
  final int weight;

  /// Letter spacing as a fraction of the size (negative tightens).
  final double tracking;

  /// Drawn wider on the canvas (Archivo's expanded width).
  final bool expanded;

  static TextFont byName(Object? name, [TextFont fallback = TextFont.bricolage]) {
    for (final f in values) {
      if (f.name == name) return f;
    }
    return fallback;
  }
}
