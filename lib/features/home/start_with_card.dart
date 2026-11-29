import 'package:flutter/material.dart';

import '../../app/theme/bezel_colors.dart';
import '../../app/theme/bezel_type.dart';
import '../../core/widgets/pressable.dart';
import '../store/widgets/new_set_dialog.dart';

/// Home's "Start with" card: a store screenshot set, shown as one.
class StartWithCard extends StatelessWidget {
  const StartWithCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF15171D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BezelColors.stroke),
      ),
      child: Row(children: [
        SizedBox(
          width: 420,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 22,
                  padding: const EdgeInsets.symmetric(horizontal: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0x24C8FF3D),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text('App Store · Google Play',
                      style: BezelType.caption.copyWith(color: const Color(0xFFC8FF3D), fontWeight: FontWeight.w600)),
                ),
                const SizedBox(height: 14),
                Text('Store screenshots', style: BezelType.display.copyWith(fontSize: 34, letterSpacing: -1.2, height: 1)),
                const SizedBox(height: 10),
                Text('Panorama, classic or big-phone layouts. Exported at the exact sizes the stores ask for.',
                    style: BezelType.body.copyWith(color: BezelColors.textSecondary, fontSize: 14, height: 1.5)),
                const SizedBox(height: 20),
                Pressable(
                  onTap: () => showNewSetDialog(context),
                  label: 'Make a set',
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    decoration: BoxDecoration(color: BezelColors.textPrimary, borderRadius: BorderRadius.circular(999)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Text('Make a set',
                          style: BezelType.body.copyWith(color: const Color(0xFF0A1033), fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 16, color: Color(0xFF0A1033)),
                    ]),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 22, 0, 22),
            child: Align(
              alignment: Alignment.centerLeft,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset('assets/home/store-card.webp', fit: BoxFit.contain, filterQuality: FilterQuality.medium),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
