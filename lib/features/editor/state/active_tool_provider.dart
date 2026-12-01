import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../text/state/text_selection.dart';
import 'editor_tool.dart';

/// Which tool panel is open above the dock, if any.
class ActiveToolNotifier extends Notifier<EditorTool?> {
  @override
  EditorTool? build() => null;

  /// Opens [tool], or closes it if it is already open. Text has no panel:
  /// it turns the Text tool on (click the canvas to place a box) or off.
  void toggle(EditorTool tool) {
    if (tool == EditorTool.text) {
      final placing = ref.read(textPlacingProvider.notifier);
      placing.state = !placing.state;
      return;
    }
    state = state == tool ? null : tool;
  }

  void open(EditorTool tool) {
    if (tool == EditorTool.text) {
      ref.read(textPlacingProvider.notifier).state = true;
      return;
    }
    state = tool;
  }

  void close() => state = null;
}

final activeToolProvider =
    NotifierProvider<ActiveToolNotifier, EditorTool?>(ActiveToolNotifier.new);
