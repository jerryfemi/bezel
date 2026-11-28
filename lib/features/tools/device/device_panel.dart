import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/panel_section.dart';
import '../../../core/widgets/swatch_button.dart';
import '../../scene3d/device_catalog.dart';
import 'device_selection.dart';
import 'device_tile.dart';

/// The Device panel: every device, grouped into phones, tablets and
/// computers, then the finishes the chosen one comes in.
class DevicePanel extends ConsumerWidget {
  const DevicePanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(deviceSelectionProvider);
    final notifier = ref.read(deviceSelectionProvider.notifier);
    final finishes = selection.profile?.finishes ?? const [];

    Widget group(DeviceKind kind) => PanelSection(
          title: kind.label,
          child: GridView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              mainAxisExtent: 158,
            ),
            children: [
              for (final entry in deviceCatalog.where((e) => e.kind == kind))
                DeviceTile(
                  label: entry.label,
                  meta: selection.loading && entry.id == selection.entry.id ? 'Loading…' : kind.label.substring(0, kind.label.length - 1),
                  thumbUrl: entry.thumbUrl,
                  selected: entry.id == selection.entry.id,
                  onTap: () => notifier.select(entry),
                ),
            ],
          ),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // Finishes first: they belong to the device already on the canvas.
      if (finishes.length > 1) ...[
        PanelSection(
          title: 'Finish',
          trailing: Text(selection.finish?.name ?? '', style: BezelType.label),
          child: Wrap(children: [
            for (final f in finishes)
              SwatchButton(
                color: f.body,
                label: f.name,
                selected: f.id == selection.finishId,
                onTap: () => notifier.setFinish(f.id),
              ),
          ]),
        ),
        const SizedBox(height: 18),
      ],
      if (selection.error != null) ...[
        Text(selection.error!, style: BezelType.label.copyWith(color: BezelColors.danger)),
        const SizedBox(height: 10),
      ],
      for (final kind in DeviceKind.values) ...[
        group(kind),
        const SizedBox(height: 16),
      ],
    ]);
  }
}
