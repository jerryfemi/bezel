import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_metrics.dart';
import '../../motion/state/selected_keyframe_provider.dart';
import '../../motion/state/timeline_provider.dart';
import '../../timeline/state/playhead_provider.dart';
import '../../timeline/state/tracks_provider.dart';
import '../../timeline/state/shown_tracks.dart';
import '../../timeline/widgets/timeline_editor.dart';
import 'active_tool_provider.dart';

/// Sizes of the editor's fixed pieces around the canvas.
abstract final class EditorLayout {
  static const top = 64.0; // below the top pills
  static const rail = 60.0;
  static const flyout = 280.0;
  static const inspector = 292.0;
  static const gap = 8.0;
}

/// Whether a clip or keyframe is selected. The right panel shows its
/// settings then, and the project's settings otherwise.
final hasSelectionProvider = Provider<bool>((ref) {
  if (ref.watch(selectedKeyframeProvider) != null) return true;
  final clip = ref.watch(selectedClipProvider);
  return clip != null && ref.watch(tracksProvider).find(clip) != null;
});

/// Ctrl+\ hides every panel, leaving just the frame.
final chromeHiddenProvider = StateProvider<bool>((ref) => false);

/// The timeline folds down to its toolbar. It starts folded, opens by
/// itself the first time sound or motion is added, and otherwise stays how
/// the user left it.
class TimelineFoldNotifier extends Notifier<bool> {
  @override
  bool build() {
    ref.listen(tracksProvider.select((t) => t.audio.isNotEmpty), (was, now) {
      if (now && was == false) state = false;
    });
    ref.listen(timelineProvider.select((m) => m.keyframes.isNotEmpty), (was, now) {
      if (now && was == false) state = false;
    });
    return true;
  }

  void toggle() => state = !state;

  /// Opening a project: open if it has sound or motion, folded otherwise.
  void fit() => state =
      ref.read(tracksProvider).audio.isEmpty && ref.read(timelineProvider).keyframes.isEmpty;
}

final timelineFoldedProvider = NotifierProvider<TimelineFoldNotifier, bool>(TimelineFoldNotifier.new);

/// Room the canvas keeps clear of the rail, panels and timeline, so the
/// frame always sits in the open space between them.
final canvasInsetsProvider = Provider<EdgeInsets>((ref) {
  const edge = BezelSpace.edge;
  const breathe = 16.0;
  if (ref.watch(chromeHiddenProvider)) {
    return const EdgeInsets.fromLTRB(edge + breathe, EditorLayout.top, edge + breathe, edge + breathe);
  }
  final flyoutOpen = ref.watch(activeToolProvider) != null;
  final folded = ref.watch(timelineFoldedProvider);
  return EdgeInsets.fromLTRB(
    edge + EditorLayout.rail + (flyoutOpen ? EditorLayout.gap + EditorLayout.flyout : 0) + breathe,
    EditorLayout.top,
    edge + EditorLayout.inspector + breathe,
    edge + TimelineEditor.heightFor(folded: folded, shown: ref.watch(shownTracksProvider)) + breathe,
  );
});
