import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/floating_surface.dart';
import '../../../core/widgets/icon_tool_button.dart';
import '../../../core/widgets/pressable.dart';
import '../state/store_controller.dart';
import '../store_options.dart';

/// Top-right: undo and redo, the export size, Copy and Export.
class StoreTopBar extends StatefulWidget {
  const StoreTopBar({super.key, required this.controller});

  final StoreController controller;

  @override
  State<StoreTopBar> createState() => _StoreTopBarState();
}

class _StoreTopBarState extends State<StoreTopBar> {
  String? _note;
  bool _busy = false;

  Future<void> _export() async {
    if (_busy) return;
    setState(() { _busy = true; _note = 'Exporting…'; });
    try {
      await widget.controller.exportSet();
      _show('Downloaded');
    } catch (_) {
      _show('Export failed');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy() async {
    final ok = await widget.controller.copyScreen().catchError((_) => false);
    _show(ok ? 'Copied screen' : 'Copy isn\'t supported here');
  }

  void _show(String note) {
    if (!mounted) return;
    setState(() => _note = note);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _note == note) setState(() => _note = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        final size = StoreSize.byId(c.storeSet['size']);
        return FloatingSurface(
          radius: 14,
          padding: const EdgeInsets.all(5),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (_note != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(_note!, style: BezelType.caption.copyWith(color: BezelColors.accentLine)),
              ),
            IconToolButton(icon: BezelIcons.undo, tooltip: 'Undo', shortcut: 'Ctrl Z', size: 32,
                onTap: c.canUndo ? () => c.command('undo') : null),
            IconToolButton(icon: BezelIcons.redo, tooltip: 'Redo', shortcut: 'Ctrl Y', size: 32,
                onTap: c.canRedo ? () => c.command('redo') : null),
            const SizedBox(width: 6),
            Text('${c.count} × ', style: BezelType.label),
            Text(size.pixels, style: BezelType.mono.copyWith(color: BezelColors.textSecondary)),
            const SizedBox(width: 10),
            IconToolButton(icon: BezelIcons.copy, tooltip: 'Copy this screen as a picture', size: 32, onTap: _copy),
            const SizedBox(width: 4),
            Pressable(
              onTap: _export,
              label: 'Export',
              child: Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: BezelColors.accent, borderRadius: BorderRadius.circular(9)),
                child: Row(children: [
                  const Icon(BezelIcons.export, size: 15, color: Colors.white),
                  const SizedBox(width: 7),
                  Text('Export ${c.count} PNGs',
                      style: BezelType.body.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                ]),
              ),
            ),
          ]),
        );
      },
    );
  }
}
