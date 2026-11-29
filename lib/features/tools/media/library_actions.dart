import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../timeline/model/clips.dart';
import '../../timeline/model/media_asset.dart';
import '../../timeline/state/assets_provider.dart';
import '../../timeline/state/playhead_provider.dart';
import '../../timeline/state/timeline_actions.dart';
import '../../timeline/state/tracks_provider.dart';
import 'screen_media_provider.dart';

/// What the Media and Audio panels do with a file.
class LibraryActions {
  LibraryActions(this.ref);

  final WidgetRef ref;

  /// A tap. A screenshot or recording goes on the device: it replaces the
  /// screen clip being edited, or starts the screen track. A sound is added
  /// at the playhead.
  void use(MediaAsset asset) {
    if (asset.kind == AssetKind.audio) return TimelineActions(ref).placeAsset(asset);
    final tracks = ref.read(tracksProvider);
    if (tracks.isLocked(TrackKind.screen)) return;
    final target = ref.read(screenTargetProvider);
    if (target == null) return TimelineActions(ref).placeAsset(asset, at: 0);
    if (target.assetId == asset.id) return;
    ref.read(tracksProvider.notifier).replaceScreenAsset(target.id, asset);
  }

  /// The + button: a new clip straight after the last one on its track.
  void append(MediaAsset asset) {
    final tracks = ref.read(tracksProvider);
    final kind = asset.kind == AssetKind.audio ? TrackKind.audio : TrackKind.screen;
    final end = tracks.on(kind).fold(0.0, (e, c) => c.end > e ? c.end : e);
    TimelineActions(ref).placeAsset(asset, at: end);
  }

  /// How many clips use [asset].
  int clipsUsing(MediaAsset asset) {
    final tracks = ref.read(tracksProvider);
    return [...tracks.screens, ...tracks.audio].where((c) => c.assetId == asset.id).length;
  }

  /// Takes [asset] out of the library, with its clips (one undo step).
  void remove(MediaAsset asset) {
    ref.read(tracksProvider.notifier).deleteClipsOf(asset.id);
    final selected = ref.read(selectedClipProvider);
    if (selected != null && ref.read(tracksProvider).find(selected) == null) {
      ref.read(selectedClipProvider.notifier).state = null;
    }
    ref.read(assetsProvider.notifier).remove(asset.id);
  }
}
