/// Every editor shortcut, for the ? sheet. The keys themselves are handled
/// in editor_shortcuts.dart; keep the two in step.
class ShortcutInfo {
  const ShortcutInfo(this.keys, this.action);

  final String keys;
  final String action;
}

const shortcutGroups = <String, List<ShortcutInfo>>{
  'Playback': [
    ShortcutInfo('Space', 'Play / pause'),
    ShortcutInfo('← →', 'Back / forward a frame (Shift: a second)'),
    ShortcutInfo('Home  End', 'Jump to the start / end'),
  ],
  'Timeline': [
    ShortcutInfo('S', 'Split'),
    ShortcutInfo('Delete', 'Delete'),
    ShortcutInfo('K', 'Add a keyframe'),
    ShortcutInfo('Ctrl D', 'Duplicate'),
    ShortcutInfo('Ctrl C  Ctrl V', 'Copy / paste at the playhead'),
    ShortcutInfo('Ctrl Z  Ctrl Shift Z', 'Undo / redo'),
  ],
  'Text': [
    ShortcutInfo('T', 'Text tool: click the canvas to add text, drag for a set width'),
    ShortcutInfo('Double-click', 'Type in a text box; highlight words to restyle them'),
    ShortcutInfo('Esc', 'Finish typing / deselect'),
  ],
  'Device': [
    ShortcutInfo('M', 'Switch between Move and Turn'),
    ShortcutInfo('F', 'Face the front'),
    ShortcutInfo('+  −', 'Zoom in / out'),
    ShortcutInfo('0', 'Zoom to fit'),
  ],
  'Panels': [
    ShortcutInfo('1 – 5', 'Device, Media, Text tool, Motion, Audio'),
    ShortcutInfo('Esc', 'Close the panel / deselect'),
    ShortcutInfo('Ctrl \\', 'Hide all panels'),
  ],
  'File': [
    ShortcutInfo('Ctrl I', 'Import a screenshot or recording'),
    ShortcutInfo('Ctrl E', 'Export'),
    ShortcutInfo('?', 'Show these shortcuts'),
  ],
};
