import 'package:flutter/material.dart';

import '../../../core/widgets/panel_section.dart';
import '../../../core/widgets/segmented_control.dart';
import '../../../core/widgets/slider_row.dart';
import '../state/store_controller.dart';
import 'inspector_kit.dart';

/// The selected shape (a circle or ring behind the phones).
class ShapePanel extends StatelessWidget {
  const ShapePanel({super.key, required this.controller, required this.item});

  final StoreController controller;
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PanelSection(
        title: 'Style',
        child: SegmentedControl<bool>(
          options: const [false, true],
          selected: item['ring'] == true,
          labelOf: (ring) => ring ? 'Ring' : 'Filled',
          onChanged: (ring) => c.updateSelected({'ring': ring}),
        ),
      ),
      const SizedBox(height: 20),
      PanelSection(title: 'Colour', child: ColorRow(value: item['color'], onPick: (hex) => c.updateSelected({'color': hex}))),
      const SizedBox(height: 20),
      SliderRow(label: 'Size', value: numOf(item, 'r', 0.3), min: 0.03, max: 1.2, format: percent,
          onChanged: (v) => c.updateSelected({'r': v})),
      SliderRow(label: 'Opacity', value: numOf(item, 'opacity', 1), min: 0.1, max: 1, format: percent,
          onChanged: (v) => c.updateSelected({'opacity': v})),
    ]);
  }
}
