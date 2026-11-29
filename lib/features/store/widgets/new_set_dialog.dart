import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/chip_button.dart';
import '../../../core/widgets/icon_tool_button.dart';
import '../../../core/widgets/pressable.dart';
import '../../../core/widgets/segmented_control.dart';
import '../store_files.dart';
import '../store_options.dart';

/// Opens the New store set dialog (from Home's Start with card).
Future<void> showNewSetDialog(BuildContext context) => showDialog<void>(
      context: context,
      barrierColor: const Color(0xD906070A),
      builder: (_) => const NewSetDialog(),
    );

/// Pick a layout, a store size and the screenshots, then the set opens.
class NewSetDialog extends StatefulWidget {
  const NewSetDialog({super.key});

  @override
  State<NewSetDialog> createState() => _NewSetDialogState();
}

class _NewSetDialogState extends State<NewSetDialog> {
  var _layout = StoreLayout.panorama;
  var _size = StoreSize.iphone69;
  final _shots = <PickedShot>[];
  bool _busy = false;

  Future<void> _pick() async {
    final picked = await pickScreenshots();
    if (!mounted || picked.isEmpty) return;
    setState(() {
      _shots.addAll(picked);
      if (_shots.length > maxStoreScreens) _shots.removeRange(maxStoreScreens, _shots.length);
    });
  }

  Future<void> _create() async {
    if (_busy) return;
    setState(() => _busy = true);
    final router = GoRouter.of(context);
    final navigator = Navigator.of(context);
    final id = await createStoreProject(layout: _layout, size: _size, shots: _shots);
    navigator.pop();
    router.go('/store/$id');
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1A1A1E),
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: BezelColors.strokeStrong),
      ),
      child: SizedBox(
        width: 880,
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Text('New store set', style: BezelType.display.copyWith(fontSize: 26, letterSpacing: -0.8, height: 1)),
              const Spacer(),
              IconToolButton(icon: BezelIcons.close, tooltip: 'Close', size: 32, onTap: () => Navigator.of(context).pop()),
            ]),
            const SizedBox(height: 20),
            Text('Layout · you can move everything afterwards', style: BezelType.section),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final l in StoreLayout.values) ...[
                if (l != StoreLayout.values.first) const SizedBox(width: 12),
                Expanded(child: _LayoutCard(layout: l, selected: l == _layout, onTap: () => setState(() => _layout = l))),
              ],
            ]),
            const SizedBox(height: 20),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text('Size', style: BezelType.section),
                  const SizedBox(height: 8),
                  SegmentedControl<StoreSize>(
                    options: StoreSize.values,
                    selected: _size,
                    labelOf: (s) => switch (s) {
                      StoreSize.iphone69 => 'iPhone 6.9″',
                      StoreSize.ipad13 => 'iPad 13″',
                      StoreSize.play => 'Google Play',
                    },
                    onChanged: (s) => setState(() => _size = s),
                  ),
                  const SizedBox(height: 6),
                  Text('${_size.pixels} · ${_size.note}', style: BezelType.caption),
                ]),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Screenshots', style: BezelType.section),
                  const SizedBox(height: 8),
                  Row(children: [
                    ChipButton(icon: BezelIcons.addFile, label: 'Add screenshots', onTap: _pick),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _shots.isEmpty
                            ? 'Up to $maxStoreScreens, in the order you want them. You can add them later too.'
                            : '${_shots.length} screenshot${_shots.length == 1 ? '' : 's'} · ${_shots.map((s) => s.name).join(', ')}',
                        style: BezelType.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ]),
                ]),
              ),
            ]),
            const SizedBox(height: 22),
            Row(mainAxisAlignment: MainAxisAlignment.end, children: [
              ChipButton(icon: BezelIcons.close, label: 'Cancel', onTap: () => Navigator.of(context).pop()),
              const SizedBox(width: 8),
              Pressable(
                onTap: _busy ? null : _create,
                label: 'Create set',
                child: Container(
                  height: 34,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: BezelColors.accent, borderRadius: BorderRadius.circular(9)),
                  child: Text(_busy ? 'Creating…' : 'Create set',
                      style: BezelType.body.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _LayoutCard extends StatelessWidget {
  const _LayoutCard({required this.layout, required this.selected, required this.onTap});

  final StoreLayout layout;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: onTap,
      label: layout.label,
      selected: selected,
      pressedScale: 0.98,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? const Color(0x242F62E0) : const Color(0x08FFFFFF),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? BezelColors.accentLine : Colors.transparent, width: 1.5),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: AspectRatio(
              aspectRatio: 566 / 240,
              child: Image.asset(layout.preview, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
            ),
          ),
          const SizedBox(height: 10),
          Text(layout.label, style: BezelType.title.copyWith(fontSize: 13)),
          const SizedBox(height: 4),
          Text(layout.description, style: BezelType.caption.copyWith(height: 1.45)),
        ]),
      ),
    );
  }
}
