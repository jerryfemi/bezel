import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/bezel_metrics.dart';
import '../export/state/export_provider.dart';
import '../timeline/widgets/timeline_shortcuts.dart';
import 'canvas/canvas_stage.dart';
import 'chrome/corner_bar.dart';
import 'chrome/export_popover.dart';
import 'chrome/project_pill.dart';
import 'editor_chrome.dart';
import 'state/active_tool_provider.dart';
import 'state/scene_bootstrap.dart';

/// The editor at /studio/<id>, canvas first: the frame in the middle, the
/// tools rail and its panel on the left, the selection's settings on the
/// right, and the timeline docked along the bottom.
class EditorPage extends ConsumerStatefulWidget {
  const EditorPage({super.key});

  @override
  ConsumerState<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends ConsumerState<EditorPage> {
  @override
  void deactivate() {
    // Leaving the editor (Home button or the browser's back): save while
    // the 3D view is still there to take the thumbnail.
    detachScene(ref);
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          ref.read(activeToolProvider.notifier).close();
          ref.read(exportSheetOpenProvider.notifier).state = false;
        },
      },
      child: Focus(
        autofocus: true,
        child: TimelineShortcuts(
          child: Scaffold(
            body: Stack(children: const [
              Positioned.fill(child: RepaintBoundary(child: CanvasStage())),
              Positioned.fill(child: EditorChrome()),
              Positioned(top: BezelSpace.edge, left: BezelSpace.edge, child: ProjectPill()),
              Positioned(top: BezelSpace.edge, right: BezelSpace.edge, child: CornerBar()),
              Positioned(top: BezelSpace.edge + 48, right: BezelSpace.edge, child: ExportPopover()),
            ]),
          ),
        ),
      ),
    );
  }
}
