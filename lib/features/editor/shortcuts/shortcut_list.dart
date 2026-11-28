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
  'Device': [
    ShortcutInfo('M', 'Switch between Move and Turn'),
    ShortcutInfo('F', 'Face the front'),
    ShortcutInfo('Ctrl =  Ctrl −', 'Zoom in / out'),
    ShortcutInfo('Ctrl 0', 'Zoom to fit'),
  ],
  'Panels': [
    ShortcutInfo('1 – 5', 'Device, Media, Text, Motion, Audio'),
    ShortcutInfo('Esc', 'Close the panel / deselect'),
    ShortcutInfo('Ctrl \\', 'Hide all panels'),
  ],
  'File': [
    ShortcutInfo('Ctrl S', 'Save now'),
    ShortcutInfo('Ctrl I', 'Import a screenshot or recording'),
    ShortcutInfo('Ctrl E', 'Export'),
    ShortcutInfo('?', 'Show these shortcuts'),
  ],
};
