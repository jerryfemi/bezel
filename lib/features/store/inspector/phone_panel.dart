import 'package:flutter/material.dart';

import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/chip_button.dart';
import '../../../core/widgets/panel_section.dart';
import '../../../core/widgets/slider_row.dart';
import '../state/store_controller.dart';
import 'inspector_kit.dart';

/// The selected phone: its screenshot, size and angle, and its order.
class PhonePanel extends StatelessWidget {
  const PhonePanel({super.key, required this.controller, required this.item});

  final StoreController controller;
  final Map<String, dynamic> item;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final assetId = item['asset'] as String?;
    final url = assetId == null ? null : c.urls[assetId];
    final name = c.assets.where((a) => a.id == assetId).map((a) => a.name).firstOrNull;
    void put(String key, double v) => c.updateSelected({key: v});

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PanelSection(
        title: 'Screenshot',
        child: Row(children: [
          Container(
            width: 30,
            height: 62,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(color: const Color(0xFF0B0B0E), borderRadius: BorderRadius.circular(5)),
            child: url == null ? null : Image.network(url, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(name ?? 'No screenshot yet',
                style: BezelType.label, maxLines: 2, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          ChipButton(icon: BezelIcons.addFile, label: 'Replace', onTap: c.replaceScreenshot),
        ]),
      ),
      const SizedBox(height: 20),
      PanelSection(
        title: 'Size and angle',
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SliderRow(label: 'Size', value: numOf(item, 'h', 0.8), min: 0.2, max: 1.6, format: percent,
              onChanged: (v) => put('h', v)),
          SliderRow(label: 'Turn', value: numOf(item, 'turn', 0), min: -70, max: 70, format: degrees,
              onChanged: (v) => put('turn', v)),
          SliderRow(label: 'Tilt', value: numOf(item, 'tilt', 0), min: -30, max: 60, format: degrees,
              onChanged: (v) => put('tilt', v)),
          SliderRow(label: 'Roll', value: numOf(item, 'roll', 0), min: -180, max: 180, format: degrees,
              onChanged: (v) => put('roll', v)),
        ]),
      ),
      const SizedBox(height: 20),
      PanelSection(
        title: 'Order',
        child: Row(children: [
          ChipButton(icon: BezelIcons.forward, label: 'Forward', onTap: () => c.command('forward')),
          const SizedBox(width: 6),
          ChipButton(icon: BezelIcons.backward, label: 'Back', onTap: () => c.command('back')),
        ]),
      ),
    ]);
  }
}
