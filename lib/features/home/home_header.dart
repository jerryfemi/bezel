import 'package:flutter/material.dart';

import '../../app/theme/bezel_type.dart';
import '../../core/widgets/pressable.dart';
import '../projects/widgets/bezel_mark.dart';

/// The top of Home: the cobalt artwork, the wordmark, the big question, the
/// lime New project button, and two phones rendered by Bezel itself.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.onNewProject});

  final VoidCallback onNewProject;

  static const height = 400.0;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, box) {
      final roomy = box.maxWidth >= 980; // the phones need room beside the text
      return SizedBox(
        height: height,
        child: ClipRect(
          child: Stack(children: [
            Positioned.fill(
              child: Image.asset('assets/home/header-bg.webp', fit: BoxFit.cover),
            ),
            if (roomy) ...[
              const _Phone('assets/home/hero-left.webp', right: 300, top: 36),
              const _Phone('assets/home/hero-right.webp', right: 70, top: 86),
            ],
            Padding(
              padding: const EdgeInsets.fromLTRB(40, 22, 40, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const BezelWordmark(size: 32, glass: true),
                const SizedBox(height: 52),
                Text('What are we\nmaking today?',
                    style: BezelType.display.copyWith(fontSize: roomy ? 76 : 56)),
                const SizedBox(height: 30),
                _NewProjectButton(onTap: onNewProject),
              ]),
            ),
          ]),
        ),
      );
    });
  }
}

class _Phone extends StatelessWidget {
  const _Phone(this.asset, {required this.right, required this.top});

  final String asset;
  final double right;
  final double top;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: right,
      top: top,
      height: 420,
      child: IgnorePointer(child: Image.asset(asset, fit: BoxFit.contain)),
    );
  }
}

class _NewProjectButton extends StatefulWidget {
  const _NewProjectButton({required this.onTap});

  final VoidCallback onTap;

  @override
  State<_NewProjectButton> createState() => _NewProjectButtonState();
}

class _NewProjectButtonState extends State<_NewProjectButton> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: Pressable(
        onTap: widget.onTap,
        label: 'New project',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          height: 50,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: _hover ? const Color(0xFFD6FF6B) : const Color(0xFFC8FF3D),
            borderRadius: BorderRadius.circular(999),
            boxShadow: const [
              BoxShadow(color: Color(0x40000000), blurRadius: 30, offset: Offset(0, 10)),
            ],
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.add, size: 20, color: Color(0xFF0A1033)),
            const SizedBox(width: 6),
            Text('New project',
                style: BezelType.body.copyWith(
                    fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF0A1033))),
          ]),
        ),
      ),
    );
  }
}
