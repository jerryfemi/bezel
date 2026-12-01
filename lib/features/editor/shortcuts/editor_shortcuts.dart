import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../export/state/export_provider.dart';
import '../../timeline/state/playhead_provider.dart';
import '../../timeline/state/timeline_actions.dart';
import '../state/active_tool_provider.dart';
import '../state/editor_layout.dart';
import '../state/editor_tool.dart';
import '../state/scene_commands.dart';
import 'shortcut_sheet.dart';
import '../../text/state/text_actions.dart';

/// Editor keyboard shortcuts (listed in shortcut_list.dart for the ? sheet).
/// Listened for app-wide, so they work whatever was clicked last (the 3D
/// view takes focus away from Flutter). Single keys are ignored while
/// typing; Ctrl/⌘ keys still work then, except copy, paste and undo, which
/// belong to the text field.
class EditorShortcuts extends ConsumerStatefulWidget {
  const EditorShortcuts({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<EditorShortcuts> createState() => _EditorShortcutsState();
}

class _EditorShortcutsState extends ConsumerState<EditorShortcuts> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool get _typing {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context == null) return false;
    return context.widget is EditableText ||
        context.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _onKey(KeyEvent e) {
    if (e is KeyUpEvent || !mounted) return false;
    final keys = HardwareKeyboard.instance;
    final command = keys.isControlPressed || keys.isMetaPressed;
    final repeat = e is KeyRepeatEvent;
    final typing = _typing;
    if (command) return _command(e.logicalKey, keys.isShiftPressed, repeat, typing);
    if (typing || keys.isAltPressed) return false;
    return _single(e.logicalKey, e.character, keys.isShiftPressed, repeat);
  }

  /// Ctrl/⌘ + key.
  bool _command(LogicalKeyboardKey key, bool shift, bool repeat, bool typing) {
    final actions = TimelineActions(ref);
    // Inside a text field these mean what they always mean.
    if (typing && const {'Z', 'Y', 'C', 'V', 'X', 'A'}.contains(key.keyLabel.toUpperCase())) {
      return false;
    }
    // Ctrl+S, Ctrl+= / − / 0 stay the browser's (save page, page zoom):
    // people rely on them. Bezel saves on its own, and the device zooms with
    // plain + − 0.
    if (repeat) return false;
    switch (key) {
      case LogicalKeyboardKey.keyZ:
        shift ? actions.redo() : actions.undo();
      case LogicalKeyboardKey.keyY:
        actions.redo();
      case LogicalKeyboardKey.keyD:
        actions.duplicate();
      case LogicalKeyboardKey.keyC:
        actions.copy();
      case LogicalKeyboardKey.keyV:
        actions.paste();
      case LogicalKeyboardKey.keyI:
        actions.importMedia();
      case LogicalKeyboardKey.keyE:
        ref.read(activeToolProvider.notifier).close();
        ref.read(exportSheetOpenProvider.notifier).state = true;
      case LogicalKeyboardKey.backslash:
        final hidden = ref.read(chromeHiddenProvider.notifier);
        hidden.state = !hidden.state;
      default:
        return false;
    }
    return true;
  }

  /// A key on its own.
  bool _single(LogicalKeyboardKey key, String? character, bool shift, bool repeat) {
    final actions = TimelineActions(ref);
    // Arrows repeat while held; everything else fires once per press.
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.arrowRight) {
      final step = shift ? 1.0 : 1 / 30;
      final t = ref.read(playheadProvider) + (key == LogicalKeyboardKey.arrowLeft ? -step : step);
      actions.seek(t.clamp(0.0, actions.length > 0 ? actions.length : 0.0));
      return true;
    }
    // Zoom repeats while held too.
    if (key == LogicalKeyboardKey.equal || key == LogicalKeyboardKey.add ||
        key == LogicalKeyboardKey.numpadAdd) {
      SceneCommands(ref).zoomBy(0.1);
      return true;
    }
    if (key == LogicalKeyboardKey.minus || key == LogicalKeyboardKey.numpadSubtract) {
      SceneCommands(ref).zoomBy(-0.1);
      return true;
    }
    if (repeat) return false;
    if (key == LogicalKeyboardKey.digit0 || key == LogicalKeyboardKey.numpad0) {
      SceneCommands(ref).zoomToFit();
      return true;
    }
    if (character == '?') {
      showShortcutSheet(context);
      return true;
    }
    const panels = [
      LogicalKeyboardKey.digit1, LogicalKeyboardKey.digit2, LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4, LogicalKeyboardKey.digit5,
    ];
    final panel = panels.indexOf(key);
    if (panel >= 0 && panel < EditorTool.values.length) {
      ref.read(exportSheetOpenProvider.notifier).state = false;
      ref.read(activeToolProvider.notifier).toggle(EditorTool.values[panel]);
      return true;
    }
    switch (key) {
      case LogicalKeyboardKey.space:
        actions.playPause();
      case LogicalKeyboardKey.home:
        actions.seek(0);
      case LogicalKeyboardKey.end:
        actions.seek(actions.length);
      case LogicalKeyboardKey.keyS:
        actions.split();
      case LogicalKeyboardKey.delete || LogicalKeyboardKey.backspace:
        actions.delete();
      case LogicalKeyboardKey.keyK:
        actions.addKeyframe();
      case LogicalKeyboardKey.keyM:
        SceneCommands(ref).toggleMove();
      case LogicalKeyboardKey.keyF:
        SceneCommands(ref).faceFront();
      case LogicalKeyboardKey.keyT:
        TextActions(ref).togglePlacing();
      case LogicalKeyboardKey.escape:
        ref.read(activeToolProvider.notifier).close();
        ref.read(exportSheetOpenProvider.notifier).state = false;
        actions.select(null);
        TextActions(ref).deselect();
      default:
        return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
