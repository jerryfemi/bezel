import 'package:flutter/material.dart';

import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/floating_surface.dart';
import '../../../core/widgets/icon_tool_button.dart';
import '../state/store_controller.dart';
import 'phone_panel.dart';
import 'set_panel.dart';
import 'shape_panel.dart';
import 'text_panel.dart';

/// The right-hand panel: the selected item's settings, or the set's.
class StoreInspector extends StatelessWidget {
  const StoreInspector({super.key, required this.controller});

  final StoreController controller;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final item = c.selected;
        final it = item ?? const <String, dynamic>{};
        final type = c.selectedType;
        final title = switch (type) { 'phone' => 'Phone', 'text' => 'Text', 'circle' => 'Shape', _ => 'Store set' };
        return FloatingSurface(
          radius: 16,
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 14),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text(title, style: BezelType.title),
              const Spacer(),
              if (item != null) ...[
                IconToolButton(icon: BezelIcons.copy, tooltip: 'Duplicate', shortcut: 'Ctrl D', size: 30,
                    onTap: () => c.command('duplicate')),
                IconToolButton(icon: BezelIcons.delete, tooltip: 'Delete', shortcut: 'Del', size: 30,
                    onTap: () => c.command('delete')),
              ],
            ]),
            const SizedBox(height: 10),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(right: 4),
                child: switch (type) {
                  'phone' => PhonePanel(controller: c, item: it),
                  'text' => TextPanel(key: ValueKey(it['id']), controller: c, item: it),
                  'circle' => ShapePanel(controller: c, item: it),
                  _ => SetPanel(controller: c),
                },
              ),
            ),
          ]),
        );
      },
    );
  }
}
