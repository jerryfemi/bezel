import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/panel_section.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/segmented_control.dart';
import '../../../core/widgets/slider_row.dart';
import '../../scene3d/device_catalog.dart';
import '../state/store_controller.dart';
import '../store_options.dart';
import 'inspector_kit.dart';

/// Backgrounds that run across the whole set: (name, colour stops).
const _backgrounds = <(String, List<String>)>[
  ('Night', ['#0A1033', '#16286E', '#0B0D14']),
  ('Cobalt', ['#16286E', '#0A1033']),
  ('Lime', ['#C8FF3D', '#C8FF3D']),
  ('Dusk', ['#2A1F3D', '#7A3B69', '#FF7A59']),
  ('Sand', ['#F4F3EE', '#E8DCCB']),
  ('Ocean', ['#0B3B4A', '#2F62E0']),
  ('White', ['#FFFFFF', '#FFFFFF']),
  ('Black', ['#111111', '#111111']),
];

/// With nothing selected: the set's layout, background and size.
class SetPanel extends StatelessWidget {
  const SetPanel({super.key, required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final layout = StoreLayout.values.where((l) => l.name == c.storeSet['layout']).firstOrNull ?? StoreLayout.panorama;
    final bg = (c.storeSet['background'] as Map?)?.cast<String, dynamic>() ?? const {};
    final stops = ((bg['stops'] as List?) ?? const []).cast<String>();
    final size = StoreSize.byId(c.storeSet['size']);
    final kind = size == StoreSize.ipad13 ? DeviceKind.tablet : DeviceKind.phone;
    final device = c.storeSet['device'] as String? ?? size.device;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PanelSection(
        title: 'Layout',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SegmentedControl<StoreLayout>(
            options: StoreLayout.values,
            selected: layout,
            labelOf: (l) => l.label,
            onChanged: (l) => c.command('relayout', l.name),
          ),
          const SizedBox(height: 6),
          Text('Switching lays the set out again. Undo brings yours back.', style: BezelType.caption),
        ]),
      ),
      const SizedBox(height: 20),
      PanelSection(
        title: 'Background',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final (name, colors) in _backgrounds)
              _GradientChip(
                name: name,
                colors: colors,
                selected: stops.join() == colors.join(),
                onTap: () => c.update('set', {'background': {'stops': colors, 'angle': numOf(bg, 'angle', 100)}}),
              ),
          ]),
          const SizedBox(height: 12),
          SliderRow(
            label: 'Direction', value: numOf(bg, 'angle', 100), min: 0, max: 360, format: degrees,
            onChanged: (v) => c.update('set', {'background': {'stops': stops, 'angle': v}}),
          ),
        ]),
      ),
      const SizedBox(height: 20),
      PanelSection(
        title: 'Device · every phone in the set',
        child: Wrap(spacing: 6, runSpacing: 6, children: [
          for (final e in deviceCatalog.where((e) => e.kind == kind))
            _DeviceChip(label: e.label, selected: e.id == device, onTap: () => c.command('setDevice', e.id)),
        ]),
      ),
      const SizedBox(height: 20),
      PanelSection(
        title: 'Size',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(size.label, style: BezelType.label),
          const SizedBox(height: 2),
          Text('${size.pixels} · ${size.note}', style: BezelType.caption),
        ]),
      ),
      const SizedBox(height: 20),
      Text('Click a phone, a headline or a shape to change it.', style: BezelType.caption),
    ]);
  }
}

class _GradientChip extends StatelessWidget {
  const _GradientChip({required this.name, required this.colors, required this.selected, required this.onTap});

  final String name;
  final List<String> colors;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: name,
      child: Pressable(
        onTap: onTap,
        label: name,
        selected: selected,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            gradient: LinearGradient(colors: [for (final h in colors) colorOf(h)]),
            border: Border.all(
              color: selected ? BezelColors.textPrimary : BezelColors.strokeStrong,
              width: selected ? 2 : 1,
            ),
          ),
        ),
      ),
    );
  }
}

class _DeviceChip extends StatelessWidget {
  const _DeviceChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: label,
      selected: selected,
      child: Container(
        height: 30,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? const Color(0x242F62E0) : const Color(0x0AFFFFFF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: selected ? BezelColors.accentLine : BezelColors.stroke),
        ),
        child: Text(label, style: BezelType.label),
      ),
    );
  }
}
