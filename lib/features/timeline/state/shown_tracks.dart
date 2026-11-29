import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../motion/state/timeline_provider.dart';
import '../model/clips.dart';
import '../widgets/track_style.dart';
import 'tracks_provider.dart';

/// The tracks the timeline shows: only those with something on them, in
/// the usual top-to-bottom order. A new project shows none.
final shownTracksProvider = Provider<List<TrackKind>>((ref) {
  final tracks = ref.watch(tracksProvider);
  final hasMotion = ref.watch(timelineProvider).keyframes.isNotEmpty;
  return [
    for (final k in TrackStyle.order)
      if (k == TrackKind.motion ? hasMotion : tracks.on(k).isNotEmpty) k,
  ];
});
