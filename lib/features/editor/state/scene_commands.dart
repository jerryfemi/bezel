import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../scene3d/scene_pose.dart';
import '../../tools/device/device_selection.dart';
import 'scene_provider.dart';

/// Device commands shared by the rail, the zoom menu and the keyboard.
class SceneCommands {
  const SceneCommands(this.ref);

  final WidgetRef ref;

  /// M: drag moves the device, or drag turns it.
  void toggleMove() {
    final moving = ref.read(sceneInteractionModeProvider) == SceneInteractionMode.move;
    final next = moving ? SceneInteractionMode.rotate : SceneInteractionMode.move;
    ref.read(sceneInteractionModeProvider.notifier).state = next;
    ref.read(sceneControllerProvider)?.setMoveMode(next == SceneInteractionMode.move);
  }

  /// F: straight on, at the device's own starting zoom.
  void faceFront() => ref.read(sceneControllerProvider)?.setPose(ScenePose(zoom: _defaultZoom));

  /// Ctrl+= / Ctrl+−: zoom the device a step.
  void zoomBy(double step) {
    final scene = ref.read(sceneControllerProvider);
    if (scene == null) return;
    final pose = scene.pose.value;
    scene.setPose(pose.copyWith(zoom: (pose.zoom + step).clamp(0.5, 2.5)));
  }

  /// Ctrl+0: back to the device's starting zoom.
  void zoomToFit() {
    final scene = ref.read(sceneControllerProvider);
    scene?.setPose(scene.pose.value.copyWith(zoom: _defaultZoom));
  }

  double get _defaultZoom => ref.read(deviceSelectionProvider).profile?.defaultZoom ?? 1;
}
