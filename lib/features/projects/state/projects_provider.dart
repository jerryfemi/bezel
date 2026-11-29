import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../editor/state/frame_shape.dart';
import '../../editor/state/project_title_provider.dart';
import '../../editor/state/scene_provider.dart';
import '../../motion/state/timeline_provider.dart';
import '../../timeline/state/assets_provider.dart';
import '../../timeline/state/tracks_provider.dart';
import '../../tools/background/background_provider.dart';
import '../../tools/device/device_selection.dart';
import '../../tools/light/light_provider.dart';
import '../data/project_store.dart';
import '../model/project_doc.dart';
import 'project_codec.dart';

class ProjectsState {
  const ProjectsState({this.currentId, this.projects = const []});

  final String? currentId;

  /// Most recently edited first.
  final List<ProjectDoc> projects;
}

/// The open project and the saved list. Every edit is saved shortly after it
/// happens; there is no save button.
class ProjectsNotifier extends Notifier<ProjectsState> {
  Timer? _debounce;
  bool _restoring = false;
  final _savedAssets = <String>{}; // asset ids already stored for this project
  Uint8List? _savedBackground;

  @override
  ProjectsState build() {
    for (final p in <ProviderListenable<Object?>>[
      projectTitleProvider, frameShapeProvider, backgroundProvider, tracksProvider,
      lightProvider, timelineProvider, deviceSelectionProvider,
    ]) {
      ref.listen(p, (_, _) => _schedule());
    }
    ref.onDispose(() => _debounce?.cancel());
    return ProjectsState(projects: ProjectStore.all());
  }

  /// Called when the editor's 3D view mounts for project [id] (from the
  /// address, /studio/<id>). Opens it, or starts it fresh if it's new.
  Future<void> enter(String id) async {
    final scene = ref.read(sceneControllerProvider);
    scene?.pose.addListener(() {
      if (!scene.playing.value) _schedule();
    });
    scene?.position.addListener(_schedule);
    ProjectStore.get(id) == null ? await newProject(id: id) : await open(id);
  }

  /// A new, empty project saved straight away, without the editor open
  /// (Home's New project). Returns its id, for the /studio/<id> address.
  Future<String> create() async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final doc = ProjectDoc('p$now', {'createdAt': now, 'updatedAt': now});
    await ProjectStore.put(doc);
    state = ProjectsState(currentId: state.currentId, projects: ProjectStore.all());
    return doc.id;
  }

  Future<void> open(String id) async {
    final doc = ProjectStore.get(id);
    if (doc == null) return;
    await _flush();
    await _load(doc);
  }

  Future<void> newProject({String? id}) async {
    await _flush();
    final now = DateTime.now().millisecondsSinceEpoch;
    await _load(ProjectDoc(id ?? 'p$now', {'createdAt': now}));
    await _save();
  }

  Future<void> duplicate(String id) async {
    final doc = ProjectStore.get(id);
    if (doc == null) return;
    await _flush();
    final now = DateTime.now().millisecondsSinceEpoch;
    final copy = doc.copyWith('p$now', {'title': '${doc.title} copy', 'createdAt': now, 'updatedAt': now});
    await ProjectStore.put(copy);
    await ProjectStore.copyMedia(id, copy.id);
    state = ProjectsState(currentId: state.currentId, projects: ProjectStore.all());
  }

  /// Renames a project. The open one is renamed through its title, so the
  /// editor shows the new name too.
  Future<void> rename(String id, String title) async {
    final name = title.trim();
    if (name.isEmpty) return;
    if (id == state.currentId) {
      ref.read(projectTitleProvider.notifier).state = name;
      await saveNow();
      return;
    }
    final doc = ProjectStore.get(id);
    if (doc == null) return;
    await ProjectStore.put(doc.copyWith(id, {'title': name}));
    state = ProjectsState(currentId: state.currentId, projects: ProjectStore.all());
  }

  /// Re-reads the saved list (a store set saved itself).
  void refresh() =>
      state = ProjectsState(currentId: state.currentId, projects: ProjectStore.all());

  /// Saves the open project straight away (going back to Home, so its card
  /// shows the latest frame).
  Future<void> saveNow() async {
    _debounce?.cancel();
    await _save();
  }

  Future<void> delete(String id) async {
    _debounce?.cancel();
    await ProjectStore.delete(id);
    // Deleting happens on Home, so nothing else needs opening.
    state = ProjectsState(
        currentId: id == state.currentId ? null : state.currentId, projects: ProjectStore.all());
  }

  Future<void> _load(ProjectDoc doc) async {
    _restoring = true;
    try {
      state = ProjectsState(currentId: doc.id, projects: state.projects);
      await restoreProject(ref, doc);
      // Files from projects saved before tracks aren't stored as assets yet.
      _savedAssets
        ..clear()
        ..addAll(ref.read(assetsProvider).keys.where((a) => ProjectStore.asset(doc.id, a) != null));
      _savedBackground = ref.read(backgroundProvider).imageBytes;
      await ProjectStore.setLastOpened(doc.id);
    } finally {
      _restoring = false;
      _debounce?.cancel();
    }
    state = ProjectsState(currentId: doc.id, projects: ProjectStore.all());
  }

  void _schedule() {
    if (_restoring || state.currentId == null) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), _save);
  }

  /// Saves now if a save is pending (before switching projects).
  Future<void> _flush() async {
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      await _save();
    }
  }

  Future<void> _save() async {
    final id = state.currentId;
    if (id == null || _restoring) return;
    final old = ProjectStore.get(id);
    final now = DateTime.now().millisecondsSinceEpoch;
    final doc = ProjectDoc(id, {
      'createdAt': old?.data['createdAt'] ?? now,
      ...captureProject(ref),
      'updatedAt': now,
      'thumbnail': ref.read(sceneControllerProvider)?.snapshot() ?? old?.thumbnail,
    });
    await ProjectStore.put(doc);

    // Store new media files, and forget ones taken out of the library.
    final assets = ref.read(assetsProvider);
    final used = assets.keys.toSet();
    for (final assetId in used.difference(_savedAssets)) {
      final asset = assets[assetId];
      if (asset == null) continue;
      await ProjectStore.putAsset(id, assetId, asset.bytes);
      _savedAssets.add(assetId);
    }
    if (_savedAssets.difference(used).isNotEmpty) {
      await ProjectStore.keepAssets(id, used);
      _savedAssets.retainAll(used);
    }
    if (ProjectStore.media(id, MediaSlot.screen) != null) {
      await ProjectStore.putMedia(id, MediaSlot.screen, null); // moved onto the timeline
    }
    final background = ref.read(backgroundProvider).imageBytes;
    if (!identical(background, _savedBackground)) {
      await ProjectStore.putMedia(id, MediaSlot.background, background);
      _savedBackground = background;
    }
    state = ProjectsState(currentId: id, projects: ProjectStore.all());
  }
}

final projectsProvider = NotifierProvider<ProjectsNotifier, ProjectsState>(ProjectsNotifier.new);
