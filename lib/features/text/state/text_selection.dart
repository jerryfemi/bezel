import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../timeline/model/clips.dart';
import '../../timeline/state/playhead_provider.dart';
import '../../timeline/state/tracks_provider.dart';
import '../model/text_box.dart';

/// One text box: the text clip it's in and its own id.
class TextRef {
  const TextRef(this.clipId, this.boxId);

  final String clipId;
  final String boxId;

  @override
  bool operator ==(Object other) => other is TextRef && other.clipId == clipId && other.boxId == boxId;

  @override
  int get hashCode => Object.hash(clipId, boxId);
}

/// The selected text box (blue box with handles), if any.
final selectedTextProvider = StateProvider<TextRef?>((ref) => null);

/// The box being typed in on the canvas, if any.
final editingTextProvider = StateProvider<TextRef?>((ref) => null);

/// The characters highlighted while typing. Styles apply to just these;
/// with none highlighted they apply to the whole box.
final textRangeProvider = StateProvider<TextSelection?>((ref) => null);

/// The Text tool is on: the next click on the canvas drops a box there.
final textPlacingProvider = StateProvider<bool>((ref) => false);

/// Snap lines shown while a box is dragged, as fractions of the frame.
final textGuidesProvider =
    StateProvider<({List<double> xs, List<double> ys})>((ref) => (xs: const [], ys: const []));

/// The box the right panel edits: the selected one, or the first box of the
/// text clip selected on the timeline.
final inspectedTextProvider = Provider<({TextRef ref, TextBox box})?>((ref) {
  final tracks = ref.watch(tracksProvider);
  final picked = ref.watch(selectedTextProvider);
  final clip = ref.watch(selectedClipProvider);
  for (final c in tracks.captions) {
    if (picked != null && c.id == picked.clipId) {
      final box = c.spec.box(picked.boxId);
      if (box != null) return (ref: picked, box: box);
    }
  }
  if (clip?.track != TrackKind.caption) return null;
  for (final c in tracks.captions) {
    if (c.id == clip!.id && c.spec.boxes.isNotEmpty) {
      final box = c.spec.boxes.first;
      return (ref: TextRef(c.id, box.id), box: box);
    }
  }
  return null;
});

/// Whether a highlighted range (not the whole box) is being styled.
final styledRangeProvider = Provider<bool>((ref) {
  final editing = ref.watch(editingTextProvider);
  final range = ref.watch(textRangeProvider);
  final inspected = ref.watch(inspectedTextProvider);
  return editing != null && editing == inspected?.ref && range != null && !range.isCollapsed;
});
