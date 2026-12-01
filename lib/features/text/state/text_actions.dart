import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/color/color_code.dart';
import '../../editor/state/scene_provider.dart';
import '../../motion/state/selected_keyframe_provider.dart';
import '../../scene3d/scene_specs.dart';
import '../../timeline/model/clips.dart';
import '../../timeline/state/playhead_provider.dart';
import '../../timeline/state/tracks_provider.dart';
import '../../tools/background/background_provider.dart';
import '../model/rich_edit.dart';
import '../model/text_box.dart';
import '../model/text_run.dart';
import '../model/text_spec.dart';
import 'text_selection.dart';

/// The style the next new box starts with: the last one used.
final lastTextStyleProvider = StateProvider<TextRun?>((ref) => null);

/// Commands for text boxes, shared by the canvas, the right panel and the
/// keyboard shortcuts.
class TextActions {
  TextActions(this.ref);

  final WidgetRef ref;

  static int _count = 0;
  static String _newId() => 'b${DateTime.now().microsecondsSinceEpoch}${_count++}';

  TracksNotifier get _tracks => ref.read(tracksProvider.notifier);

  // ---- Adding and selecting ------------------------------------------------

  /// Drops an empty box with its top-left at ([x], [y]) (fractions of the
  /// frame) and starts typing in it. It joins the text clip on screen, or
  /// starts a new one at the playhead.
  void addBox(double x, double y, {double? width}) {
    final t = ref.read(playheadProvider);
    final box = TextBox(
      id: _newId(),
      x: x.clamp(0.0, 0.95),
      y: y.clamp(0.0, 0.95),
      width: width,
      runs: [_startStyle()],
    );
    CaptionClip? host;
    for (final c in ref.read(tracksProvider).captions) {
      if (c.covers(t)) host = c;
    }
    if (host == null) {
      host = _tracks.addCaption(TextSpec(boxes: [box]), at: t);
      // There may only have been room for it further along.
      if (!host.covers(t)) ref.read(sceneControllerProvider)?.seek(host.start);
    } else {
      _tracks.updateCaption(host.id, (s) => s.copyWith(boxes: [...s.boxes, box]));
    }
    ref.read(textPlacingProvider.notifier).state = false;
    startEditing(TextRef(host.id, box.id));
  }

  void select(TextRef r) {
    ref.read(selectedTextProvider.notifier).state = r;
    ref.read(selectedClipProvider.notifier).state = ClipRef(TrackKind.caption, r.clipId);
    ref.read(selectedKeyframeProvider.notifier).state = null;
  }

  /// Clears every selection, so the right panel shows the video's settings.
  void deselect() {
    stopEditing();
    ref.read(selectedTextProvider.notifier).state = null;
    ref.read(selectedClipProvider.notifier).state = null;
    ref.read(selectedKeyframeProvider.notifier).state = null;
    ref.read(textPlacingProvider.notifier).state = false;
  }

  void startEditing(TextRef r) {
    select(r);
    ref.read(textRangeProvider.notifier).state = null;
    ref.read(editingTextProvider.notifier).state = r;
    ref.read(sceneControllerProvider)?.setTextEditing(r.clipId, r.boxId);
  }

  /// Done typing. A box left empty is removed.
  void stopEditing() {
    final r = ref.read(editingTextProvider);
    if (r == null) return;
    ref.read(editingTextProvider.notifier).state = null;
    ref.read(textRangeProvider.notifier).state = null;
    ref.read(sceneControllerProvider)?.setTextEditing(null, null);
    if (_box(r)?.isBlank ?? false) deleteBox(r);
  }

  void togglePlacing() {
    final on = !ref.read(textPlacingProvider);
    if (on) stopEditing();
    ref.read(textPlacingProvider.notifier).state = on;
  }

  void deleteBox(TextRef r) {
    final clip = _clip(r.clipId);
    if (clip == null) return;
    if (clip.spec.boxes.length <= 1) {
      _tracks.delete(ClipRef(TrackKind.caption, clip.id));
    } else {
      _tracks.updateCaption(clip.id, (s) => s.copyWith(boxes: s.boxes.where((b) => b.id != r.boxId).toList()));
    }
    if (ref.read(editingTextProvider) == r) {
      ref.read(editingTextProvider.notifier).state = null;
      ref.read(sceneControllerProvider)?.setTextEditing(null, null);
    }
    ref.read(selectedTextProvider.notifier).state = null;
    ref.read(selectedClipProvider.notifier).state = null;
  }

  // ---- Changing a box ------------------------------------------------------

  void update(TextRef r, TextBox Function(TextBox) change) =>
      _tracks.updateCaption(r.clipId, (s) => s.updateBox(r.boxId, change));

  void moveTo(TextRef r, double x, double y) => update(r, (b) => b.copyWith(x: x, y: y));

  void setRuns(TextRef r, List<TextRun> runs) => update(r, (b) => b.copyWith(runs: runs));

  void setAlign(TextRef r, TextBoxAlign align) => update(r, (b) => b.copyWith(align: align));

  void setLineHeight(TextRef r, double v) => update(r, (b) => b.copyWith(lineHeight: v));

  /// Null makes the box grow with its text again.
  void setWidth(TextRef r, double? width) => update(r, (b) => b.copyWith(width: () => width));

  /// Restyles the highlighted characters, or the whole box when none are.
  void style(TextRef r, TextRun Function(TextRun) change) {
    final range = ref.read(textRangeProvider);
    final sel = ref.read(editingTextProvider) == r && range != null && !range.isCollapsed ? range : null;
    update(r, (b) => b.copyWith(
          runs: sel != null ? styleRange(b.runs, sel.start, sel.end, change) : styleAll(b.runs, change),
        ));
    final box = _box(r);
    if (box != null) {
      final at = sel != null ? styleAt(box.runs, sel.start + 1) : box.runs.first;
      ref.read(lastTextStyleProvider.notifier).state = at.copyWith(text: '');
    }
  }

  // ---- Lookups ---------------------------------------------------------------

  CaptionClip? _clip(String id) {
    for (final c in ref.read(tracksProvider).captions) {
      if (c.id == id) return c;
    }
    return null;
  }

  TextBox? _box(TextRef r) => _clip(r.clipId)?.spec.box(r.boxId);

  /// The last style used, or white (ink on a light background) Bricolage.
  TextRun _startStyle() {
    final last = ref.read(lastTextStyleProvider);
    if (last != null) return last.copyWith(text: '');
    final bg = ref.read(backgroundProvider).spec;
    final color = parseColorCode(bg.colorHex);
    final light = bg.style != BackgroundStyle.image && color != null && color.computeLuminance() > 0.5;
    return TextRun(text: '', color: light ? '#111114' : '#F5F5F7');
  }
}
