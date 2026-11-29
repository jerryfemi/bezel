import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/panel_section.dart';
import '../../motion/state/timeline_provider.dart';
import '../../motion/widgets/format_time.dart';
import '../../timeline/model/tracks.dart';
import '../../timeline/state/tracks_provider.dart';
import '../../timeline/widgets/inspector/inspector_panel.dart';
import '../../tools/background/background_panel.dart';
import '../../tools/light/light_panel.dart';
import 'frame_size_field.dart';

/// The right panel when nothing is selected: the video as a whole, like a
/// frame in Figma. Size, length, background and lighting.
class ProjectSettingsPanel extends ConsumerWidget {
  const ProjectSettingsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final length = clipLength(ref.watch(tracksProvider), ref.watch(timelineProvider).duration);
    return InspectorPanel(
      title: 'Video',
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const PanelSection(title: 'Size', child: FrameSizeField()),
        const SizedBox(height: 16),
        PanelSection(
          title: 'Length',
          trailing: Text(length > 0 ? formatClipTime(length) : 'Still', style: BezelType.mono),
          child: const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
        const PanelSection(title: 'Background', child: BackgroundPanel()),
        const SizedBox(height: 18),
        const PanelSection(title: 'Lighting', child: LightPanel()),
      ]),
    );
  }
}
