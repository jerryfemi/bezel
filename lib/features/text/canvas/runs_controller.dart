import 'package:flutter/material.dart';

import '../model/rich_edit.dart';
import '../model/text_run.dart';
import '../model/text_styles.dart';

/// A text controller that keeps styled runs in step with what is typed:
/// new text takes the style around the caret, deleted text takes its runs
/// with it. Draws each run in its own style.
class RunsController extends TextEditingController {
  RunsController(List<TextRun> runs, {required this.unit, required this.lineHeight})
      : _runs = runs,
        super(text: runs.map((r) => r.text).join());

  List<TextRun> _runs;
  List<TextRun> get runs => _runs;

  /// The frame's shorter side on screen, which run sizes are fractions of.
  double unit;
  double lineHeight;

  /// Takes runs changed from outside (a new colour from the right panel).
  /// Only when they hold the same text, so typing is never undone.
  void syncRuns(List<TextRun> next) {
    if (next.map((r) => r.text).join() != text || identical(next, _runs)) return;
    _runs = next;
    notifyListeners();
  }

  @override
  set value(TextEditingValue next) {
    if (next.text != text) {
      final (start, end, inserted) = diffText(text, next.text);
      _runs = replaceRange(_runs, start, end, inserted);
    }
    super.value = next;
  }

  TextStyle styleOf(TextRun r) => TextStyles.run(r, unit, lineHeight: lineHeight);

  /// The text as styled spans (also used to measure the box).
  TextSpan get span => TextSpan(children: [for (final r in _runs) TextSpan(text: r.text, style: styleOf(r))]);

  @override
  TextSpan buildTextSpan({required BuildContext context, TextStyle? style, required bool withComposing}) {
    // Only trust the runs when they hold exactly the text shown.
    if (_runs.map((r) => r.text).join() != text) return TextSpan(text: text, style: styleOf(_runs.first));
    return TextSpan(style: style, children: span.children);
  }
}
