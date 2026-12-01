import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../editor/state/active_tool_provider.dart';
import '../../editor/state/editor_tool.dart';
import '../../editor/state/scene_provider.dart';
import '../../motion/state/segment_loop_provider.dart';
import '../../motion/state/selected_keyframe_provider.dart';
import '../../motion/state/timeline_provider.dart';
import '../../tools/media/screen_media_provider.dart';
import '../../text/state/text_actions.dart';
import '../../text/state/text_selection.dart';
import '../model/clips.dart';
import '../model/clip_ops.dart' as ops;
import '../model/tracks.dart';
import '../model/media_asset.dart';
import 'assets_provider.dart';
import 'edit_history.dart';
import 'playhead_provider.dart';
import 'tracks_provider.dart';

/// The timeline's commands, shared by the toolbar, the track headers and the
/// keyboard shortcuts.
class TimelineActions {
  TimelineActions(this.ref);

  final WidgetRef ref;

  double get _t => ref.read(playheadProvider);

  void select(ClipRef? clip) {
    // A box stays selected only while its own text clip is.
    if (clip?.track != TrackKind.caption || ref.read(selectedTextProvider)?.clipId != clip?.id) {
      TextActions(ref).stopEditing();
      ref.read(selectedTextProvider.notifier).state = null;
    }
    ref.read(selectedClipProvider.notifier).state = clip;
    if (clip != null) {
      ref.read(selectedKeyframeProvider.notifier).state = null;
      ref.read(segmentLoopProvider.notifier).stop();
    }
  }

  void playPause() {
    final scene = ref.read(sceneControllerProvider);
    if (scene == null) return;
    if (scene.playing.value) return scene.pause();
    ref.read(segmentLoopProvider.notifier).stop();
    scene.play();
  }

  void seek(double t) {
    final scene = ref.read(sceneControllerProvider);
    scene?.pause();
    scene?.seek(t < 0 ? 0 : t);
  }

  /// Cuts the selected clip at the playhead. With nothing selected, cuts
  /// every clip under the playhead (and the move there, with a keyframe).
  void split() {
    final tracks = ref.read(tracksProvider.notifier);
    final selected = ref.read(selectedClipProvider);
    final locked = ref.read(tracksProvider).lockedTracks;
    if (selected != null) {
      if (locked.contains(selected.track)) return;
      final right = tracks.split(selected, _t);
      if (right != null) select(right);
      return;
    }
    final state = ref.read(tracksProvider);
    for (final kind in [TrackKind.caption, TrackKind.screen, TrackKind.audio]) {
      if (locked.contains(kind)) continue;
      for (final c in state.on(kind)) {
        if (ops.canSplit(c, _t)) tracks.split(ClipRef(kind, c.id), _t);
      }
    }
    final motion = ref.read(timelineProvider);
    final scene = ref.read(sceneControllerProvider);
    if (!locked.contains(TrackKind.motion) && !motion.isEmpty && _t > 0 && _t < motion.duration && scene != null) {
      ref.read(timelineProvider.notifier).splitAt(_t, scene.pose.value);
    }
  }

  /// Deletes the selected text box, clip, or keyframe.
  void delete() {
    final text = ref.read(selectedTextProvider);
    if (text != null && !ref.read(tracksProvider).isLocked(TrackKind.caption)) {
      TextActions(ref).deleteBox(text);
      return;
    }
    final selected = ref.read(selectedClipProvider);
    final locked = ref.read(tracksProvider).lockedTracks;
    if (selected != null) {
      if (locked.contains(selected.track)) return;
      ref.read(tracksProvider.notifier).delete(selected);
      select(null);
      return;
    }
    final key = ref.read(selectedKeyframeProvider);
    if (key != null && !locked.contains(TrackKind.motion)) {
      ref.read(timelineProvider.notifier).remove(key);
    }
  }

  /// Adds a text box near the top left and starts typing in it.
  void addCaption() => TextActions(ref).addBox(0.08, 0.1);

  Future<void> addScreen() => ref.read(screenMediaProvider.notifier).addAnother();

  Future<void> addAudio() async {
    final file = await ref.read(sceneControllerProvider)?.pickFile('audio/*,video/*');
    if (file == null) return;
    final asset = await ref
        .read(assetsProvider.notifier)
        .add(name: file.name, mimeType: file.type, bytes: file.bytes);
    final clip = ref.read(tracksProvider.notifier).addAudio(asset, at: _t);
    select(ClipRef(TrackKind.audio, clip.id));
  }

  /// Opens the picker and adds the file to the Media panel only, which
  /// opens to show it. Tap it there (or its +) to put it on the device.
  Future<void> importMedia() async {
    final file = await ref.read(sceneControllerProvider)?.pickFile('image/*,video/*');
    if (file == null) return;
    await ref.read(assetsProvider.notifier).add(name: file.name, mimeType: file.type, bytes: file.bytes);
    ref.read(activeToolProvider.notifier).open(EditorTool.media);
  }

  /// Opens the picker and adds a sound to the Audio panel only. Tap it there
  /// (or its +) to put it on the timeline.
  Future<void> importAudio() async {
    final file = await ref.read(sceneControllerProvider)?.pickFile('audio/*,video/*');
    if (file == null) return;
    await ref.read(assetsProvider.notifier).add(name: file.name, mimeType: file.type, bytes: file.bytes);
    ref.read(activeToolProvider.notifier).open(EditorTool.audio);
  }

  /// Puts [asset] on its track (sound on Audio, the rest on Screen) at [at],
  /// or at the playhead, and selects the new clip.
  void placeAsset(MediaAsset asset, {double? at}) {
    final tracks = ref.read(tracksProvider.notifier);
    final kind = asset.kind == AssetKind.audio ? TrackKind.audio : TrackKind.screen;
    if (ref.read(tracksProvider).isLocked(kind)) return;
    final time = (at ?? _t).clamp(0.0, double.infinity).toDouble();
    if (asset.kind == AssetKind.audio) {
      select(ClipRef(TrackKind.audio, tracks.addAudio(asset, at: time).id));
    } else {
      select(ClipRef(TrackKind.screen, tracks.addScreen(asset, at: time).id));
    }
  }

  void addKeyframe() {
    select(null);
    ref.read(timelineProvider.notifier).addKeyframeAt(_t);
  }

  /// Ctrl+D: a copy straight after the selected clip.
  void duplicate() {
    final selected = ref.read(selectedClipProvider);
    if (selected == null || ref.read(tracksProvider).isLocked(selected.track)) return;
    final copy = ref.read(tracksProvider.notifier).insertCopy(selected);
    if (copy != null) select(copy);
  }

  /// Ctrl+C: remembers the selected clip for pasting.
  void copy() {
    final selected = ref.read(selectedClipProvider);
    if (selected != null) ref.read(copiedClipProvider.notifier).state = selected;
  }

  /// Ctrl+V: the copied clip again, at the playhead.
  void paste() {
    final copied = ref.read(copiedClipProvider);
    if (copied == null || ref.read(tracksProvider).isLocked(copied.track)) return;
    final copy = ref.read(tracksProvider.notifier).insertCopy(copied, at: _t);
    if (copy != null) select(copy);
  }

  void undo() => ref.read(editHistoryProvider.notifier).undo();
  void redo() => ref.read(editHistoryProvider.notifier).redo();

  /// The finished video's length (0 for a still).
  double get length => clipLength(ref.read(tracksProvider), ref.read(timelineProvider).duration);
}

/// The clip Ctrl+C copied, for Ctrl+V.
final copiedClipProvider = StateProvider<ClipRef?>((ref) => null);
