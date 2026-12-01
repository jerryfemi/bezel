import 'text_box.dart';
import 'text_font.dart';
import 'text_run.dart';

/// What a text clip shows: one or more boxes, all on screen for the clip's
/// time. Text added while a clip is on screen joins it, so the timeline
/// keeps one row.
class TextSpec {
  const TextSpec({this.boxes = const []});

  final List<TextBox> boxes;

  /// The clip's label on the timeline.
  String get label => boxes.map((b) => b.text.trim().replaceAll('\n', ' ')).where((t) => t.isNotEmpty).join(' · ');

  TextBox? box(String id) {
    for (final b in boxes) {
      if (b.id == id) return b;
    }
    return null;
  }

  TextSpec copyWith({List<TextBox>? boxes}) => TextSpec(boxes: boxes ?? this.boxes);

  TextSpec updateBox(String id, TextBox Function(TextBox) change) =>
      TextSpec(boxes: [for (final b in boxes) b.id == id ? change(b) : b]);

  Map<String, Object> toMap() => {
        'boxes': [for (final b in boxes) b.toMap()],
      };

  /// Reads a saved clip: the box format, or an older caption (a headline and
  /// a subtitle laid out beside or above the device), turned into one box.
  factory TextSpec.fromMap(Map<String, dynamic> m) {
    final boxes = m['boxes'];
    if (boxes is List) {
      return TextSpec(boxes: [for (final b in boxes) TextBox.fromMap((b as Map).cast<String, dynamic>())]);
    }
    return TextSpec.fromCaption(m);
  }

  factory TextSpec.fromCaption(Map<String, dynamic> m) {
    double n(String k, double d) => (m[k] as num?)?.toDouble() ?? d;
    final side = m['side'] as String? ?? 'left';
    final head = TextFont.byName(switch (m['font']) {
      'archivo' => 'archivo',
      'inter' => 'interBold',
      'instrumentSerif' => 'instrumentSerif',
      _ => 'bricolage',
    });
    final sub = head == TextFont.bricolage || head == TextFont.instrumentSerif
        ? TextFont.instrumentSans
        : TextFont.inter;
    final headline = m['headline'] as String? ?? '';
    final subtitle = m['subtitle'] as String? ?? '';
    final scale = switch (head) {
      TextFont.archivo => 0.07,
      TextFont.interBold => 0.075,
      TextFont.instrumentSerif => 0.09,
      _ => 0.08,
    };
    final above = side == 'above';
    final align = above ? TextBoxAlign.center : TextBoxAlign.values.firstWhere(
        (a) => a.name == m['align'], orElse: () => TextBoxAlign.left);
    return TextSpec(boxes: [
      TextBox(
        id: 'b0',
        x: (above ? 0.1 : side == 'right' ? 0.54 : 0.08) + n('dx', 0),
        y: (above ? 0.06 : 0.32) + n('dy', 0),
        width: above ? 0.8 : 0.38,
        align: align,
        runs: [
          TextRun(text: headline, font: head, size: scale * n('size', 1), color: '#F5F5F7'),
          if (subtitle.isNotEmpty)
            TextRun(text: '\n$subtitle', font: sub, size: 0.034 * n('subSize', 1), color: '#B4B8C2'),
        ],
      ),
    ]);
  }
}
