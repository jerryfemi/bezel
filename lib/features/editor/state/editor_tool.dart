import 'package:flutter/material.dart';

import '../../../app/theme/bezel_icons.dart';

/// The tools on the left rail, top to bottom. Each opens a panel beside it.
/// Settings for the video as a whole (size, background, light) are in the
/// right panel when nothing is selected.
enum EditorTool {
  device('Device', BezelIcons.device),
  media('Media', BezelIcons.media),
  text('Text', BezelIcons.text),
  motion('Motion', BezelIcons.motionTool),
  audio('Audio', BezelIcons.audio);

  const EditorTool(this.label, this.icon);

  final String label;
  final IconData icon;
}
