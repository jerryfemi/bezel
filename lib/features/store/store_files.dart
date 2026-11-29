import 'dart:js_interop';
import 'dart:typed_data';

import '../../core/web/blob_url.dart';
import '../projects/data/project_store.dart';
import '../projects/model/project_doc.dart';
import '../scene3d/bezel_scene_interop.dart';
import 'store_interop.dart';
import 'store_options.dart';

/// A screenshot picked from the computer.
typedef PickedShot = ({String name, String type, Uint8List bytes});

/// One screenshot kept with a store set: its id, name and type.
typedef StoreAsset = ({String id, String name, String mime});

/// Opens the file picker for screenshots (several at once). Empty if cancelled.
Future<List<PickedShot>> pickScreenshots() async {
  if (bezelStoreApi == null) await bezelSceneReady.toDart;
  final files = await bezelStoreApi!.pickFiles('image/*').toDart;
  return [
    for (final f in files.toDart) (name: f.name, type: f.type, bytes: f.bytes.toDart),
  ];
}

/// Saves [shots] as project [projectId]'s files. Returns them with new ids.
Future<List<StoreAsset>> keepScreenshots(String projectId, List<PickedShot> shots) async {
  final stamp = DateTime.now().microsecondsSinceEpoch;
  final kept = <StoreAsset>[];
  for (var i = 0; i < shots.length; i++) {
    final shot = shots[i];
    final id = 'a$stamp$i';
    await ProjectStore.putAsset(projectId, id, shot.bytes);
    kept.add((id: id, name: shot.name, mime: mimeTypeFor(shot.name, reported: shot.type)));
  }
  return kept;
}

Map<String, Object> assetToMap(StoreAsset a) => {'id': a.id, 'name': a.name, 'mime': a.mime};

StoreAsset assetFromMap(Map<String, dynamic> m) =>
    (id: m['id'] as String, name: m['name'] as String? ?? '', mime: m['mime'] as String? ?? 'image/png');

/// Creates a store set project, already laid out in [layout] with [shots]
/// on its phones, and saves it. Returns the project id.
Future<String> createStoreProject({
  required StoreLayout layout,
  required StoreSize size,
  required List<PickedShot> shots,
}) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  final id = 'p$now';
  final assets = await keepScreenshots(id, shots);
  final count = shots.length > 5 && layout != StoreLayout.panorama
      ? shots.length.clamp(1, maxStoreScreens)
      : 5;
  await ProjectStore.put(ProjectDoc(id, {
    'createdAt': now,
    'updatedAt': now,
    'kind': 'store',
    'title': size == StoreSize.play ? 'Play Store screenshots' : 'App Store screenshots',
    'device': size.device,
    'storeAssets': [for (final a in assets) assetToMap(a)],
    'store': {
      'v': 1,
      'size': size.name,
      'count': count,
      'layout': layout.name,
      'device': size.device,
      'seed': {'assets': [for (final a in assets) a.id]},
    },
  }));
  return id;
}
