import 'dart:js_interop';

import '../projects/model/project_doc.dart';
import '../scene3d/bezel_scene_interop.dart';
import '../scene3d/device_catalog.dart';

bool _started = false;

/// While Home is open, loads the default device and the devices of the
/// latest projects into the browser cache, so a project opens with its
/// device ready. Runs once per visit to the app.
Future<void> prefetchDevices(List<ProjectDoc> projects) async {
  if (_started) return;
  _started = true;
  final ids = {
    for (final p in projects.take(3))
      if (p.deviceId.isNotEmpty) p.deviceId,
    deviceCatalog.first.id,
  };
  final urls = [
    for (final e in deviceCatalog)
      if (ids.contains(e.id)) e.baseUrl,
  ];
  try {
    await bezelSceneReady.toDart;
    await bezelSceneApi?.prefetchDevices([for (final u in urls) u.toJS].toJS).toDart;
  } catch (_) {
    // Only a head start; the editor loads the device either way.
  }
}
