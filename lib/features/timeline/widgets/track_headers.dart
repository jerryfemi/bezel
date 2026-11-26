import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/icon_tool_button.dart';
import '../model/clips.dart';
import '../state/shown_tracks.dart';
import '../state/tracks_provider.dart';
import 'track_style.dart';

/// The column left of the tracks: each shown track's name, and a mute
/// button on the tracks that make sound.
class TrackHeaders extends ConsumerWidget {
  const TrackHeaders({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: TrackStyle.headerWidth,
      child: Column(children: [
        const SizedBox(height: TrackStyle.rulerHeight),
        for (final kind in ref.watch(shownTracksProvider)) ...[
          SizedBox(height: TrackStyle.of(kind).height, child: _Header(kind: kind)),
          const SizedBox(height: TrackStyle.gap),
        ],
      ]),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.kind});

  final TrackKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = TrackStyle.of(kind);
    final muted = ref.watch(tracksProvider.select((t) => t.mutedTracks.contains(kind)));
    final hasSound = kind == TrackKind.screen || kind == TrackKind.audio;
    return Row(children: [
      Container(
        width: 3,
        height: style.height - 12,
        decoration: BoxDecoration(color: style.edge, borderRadius: BorderRadius.circular(2)),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(style.label,
            style: BezelType.caption.copyWith(
                color: BezelColors.textSecondary, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis),
      ),
      if (hasSound)
        IconToolButton(
          icon: muted ? BezelIcons.muted : BezelIcons.volume,
          tooltip: muted ? 'Unmute ${style.label.toLowerCase()}' : 'Mute ${style.label.toLowerCase()}',
          selected: muted,
          onTap: () => ref.read(tracksProvider.notifier).toggleTrackMute(kind),
          size: 24,
        ),
      const SizedBox(width: 6),
    ]);
  }
}
