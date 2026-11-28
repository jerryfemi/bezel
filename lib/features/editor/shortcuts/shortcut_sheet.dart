import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_type.dart';
import 'shortcut_list.dart';

/// The ? sheet: every shortcut, grouped, in two columns.
Future<void> showShortcutSheet(BuildContext context) => showDialog(
      context: context,
      barrierColor: const Color(0x99000000),
      builder: (_) => const _ShortcutSheet(),
    );

class _ShortcutSheet extends StatelessWidget {
  const _ShortcutSheet();

  @override
  Widget build(BuildContext context) {
    final groups = shortcutGroups.entries.toList();
    final half = (groups.length / 2).ceil();
    Widget column(Iterable<MapEntry<String, List<ShortcutInfo>>> items) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final g in items) ...[
              Text(g.key, style: BezelType.section),
              const SizedBox(height: 8),
              for (final s in g.value) _Row(s),
              const SizedBox(height: 18),
            ],
          ]),
        );
    return Dialog(
      backgroundColor: BezelColors.surfaceRaised,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: BezelColors.stroke),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 24, 28, 10),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Keyboard shortcuts', style: BezelType.title.copyWith(fontSize: 17)),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              column(groups.take(half)),
              const SizedBox(width: 32),
              column(groups.skip(half)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.info);

  final ShortcutInfo info;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(children: [
        Expanded(child: Text(info.action, style: BezelType.body)),
        const SizedBox(width: 12),
        Wrap(spacing: 4, children: [
          for (final k in info.keys.split('  '))
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: BezelColors.hover,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: BezelColors.stroke),
              ),
              child: Text(k, style: BezelType.mono.copyWith(fontSize: 11)),
            ),
        ]),
      ]),
    );
  }
}
