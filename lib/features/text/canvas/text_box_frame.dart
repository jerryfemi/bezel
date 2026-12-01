import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/bezel_colors.dart';
import '../../../core/widgets/pointer_shield.dart';
import '../../scene3d/scene_controller.dart';
import '../model/text_box.dart';
import '../state/text_actions.dart';
import '../state/text_selection.dart';
import 'snap.dart';
import 'text_inline_editor.dart';

/// One text box on the canvas. Click selects it, drag moves it (snapping to
/// the frame and other boxes), double-click types in it. When selected, the
/// side handles set its width (lines wrap) and the corners scale the text.
class TextBoxFrame extends ConsumerStatefulWidget {
  const TextBoxFrame({
    super.key,
    required this.bounds,
    required this.box,
    required this.others,
    required this.frame,
  });

  final TextBounds bounds;
  final TextBox box;

  /// Every other box on screen, to snap to (fractions of the frame).
  final List<Rect> others;
  final Size frame;

  /// Room around the text for the outline and handles, which must stay
  /// inside this widget so the 3D view doesn't take their clicks.
  static const margin = 12.0;
  static const _gap = 5.0; // outline distance from the text

  @override
  ConsumerState<TextBoxFrame> createState() => _TextBoxFrameState();
}

class _TextBoxFrameState extends ConsumerState<TextBoxFrame> {
  bool _hover = false;

  // State when a drag began, so moves are measured from there (no drift).
  TextBox? _startBox;
  Rect? _startRect;
  Offset _dragged = Offset.zero;

  TextRef get _ref => TextRef(widget.bounds.clipId, widget.bounds.boxId);
  TextActions get _actions => TextActions(ref);

  void _begin() {
    _actions.select(_ref);
    _startBox = widget.box;
    _startRect = widget.bounds.rect;
    _dragged = Offset.zero;
  }

  void _end() {
    _startBox = null;
    ref.read(textGuidesProvider.notifier).state = (xs: const [], ys: const []);
  }

  void _move(DragUpdateDetails d) {
    final start = _startRect;
    if (start == null) return;
    _dragged += d.delta;
    final f = widget.frame;
    final moved = start.shift(Offset(_dragged.dx / f.width, _dragged.dy / f.height));
    final s = snapBox(moved, widget.others, f);
    ref.read(textGuidesProvider.notifier).state = (xs: s.xs, ys: s.ys);
    _actions.moveTo(_ref, s.x, s.y);
  }

  /// Side handle: [side] -1 left, 1 right. Changes the width; lines wrap.
  void _width(DragUpdateDetails d, int side) {
    final box = _startBox, rect = _startRect;
    if (box == null || rect == null) return;
    _dragged += d.delta;
    final dx = _dragged.dx / widget.frame.width;
    final width = (rect.width + side * dx).clamp(0.04, 2.0);
    _actions.update(_ref, (b) => b.copyWith(
          x: side < 0 ? rect.right - width : rect.left,
          width: () => width,
        ));
  }

  /// Corner handle ([sx], [sy] = which corner): scales the text, keeping
  /// the opposite corner still.
  void _scale(DragUpdateDetails d, int sx, int sy) {
    final box = _startBox, rect = _startRect;
    if (box == null || rect == null || rect.width <= 0) return;
    _dragged += d.delta;
    final grow = (_dragged.dx * sx + _dragged.dy * sy) / (widget.frame.width * rect.width + widget.frame.height * rect.height);
    final k = (1 + grow * 2).clamp(0.15, 8.0);
    final w = rect.width * k, h = rect.height * k;
    _actions.update(_ref, (b) => b.copyWith(
          x: sx > 0 ? rect.left : rect.right - w,
          y: sy > 0 ? rect.top : rect.bottom - h,
          width: () => box.width == null ? null : box.width! * k,
          runs: [for (final r in box.runs) r.copyWith(size: (r.size * k).clamp(0.005, 0.8))],
        ));
  }

  @override
  Widget build(BuildContext context) {
    final f = widget.frame;
    final r = widget.bounds.rect;
    final text = Rect.fromLTWH(r.left * f.width, r.top * f.height, r.width * f.width, r.height * f.height);
    final selected = ref.watch(selectedTextProvider) == _ref;
    final editing = ref.watch(editingTextProvider) == _ref;
    const m = TextBoxFrame.margin, g = TextBoxFrame._gap;

    final line = editing || selected
        ? BezelColors.accentLine
        : _hover
            ? const Color(0x99FFFFFF)
            : Colors.transparent;
    final outline = Positioned(
      left: m - g, top: m - g, right: m - g, bottom: m - g,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: line, width: selected || editing ? 1.5 : 1)),
        ),
      ),
    );

    return Positioned.fromRect(
      rect: text.inflate(m),
      child: PointerShield(
        child: MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: Stack(clipBehavior: Clip.none, children: [
            if (editing)
              Positioned(
                left: m, top: m, right: m, bottom: m,
                child: TextInlineEditor(target: _ref, box: widget.box, frame: f),
              )
            else
              Positioned.fill(
                child: MouseRegion(
                  cursor: SystemMouseCursors.move,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _actions.select(_ref),
                    onDoubleTap: () => _actions.startEditing(_ref),
                    onPanStart: (_) => _begin(),
                    onPanUpdate: _move,
                    onPanEnd: (_) => _end(),
                    onPanCancel: _end,
                  ),
                ),
              ),
            outline,
            if (selected && !editing) ...[
              for (final (sx, sy) in const [(-1, -1), (1, -1), (-1, 1), (1, 1)])
                _handle(
                  left: sx < 0 ? m - g : null, right: sx > 0 ? m - g : null,
                  top: sy < 0 ? m - g : null, bottom: sy > 0 ? m - g : null,
                  cursor: sx == sy ? SystemMouseCursors.resizeUpLeftDownRight : SystemMouseCursors.resizeUpRightDownLeft,
                  onDrag: (d) => _scale(d, sx, sy),
                ),
              for (final side in const [-1, 1])
                _handle(
                  left: side < 0 ? m - g : null, right: side > 0 ? m - g : null,
                  top: 0, bottom: 0,
                  cursor: SystemMouseCursors.resizeLeftRight,
                  onDrag: (d) => _width(d, side),
                ),
            ],
          ]),
        ),
      ),
    );
  }

  /// A small square centred on the outline at the given edges.
  Widget _handle({
    double? left,
    double? right,
    double? top,
    double? bottom,
    required MouseCursor cursor,
    required GestureDragUpdateCallback onDrag,
  }) {
    const size = 9.0;
    final dot = MouseRegion(
      cursor: cursor,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanStart: (_) => _begin(),
        onPanUpdate: onDrag,
        onPanEnd: (_) => _end(),
        onPanCancel: _end,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: BezelColors.accent, width: 1.5),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ),
    );
    // Side handles sit at mid-height; corners on their corner.
    if (top == 0 && bottom == 0) {
      return Positioned(
        left: left == null ? null : left - size / 2,
        right: right == null ? null : right - size / 2,
        width: size,
        top: 0,
        bottom: 0,
        child: Center(child: dot),
      );
    }
    return Positioned(
      left: left == null ? null : left - size / 2,
      right: right == null ? null : right - size / 2,
      top: top == null ? null : top - size / 2,
      bottom: bottom == null ? null : bottom - size / 2,
      child: dot,
    );
  }
}

