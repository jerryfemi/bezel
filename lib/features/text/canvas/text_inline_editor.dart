import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../model/text_box.dart';
import '../state/text_actions.dart';
import '../state/text_selection.dart';
import 'runs_controller.dart';

/// Taps inside this group don't end typing (the canvas box and the right
/// panel, so a word can be highlighted and then restyled).
const textEditGroup = #bezelTextEdit;

/// A text field laid exactly over a box while it is typed in. The scene
/// hides its own copy meanwhile. Esc or a click elsewhere finishes.
class TextInlineEditor extends ConsumerStatefulWidget {
  const TextInlineEditor({super.key, required this.target, required this.box, required this.frame});

  final TextRef target;
  final TextBox box;
  final Size frame;

  @override
  ConsumerState<TextInlineEditor> createState() => _TextInlineEditorState();
}

class _TextInlineEditorState extends ConsumerState<TextInlineEditor> {
  late final RunsController _text = RunsController(
    widget.box.runs,
    unit: _unit,
    lineHeight: widget.box.lineHeight,
  );
  final _focus = FocusNode();

  double get _unit => widget.frame.shortestSide;

  @override
  void initState() {
    super.initState();
    _text.selection = TextSelection(baseOffset: 0, extentOffset: _text.text.length);
    _lastText = _text.text;
    _text.addListener(_onChange);
  }

  @override
  void didUpdateWidget(TextInlineEditor old) {
    super.didUpdateWidget(old);
    _text
      ..unit = _unit
      ..lineHeight = widget.box.lineHeight;
    _text.syncRuns(widget.box.runs);
  }

  String _lastText = '';
  TextSelection? _lastSelection;

  void _onChange() {
    if (_text.text != _lastText) {
      _lastText = _text.text;
      TextActions(ref).setRuns(widget.target, _text.runs);
    }
    if (_text.selection != _lastSelection) {
      _lastSelection = _text.selection;
      ref.read(textRangeProvider.notifier).state = _text.selection.isValid ? _text.selection : null;
    }
  }

  void _finish() => TextActions(ref).stopEditing();

  @override
  void dispose() {
    _text.removeListener(_onChange);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final width = widget.box.width;
    // A box without a width grows with its text.
    final shown = width != null
        ? width * widget.frame.width
        : (TextPainter(text: _text.span, textDirection: TextDirection.ltr)..layout()).width + 6;

    return TapRegion(
      groupId: textEditGroup,
      onTapOutside: (_) => _finish(),
      child: CallbackShortcuts(
        bindings: {const SingleActivator(LogicalKeyboardKey.escape): _finish},
        child: OverflowBox(
          alignment: Alignment.topLeft,
          maxWidth: double.infinity,
          maxHeight: double.infinity,
          child: SizedBox(
            width: shown,
            child: TextField(
              controller: _text,
              focusNode: _focus,
              autofocus: true,
              maxLines: null,
              textAlign: TextAlign.values.byName(widget.box.align.name),
              style: _text.styleOf(widget.box.runs.first),
              cursorColor: BezelColors.accentLine,
              decoration: const InputDecoration.collapsed(hintText: null),
            ),
          ),
        ),
      ),
    );
  }
}
