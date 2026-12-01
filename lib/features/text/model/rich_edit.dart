import 'text_run.dart';

/// Editing styled text as runs: replacing a range (typing, deleting,
/// pasting) and restyling a range. Offsets are into the joined text.

/// The style typed text takes at [offset]: the run the caret sits after
/// (or the first run at the very start).
TextRun styleAt(List<TextRun> runs, int offset) {
  var pos = 0;
  for (final r in runs) {
    final end = pos + r.text.length;
    if (offset > pos && offset <= end) return r;
    pos = end;
  }
  return runs.first;
}

/// Replaces [start]..[end] with [inserted], which takes [style] (default:
/// the style at [start]).
List<TextRun> replaceRange(List<TextRun> runs, int start, int end, String inserted, {TextRun? style}) {
  final s = style ?? styleAt(runs, start);
  final out = <TextRun>[];
  var pos = 0;
  var placed = false;
  for (final r in runs) {
    final rs = pos, re = pos + r.text.length;
    pos = re;
    // The part of this run before the range, and after it.
    final before = r.text.substring(0, (start - rs).clamp(0, r.text.length));
    final after = r.text.substring((end - rs).clamp(0, r.text.length));
    if (before.isNotEmpty) out.add(r.copyWith(text: before));
    if (!placed && start <= re && start >= rs) {
      if (inserted.isNotEmpty) out.add(s.copyWith(text: inserted));
      placed = true;
    }
    if (after.isNotEmpty) out.add(r.copyWith(text: after));
  }
  if (!placed && inserted.isNotEmpty) out.add(s.copyWith(text: inserted));
  return tidy(out, fallback: s);
}

/// Restyles [start]..[end] with [change]. An empty range changes nothing.
List<TextRun> styleRange(List<TextRun> runs, int start, int end, TextRun Function(TextRun) change) {
  if (end <= start) return runs;
  final out = <TextRun>[];
  var pos = 0;
  for (final r in runs) {
    final rs = pos, re = pos + r.text.length;
    pos = re;
    final a = (start - rs).clamp(0, r.text.length);
    final b = (end - rs).clamp(0, r.text.length);
    if (a > 0) out.add(r.copyWith(text: r.text.substring(0, a)));
    if (b > a) out.add(change(r.copyWith(text: r.text.substring(a, b))));
    if (b < r.text.length) out.add(r.copyWith(text: r.text.substring(b)));
  }
  return tidy(out, fallback: runs.first);
}

/// Restyles every run.
List<TextRun> styleAll(List<TextRun> runs, TextRun Function(TextRun) change) =>
    tidy([for (final r in runs) change(r)], fallback: change(runs.first));

/// Merges neighbours of the same style and drops empty runs, keeping one
/// empty run (in [fallback]'s style) when there is no text.
List<TextRun> tidy(List<TextRun> runs, {required TextRun fallback}) {
  final out = <TextRun>[];
  for (final r in runs) {
    if (r.text.isEmpty) continue;
    if (out.isNotEmpty && out.last.sameStyle(r)) {
      out[out.length - 1] = out.last.copyWith(text: out.last.text + r.text);
    } else {
      out.add(r);
    }
  }
  return out.isEmpty ? [fallback.copyWith(text: '')] : out;
}

/// Turns an edit of the plain text from [before] to [after] into the range
/// that changed: (start, end in [before], inserted text).
(int, int, String) diffText(String before, String after) {
  var start = 0;
  final minLen = before.length < after.length ? before.length : after.length;
  while (start < minLen && before.codeUnitAt(start) == after.codeUnitAt(start)) {
    start++;
  }
  var tailB = before.length, tailA = after.length;
  while (tailB > start && tailA > start && before.codeUnitAt(tailB - 1) == after.codeUnitAt(tailA - 1)) {
    tailB--;
    tailA--;
  }
  return (start, tailB, after.substring(start, tailA));
}
