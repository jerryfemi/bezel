import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import '../../../core/web/blob_url.dart';
import '../../projects/data/project_store.dart';
import '../../projects/model/project_doc.dart';
import '../store_files.dart';
import '../store_interop.dart';

/// One open store set. The 3D view (web/scene/store) does the editing and
/// keeps the undo history; this holds what the panels show, passes their
/// changes on, and saves the project shortly after every change.
class StoreController extends ChangeNotifier {
  StoreController(this.projectId, {required this.onSaved});

  final String projectId;

  /// Called after each save (Home's list refreshes from it).
  final VoidCallback onSaved;

  StoreHandle? _handle;
  Timer? _debounce;
  bool _disposed = false;

  /// The set as last reported by the view (see web/scene/store/model.js).
  Map<String, dynamic> storeSet = const {};

  /// The selected item, or null when nothing is selected.
  Map<String, dynamic>? selected;
  bool canUndo = false;
  bool canRedo = false;
  String title = 'App Store screenshots';
  bool cutLines = true;
  final assets = <StoreAsset>[];
  final urls = <String, String>{}; // asset id -> blob: URL

  bool get ready => _handle != null;
  int get count => (storeSet['count'] as num?)?.toInt() ?? 5;
  String? get selectedType => selected?['type'] as String?;

  /// Connects the mounted view and opens the saved set in it.
  void attach(StoreHandle handle) {
    _handle = handle;
    final doc = ProjectStore.get(projectId);
    if (doc == null) return;
    title = doc.title;
    for (final raw in (doc.data['storeAssets'] as List?) ?? const []) {
      final asset = assetFromMap((raw as Map).cast<String, dynamic>());
      final bytes = ProjectStore.asset(projectId, asset.id);
      if (bytes == null) continue;
      assets.add(asset);
      urls[asset.id] = blobUrlFor(bytes, asset.mime);
      handle.addAsset(asset.id, urls[asset.id]!);
    }
    storeSet = doc.section('store') ?? {'v': 1, 'size': 'iphone69', 'count': 5, 'layout': 'panorama', 'seed': {'assets': <String>[]}};
    handle.load(jsonEncode(storeSet));
    notifyListeners();
  }

  // ---- From the view ------------------------------------------------------

  void onChange(String json) {
    storeSet = (jsonDecode(json) as Map).cast<String, dynamic>();
    if (!_disposed) notifyListeners(); // the panels show the set (device, background…)
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), save);
  }

  void onState(String json) {
    final state = (jsonDecode(json) as Map).cast<String, dynamic>();
    selected = (state['selected'] as Map?)?.cast<String, dynamic>();
    canUndo = state['canUndo'] == true;
    canRedo = state['canRedo'] == true;
    if (!_disposed) notifyListeners();
  }

  // ---- To the view --------------------------------------------------------

  /// Changes the selected item (or, with [id] 'set', the set itself).
  void update(String id, Map<String, Object?> patch) => _handle?.update(id, jsonEncode(patch));

  void updateSelected(Map<String, Object?> patch) {
    final id = selected?['id'] as String?;
    if (id != null) update(id, patch);
  }

  void command(String name, [String? arg]) => _handle?.command(name, arg);

  void setCutLines(bool on) {
    cutLines = on;
    _handle?.setCutLines(on);
    notifyListeners();
  }

  /// Picks screenshots and keeps them with the project. Returns their ids.
  Future<List<String>> addScreenshots() async {
    final shots = await pickScreenshots();
    if (shots.isEmpty) return const [];
    final kept = await keepScreenshots(projectId, shots);
    for (var i = 0; i < kept.length; i++) {
      final a = kept[i];
      final bytes = shots[i].bytes;
      assets.add(a);
      urls[a.id] = blobUrlFor(bytes, a.mime);
      _handle?.addAsset(a.id, urls[a.id]!);
    }
    await save();
    return [for (final a in kept) a.id];
  }

  /// Adds a phone for each picked screenshot.
  Future<void> addPhones() async {
    for (final id in await addScreenshots()) {
      command('addPhone', id);
    }
  }

  /// Puts a new screenshot on the selected phone.
  Future<void> replaceScreenshot() async {
    final ids = await addScreenshots();
    if (ids.isNotEmpty) command('replace', ids.first);
  }

  Future<String?> exportSet() async {
    final name = title.trim().isEmpty ? 'screenshots' : title.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final json = await _handle?.exportSet(name).toDart;
    return json?.toDart;
  }

  Future<bool> copyScreen() async => (await _handle?.copyScreen().toDart)?.toDart ?? false;

  void rename(String next) {
    final name = next.trim();
    if (name.isEmpty || name == title) return;
    title = name;
    notifyListeners();
    save();
  }

  /// Writes the set, its screenshots list and a fresh thumbnail.
  Future<void> save() async {
    _debounce?.cancel();
    final old = ProjectStore.get(projectId);
    if (old == null) return;
    await ProjectStore.put(ProjectDoc(projectId, {
      ...old.data,
      'title': title,
      'device': storeSet['device'] ?? old.data['device'],
      'store': storeSet,
      'storeAssets': [for (final a in assets) assetToMap(a)],
      'updatedAt': DateTime.now().millisecondsSinceEpoch,
      'thumbnail': _handle?.snapshot() ?? old.thumbnail,
    }));
    onSaved();
  }

  @override
  void dispose() {
    _disposed = true;
    _debounce?.cancel();
    _handle?.dispose();
    _handle = null;
    super.dispose();
  }
}
