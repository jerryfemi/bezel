import 'package:flutter/material.dart';

import '../../app/theme/bezel_colors.dart';
import '../../app/theme/bezel_type.dart';
import '../color/color_code.dart';

/// A field for typing any colour: hex (#1C4FD8, #AARRGGBB) or rgb values.
/// Reports each valid colour as it's typed, so the scene updates live.
/// When it loses focus it tidies itself back to the hex of [value].
class ColorCodeField extends StatefulWidget {
  const ColorCodeField({super.key, required this.value, required this.onChanged});

  final Color value;
  final ValueChanged<Color> onChanged;

  @override
  State<ColorCodeField> createState() => _ColorCodeFieldState();
}

class _ColorCodeFieldState extends State<ColorCodeField> {
  late final _controller = TextEditingController(text: hexCode(widget.value));
  final _focus = FocusNode();
  bool _invalid = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (_focus.hasFocus) {
        _controller.selection = TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
      } else {
        setState(() {
          _invalid = false;
          _controller.text = hexCode(widget.value);
        });
      }
    });
  }

  @override
  void didUpdateWidget(ColorCodeField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) _controller.text = hexCode(widget.value);
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String text) {
    final color = parseColorCode(text);
    setState(() => _invalid = color == null && text.trim().isNotEmpty);
    if (color != null) widget.onChanged(color.withAlpha(255));
  }

  @override
  Widget build(BuildContext context) {
    final line = _invalid ? BezelColors.danger : BezelColors.strokeStrong;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: widget.value,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: BezelColors.strokeStrong),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            onChanged: _onChanged,
            onSubmitted: (_) => _focus.unfocus(),
            style: BezelType.mono,
            cursorColor: BezelColors.accentLine,
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              hintText: '#1C4FD8 or 28, 79, 216',
              hintStyle: BezelType.mono.copyWith(color: BezelColors.textTertiary),
              fillColor: const Color(0xFF18181C),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              border: _border(line),
              enabledBorder: _border(line),
              focusedBorder: _border(_invalid ? BezelColors.danger : BezelColors.accentLine),
            ),
          ),
        ),
      ]),
      if (_invalid) ...[
        const SizedBox(height: 6),
        Text('Try #1C4FD8, #FF1C4FD8 or rgb(28, 79, 216)',
            style: BezelType.caption.copyWith(color: BezelColors.danger)),
      ],
    ]);
  }

  static OutlineInputBorder _border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(9), borderSide: BorderSide(color: c));
}
