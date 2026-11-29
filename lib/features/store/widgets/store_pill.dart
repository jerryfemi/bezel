import 'package:flutter/material.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../app/theme/bezel_icons.dart';
import '../../../app/theme/bezel_type.dart';
import '../../../core/widgets/floating_surface.dart';
import '../../../core/widgets/icon_tool_button.dart';
import '../../home/navigate.dart';
import '../../projects/widgets/bezel_mark.dart';
import '../state/store_controller.dart';

/// Top-left: the logo, the set's name (click to rename), a "Store set" tag
/// and the way back to Home.
class StorePill extends StatefulWidget {
  const StorePill({super.key, required this.controller});

  final StoreController controller;

  @override
  State<StorePill> createState() => _StorePillState();
}

class _StorePillState extends State<StorePill> {
  late final _name = TextEditingController(text: widget.controller.title);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) widget.controller.rename(_name.text);
    });
    widget.controller.addListener(_sync);
  }

  void _sync() {
    if (!_focus.hasFocus && _name.text != widget.controller.title) _name.text = widget.controller.title;
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sync);
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FloatingSurface(
      radius: 14,
      padding: const EdgeInsets.fromLTRB(8, 5, 5, 5),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        const BezelMark(),
        const SizedBox(width: 8),
        SizedBox(
          width: 190,
          child: TextField(
            controller: _name,
            focusNode: _focus,
            style: BezelType.title,
            cursorColor: BezelColors.accentLine,
            decoration: const InputDecoration.collapsed(hintText: 'Name this set'),
            onSubmitted: widget.controller.rename,
          ),
        ),
        Container(
          height: 22,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0x24C8FF3D),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text('Store set',
              style: BezelType.caption.copyWith(color: const Color(0xFFC8FF3D), fontWeight: FontWeight.w600)),
        ),
        const SizedBox(width: 4),
        IconToolButton(icon: BezelIcons.home, tooltip: 'All projects', size: 34, onTap: context.goHome),
      ]),
    );
  }
}
