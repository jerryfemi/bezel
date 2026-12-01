// Draws text boxes onto the backdrop canvas. A box is styled runs of text
// placed freely in the frame; sizes are fractions of the frame's shorter
// side, so the layout holds at any export size. Mirrors TextStyles in
// lib/features/text/model/text_styles.dart.

/** Typefaces by name (TextFont in lib/features/text/model/text_font.dart). */
const FONTS = {
  bricolage: { family: "'Bricolage Grotesque', sans-serif", weight: 800, stretch: 'normal', tracking: -0.035 },
  archivo: { family: "'Archivo', sans-serif", weight: 900, stretch: 'expanded', tracking: -0.03 },
  interBold: { family: "'Inter', sans-serif", weight: 700, stretch: 'normal', tracking: -0.025 },
  inter: { family: "'Inter', sans-serif", weight: 400, stretch: 'normal', tracking: -0.01 },
  instrumentSerif: { family: "'Instrument Serif', serif", weight: 400, stretch: 'normal', tracking: -0.01 },
  instrumentSans: { family: "'Instrument Sans', sans-serif", weight: 400, stretch: 'normal', tracking: 0 },
};

/** Canvas text does not trigger web-font loading, so load every typeface. */
export function loadCaptionFont() {
  if (!document.fonts?.load) return Promise.resolve();
  return Promise.all([
    "800 48px 'Bricolage Grotesque'", "900 expanded 48px 'Archivo'", "700 48px 'Inter'",
    "400 48px 'Inter'", "400 48px 'Instrument Serif'", "400 48px 'Instrument Sans'",
  ].map((f) => document.fonts.load(f))).catch(() => {});
}

/**
 * Draws `box` = {x, y, width?, align, lineHeight, runs: [{text, font, size, color}]}
 * on `g`. With `hidden` it is measured but not drawn (it is being typed in place).
 * Returns its bounds as fractions of the frame: {x, y, w, h}.
 */
export function drawTextBox(g, box, hidden) {
  const { width: W, height: H } = g.canvas;
  const unit = Math.min(W, H);
  const lineHeight = box.lineHeight ?? 1.05;
  const maxW = box.width ? box.width * W : Infinity;
  const lines = layout(g, box.runs ?? [], unit, maxW);

  let textW = 0;
  for (const line of lines) textW = Math.max(textW, line.width);
  const boxW = box.width ? box.width * W : textW;
  const left = box.x * W;
  let y = box.y * H;
  const top = y;

  for (const line of lines) {
    const lh = line.size * unit * lineHeight;
    // Centre the type in its line, the way Flutter spreads line spacing evenly.
    const baseline = y + (lh - (line.ascent + line.descent)) / 2 + line.ascent;
    let x = box.align === 'center' ? left + (boxW - line.width) / 2
      : box.align === 'right' ? left + boxW - line.width : left;
    if (!hidden) {
      g.textBaseline = 'alphabetic';
      g.textAlign = 'left';
      for (const item of line.items) {
        use(g, item.run, unit);
        g.fillStyle = item.run.color ?? '#F5F5F7';
        g.fillText(item.text, x, baseline);
        x += item.width;
      }
    }
    y += lh;
  }
  return { x: box.x, y: box.y, w: boxW / W, h: (y - top) / H };
}

/** Sets the canvas font for `run` at frame `unit`. */
function use(g, run, unit) {
  const f = FONTS[run.font] ?? FONTS.bricolage;
  const size = run.size * unit;
  g.font = `${f.weight} ${f.stretch} ${size}px ${f.family}`;
  if ('fontStretch' in g) g.fontStretch = f.stretch;
  if ('letterSpacing' in g) g.letterSpacing = `${f.tracking * size}px`;
}

/**
 * Breaks the runs into lines no wider than `maxW` (only at Enter when it is
 * Infinity). Each line: {items: [{run, text, width}], width, size, ascent, descent}.
 */
function layout(g, runs, unit, maxW) {
  const lines = [];
  let line = null;
  const measure = (run, text) => {
    use(g, run, unit);
    const m = g.measureText(text);
    const size = run.size * unit;
    return {
      width: m.width,
      ascent: m.fontBoundingBoxAscent ?? size * 0.8,
      descent: m.fontBoundingBoxDescent ?? size * 0.2,
    };
  };
  // A line is at least as tall as the run that starts it, even when empty.
  const start = (run) => {
    const m = measure(run, 'M');
    line = { items: [], width: 0, size: run.size, ascent: m.ascent, descent: m.descent };
    lines.push(line);
  };

  start(runs[0] ?? { text: '', size: 0.08, font: 'bricolage' });
  for (const run of runs) {
    for (const piece of (run.text ?? '').split(/(\n| +)/)) {
      if (!piece) continue;
      if (piece === '\n') { start(run); continue; }
      const m = measure(run, piece);
      const isSpace = piece.trim() === '';
      if (!isSpace && line.items.length && line.width + m.width > maxW) {
        // Wrap, dropping the spaces the line ended with.
        while (line.items.length && line.items[line.items.length - 1].text.trim() === '') {
          line.width -= line.items.pop().width;
        }
        start(run);
        line.wrapped = true;
      }
      // Spaces don't start a wrapped line.
      if (isSpace && line.items.length === 0 && line.wrapped) continue;
      line.items.push({ run, text: piece, width: m.width });
      line.width += m.width;
      line.size = Math.max(line.size, run.size);
      line.ascent = Math.max(line.ascent, m.ascent);
      line.descent = Math.max(line.descent, m.descent);
    }
  }
  return lines;
}
