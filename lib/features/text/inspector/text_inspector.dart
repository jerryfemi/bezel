import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_type.dart';
import '../../../core/color/color_code.dart';
import '../../../core/widgets/chip_button.dart';
import '../../../core/widgets/color_code_field.dart';
import '../../../core/widgets/icon_segmented_control.dart';
import '../../../core/widgets/panel_section.dart';
import '../../../core/widgets/slider_row.dart';
import '../../../core/widgets/swatch_button.dart';
import '../../timeline/widgets/inspector/inspector_panel.dart';
import '../canvas/text_inline_editor.dart';
import '../model/rich_edit.dart';
import '../model/text_box.dart';
import '../model/text_run.dart';
import '../state/text_actions.dart';
import '../state/text_selection.dart';
import 'font_picker.dart';
import 'frame_align_row.dart';

/// Colours offered for text (any other can be typed).
const textColors = <(String, String)>[
  ('White', '#F5F5F7'),
  ('Ink', '#111114'),
  ('Lime', '#C8FF3D'),
  ('Sky', '#8FB0FF'),
  ('Cobalt', '#2F62E0'),
  ('Coral', '#FF7A59'),
  ('Sand', '#E8DCCB'),
  ('Grey', '#B4B8C2'),
];

/// The right panel for a text box. With characters highlighted while
/// typing, the type settings change just those ("Selection"); otherwise
/// they change the whole box.
class TextInspector extends ConsumerWidget {
  const TextInspector({super.key, required this.when});

  /// The clip's time on the timeline, shown under the title.
  final String when;

  static const _aligns = {
    TextBoxAlign.left: (Icons.format_align_left, 'Align left'),
    TextBoxAlign.center: (Icons.format_align_center, 'Align centre'),
    TextBoxAlign.right: (Icons.format_align_right, 'Align right'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inspected = ref.watch(inspectedTextProvider);
    if (inspected == null) return const SizedBox.shrink();
    final target = inspected.ref;
    final box = inspected.box;
    final ranged = ref.watch(styledRangeProvider);
    final range = ref.watch(textRangeProvider);
    final style = ranged && range != null ? styleAt(box.runs, range.start + 1) : box.runs.first;
    final actions = TextActions(ref);
    void restyle(TextRun Function(TextRun) change) => actions.style(target, change);

    return TapRegion(
      groupId: textEditGroup,
      child: InspectorPanel(
        title: ranged ? 'Selection' : 'Text',
        subtitle: ranged ? 'Changes apply to the highlighted text' : when,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PanelSection(
            title: 'Typeface',
            child: FontPicker(selected: style.font, onChanged: (f) => restyle((r) => r.copyWith(font: f))),
          ),
          const SizedBox(height: 12),
          SliderRow(
            label: 'Size',
            value: style.size,
            min: 0.015,
            max: 0.3,
            // As pixels in a 1080p video, which is how people think of it.
            format: (v) => '${(v * 1080).round()}',
            onChanged: (v) => restyle((r) => r.copyWith(size: v)),
          ),
          const SizedBox(height: 14),
          PanelSection(
            title: 'Colour',
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Wrap(children: [
                for (final (name, hex) in textColors)
                  SwatchButton(
                    color: parseColorCode(hex)!,
                    label: name,
                    size: 22,
                    selected: style.color.toUpperCase() == hex,
                    onTap: () => restyle((r) => r.copyWith(color: hex)),
                  ),
              ]),
              const SizedBox(height: 8),
              ColorCodeField(
                value: parseColorCode(style.color) ?? Colors.white,
                onChanged: (c) => restyle((r) => r.copyWith(color: hexCode(c))),
              ),
            ]),
          ),
          if (!ranged) ...[
            const SizedBox(height: 16),
            PanelSection(
              title: 'Align text',
              child: IconSegmentedControl<TextBoxAlign>(
                options: _aligns,
                selected: box.align,
                onChanged: (a) => actions.setAlign(target, a),
              ),
            ),
            const SizedBox(height: 12),
            SliderRow(
              label: 'Line height',
              value: box.lineHeight,
              min: 0.8,
              max: 2,
              format: (v) => v.toStringAsFixed(2),
              onChanged: (v) => actions.setLineHeight(target, v),
            ),
            const SizedBox(height: 14),
            PanelSection(title: 'Place in frame', child: FrameAlignRow(target: target)),
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              if (box.width != null)
                ChipButton(
                  icon: Icons.swap_horiz,
                  label: 'Grow with text',
                  onTap: () => actions.setWidth(target, null),
                ),
              ChipButton(
                icon: Icons.delete_outline,
                label: 'Delete text',
                onTap: () => actions.deleteBox(target),
              ),
            ]),
          ] else ...[
            const SizedBox(height: 12),
            Text('Box settings come back when nothing is highlighted.',
                style: BezelType.caption.copyWith(height: 1.45)),
          ],
        ]),
      ),
    );
  }
}
