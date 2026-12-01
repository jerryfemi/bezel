import 'text_font.dart';

/// A stretch of text in one style. [size] is a fraction of the frame's
/// shorter side, so text keeps its look at any export size.
class TextRun {
  const TextRun({
    required this.text,
    this.font = TextFont.bricolage,
    this.size = 0.08,
    this.color = '#F5F5F7',
  });

  final String text;
  final TextFont font;
  final double size;

  /// '#RRGGBB'.
  final String color;

  bool sameStyle(TextRun o) => o.font == font && o.size == size && o.color == color;

  TextRun copyWith({String? text, TextFont? font, double? size, String? color}) => TextRun(
        text: text ?? this.text,
        font: font ?? this.font,
        size: size ?? this.size,
        color: color ?? this.color,
      );

  Map<String, Object> toMap() => {'text': text, 'font': font.name, 'size': size, 'color': color};

  factory TextRun.fromMap(Map<String, dynamic> m) => TextRun(
        text: m['text'] as String? ?? '',
        font: TextFont.byName(m['font']),
        size: (m['size'] as num?)?.toDouble() ?? 0.08,
        color: m['color'] as String? ?? '#F5F5F7',
      );
}
