import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/panel_section.dart';
import '../../../core/widgets/segmented_control.dart';
import '../../../core/widgets/slider_row.dart';
import '../state/store_controller.dart';
import 'inspector_kit.dart';

const _fonts = {'bricolage': 'Bricolage', 'archivo': 'Archivo', 'inter': 'Inter', 'instrumentSerif': 'Serif'};
const _aligns = {'left': 'Left', 'center': 'Centre', 'right': 'Right'};

/// The selected text: its words, typeface, size, alignment and colours.
class TextPanel extends StatefulWidget {
  const TextPanel({super.key, required this.controller, required this.item});

  final StoreController controller;
  final Map<String, dynamic> item;

  @override
  State<TextPanel> createState() => _TextPanelState();
}

class _TextPanelState extends State<TextPanel> {
  late final _text = TextEditingController(text: widget.item['text'] as String? ?? '');
  final _focus = FocusNode();

  @override
  void didUpdateWidget(TextPanel old) {
    super.didUpdateWidget(old);
    // Typed on the canvas: show it here too, unless typing here.
    final next = widget.item['text'] as String? ?? '';
    if (!_focus.hasFocus && next != _text.text) _text.text = next;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final item = widget.item;
    final font = _fonts.containsKey(item['font']) ? item['font'] as String : 'bricolage';
    final align = _aligns.containsKey(item['align']) ? item['align'] as String : 'left';

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PanelSection(
        title: 'Text',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          TextField(
            controller: _text,
            focusNode: _focus,
            minLines: 2,
            maxLines: 5,
            style: BezelType.body,
            cursorColor: BezelColors.accentLine,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: const Color(0x0AFFFFFF),
              contentPadding: const EdgeInsets.all(10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: BezelColors.stroke),
              ),
            ),
            onChanged: (v) => c.updateSelected({'text': v}),
          ),
          const SizedBox(height: 6),
          Text('Put words between *stars* to use the accent colour.', style: BezelType.caption),
        ]),
      ),
      const SizedBox(height: 18),
      PanelSection(
        title: 'Typeface',
        child: SegmentedControl<String>(
          options: _fonts.keys.toList(),
          selected: font,
          labelOf: (f) => _fonts[f]!,
          onChanged: (f) => c.updateSelected({'font': f}),
        ),
      ),
      const SizedBox(height: 14),
      SliderRow(
        label: 'Size', value: numOf(item, 'size', 0.05), min: 0.02, max: 0.14,
        format: (v) => '${(v * 1000).round()}', onChanged: (v) => c.updateSelected({'size': v}),
      ),
      const SizedBox(height: 10),
      SegmentedControl<String>(
        options: _aligns.keys.toList(),
        selected: align,
        labelOf: (a) => _aligns[a]!,
        onChanged: (a) => c.updateSelected({'align': a}),
      ),
      const SizedBox(height: 18),
      PanelSection(title: 'Colour', child: ColorRow(value: item['color'], onPick: (hex) => c.updateSelected({'color': hex}))),
      const SizedBox(height: 12),
      PanelSection(title: 'Accent', child: ColorRow(value: item['accent'], onPick: (hex) => c.updateSelected({'accent': hex}))),
    ]);
  }
}
