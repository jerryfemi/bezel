import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_metrics.dart';
import '../../../app/theme/bezel_motion.dart';
import '../../../core/widgets/floating_surface.dart';
import '../../editor/state/editor_layout.dart';
import '../model/clips.dart';
import '../state/shown_tracks.dart';
import 'empty_timeline.dart';
import 'timeline_canvas.dart';
import 'timeline_toolbar.dart';
import 'track_headers.dart';
import 'track_style.dart';

/// The docked timeline along the bottom. It shows only the tracks in use,
/// growing as they appear, and folds down to its toolbar.
class TimelineEditor extends ConsumerWidget {
  const TimelineEditor({super.key});

  static const _toolbar = 40.0;
  static const _padding = 16.0;

  static double _full(List<TrackKind> shown) => shown.isEmpty
      ? _toolbar + 8 + TrackStyle.emptyHeight
      : _toolbar + 8 + TrackStyle.rulerHeight + TrackStyle.rowsHeight(shown) + 8;

  static double heightFor({required bool folded, required List<TrackKind> shown}) =>
      (folded ? _toolbar : _full(shown)) + _padding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final folded = ref.watch(timelineFoldedProvider);
    final shown = ref.watch(shownTracksProvider);
    final full = _full(shown);
    return FloatingSurface(
      radius: BezelRadius.panel,
      padding: const EdgeInsets.fromLTRB(10, 6, 14, 10),
      child: AnimatedContainer(
        duration: BezelMotion.of(context, BezelMotion.panel),
        curve: BezelMotion.settle,
        height: heightFor(folded: folded, shown: shown) - _padding,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: full,
            maxHeight: full,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const TimelineToolbar(),
              const SizedBox(height: 8),
              if (shown.isEmpty)
                const EmptyTimeline()
              else
                const Expanded(
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    TrackHeaders(),
                    Expanded(child: TimelineCanvas()),
                  ]),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}
