import 'text_run.dart';

enum TextBoxAlign { left, center, right }

/// One text box on the canvas: where it sits and its styled text.
/// [x], [y] are its top-left corner and [width] its width, as fractions of
/// the frame. With no [width] the box grows with the text and only breaks
/// lines where you press Enter.
class TextBox {
  const TextBox({
    required this.id,
    required this.x,
    required this.y,
    required this.runs,
    this.width,
    this.align = TextBoxAlign.left,
    this.lineHeight = 1.05,
  });

  final String id;
  final double x;
  final double y;
  final double? width;
  final TextBoxAlign align;

  /// Line spacing as a multiple of the size.
  final double lineHeight;

  /// Never empty: an empty box keeps one empty run for its style.
  final List<TextRun> runs;

  String get text => runs.map((r) => r.text).join();

  bool get isBlank => text.trim().isEmpty;

  TextBox copyWith({
    String? id,
    double? x,
    double? y,
    double? Function()? width,
    TextBoxAlign? align,
    double? lineHeight,
    List<TextRun>? runs,
  }) =>
      TextBox(
        id: id ?? this.id,
        x: x ?? this.x,
        y: y ?? this.y,
        width: width != null ? width() : this.width,
        align: align ?? this.align,
        lineHeight: lineHeight ?? this.lineHeight,
        runs: runs ?? this.runs,
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'x': x,
        'y': y,
        'width': width,
        'align': align.name,
        'lineHeight': lineHeight,
        'runs': [for (final r in runs) r.toMap()],
      };

  factory TextBox.fromMap(Map<String, dynamic> m) {
    final runs = [
      for (final r in (m['runs'] as List?) ?? const []) TextRun.fromMap((r as Map).cast<String, dynamic>()),
    ];
    return TextBox(
      id: m['id'] as String? ?? 'b0',
      x: (m['x'] as num?)?.toDouble() ?? 0.1,
      y: (m['y'] as num?)?.toDouble() ?? 0.1,
      width: (m['width'] as num?)?.toDouble(),
      align: TextBoxAlign.values.firstWhere((a) => a.name == m['align'], orElse: () => TextBoxAlign.left),
      lineHeight: (m['lineHeight'] as num?)?.toDouble() ?? 1.05,
      runs: runs.isEmpty ? const [TextRun(text: '')] : runs,
    );
  }
}
