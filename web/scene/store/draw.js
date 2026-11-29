// 2D drawing for a store set: the background and shapes (under the phones)
// and the text (over them). `s` is pixels per unit (the screen height in
// pixels); `ox` shifts left by that many pixels, so export can draw one
// screen of the set at a time.
import { layer, widthOf } from './model.js';

const FONTS = {
  bricolage: { family: "'Bricolage Grotesque', sans-serif", weight: 800, stretch: 'normal', tracking: -0.035, lineHeight: 1.0 },
  archivo: { family: "'Archivo', sans-serif", weight: 900, stretch: 'expanded', tracking: -0.03, lineHeight: 1.04 },
  inter: { family: "'Inter', sans-serif", weight: 700, stretch: 'normal', tracking: -0.025, lineHeight: 1.08 },
  instrumentSerif: { family: "'Instrument Serif', serif", weight: 400, stretch: 'normal', tracking: -0.01, lineHeight: 1.0 },
};

export function drawBackground(g, set, s, ox) {
  const W = widthOf(set) * s;
  const H = s;
  const { stops = ['#0A1033', '#16286E'], angle = 180 } = set.background ?? {};
  // CSS angles: 0° runs to the top, 90° to the right.
  const r = (angle * Math.PI) / 180;
  const dx = Math.sin(r);
  const dy = -Math.cos(r);
  const half = (Math.abs(W * dx) + Math.abs(H * dy)) / 2;
  const cx = W / 2 - ox;
  const cy = H / 2;
  const grad = g.createLinearGradient(cx - dx * half, cy - dy * half, cx + dx * half, cy + dy * half);
  stops.forEach((c, i) => grad.addColorStop(stops.length === 1 ? 0 : i / (stops.length - 1), c));
  g.fillStyle = grad;
  g.fillRect(0, 0, g.canvas.width, g.canvas.height);

  for (const c of layer(set, 'circle')) {
    g.save();
    g.globalAlpha = c.opacity ?? 1;
    g.beginPath();
    g.arc(c.x * s - ox, c.y * s, Math.max(0, c.r * s), 0, Math.PI * 2);
    if (c.ring) {
      g.strokeStyle = c.color;
      g.lineWidth = Math.max(1, 0.0046 * s);
      g.stroke();
    } else {
      g.fillStyle = c.color;
      g.fill();
    }
    g.restore();
  }
}

/** Draws every text item except `hiddenId` (being typed). Returns their boxes in units. */
export function drawTexts(g, set, s, ox, hiddenId = null) {
  const boxes = new Map();
  for (const t of layer(set, 'text')) {
    const layout = layoutText(g, t, s);
    boxes.set(t.id, { x: t.x, y: t.y, w: t.w, h: layout.height / s });
    if (t.id === hiddenId) continue;
    const font = FONTS[t.font] ?? FONTS.bricolage;
    use(g, font, t.size * s);
    g.textBaseline = 'top';
    g.textAlign = 'left';
    let y = t.y * s;
    for (const line of layout.lines) {
      const left = t.x * s - ox;
      const room = t.w * s - line.width;
      let x = t.align === 'center' ? left + room / 2 : t.align === 'right' ? left + room : left;
      for (const seg of line.segments) {
        g.fillStyle = seg.accent ? (t.accent ?? t.color) : t.color;
        g.fillText(seg.text, x, y);
        x += g.measureText(seg.text).width;
      }
      y += layout.lineHeight;
    }
  }
  return boxes;
}

/** CSS for typing a text item in place, at `s` pixels per unit. */
export function textCss(t, s) {
  const font = FONTS[t.font] ?? FONTS.bricolage;
  const size = t.size * s;
  return {
    font: `${font.weight} ${size}px ${font.family}`,
    fontStretch: font.stretch,
    letterSpacing: `${font.tracking * size}px`,
    lineHeight: `${font.lineHeight * size}px`,
  };
}

/**
 * Word-wraps the text to the item's width. Words between *stars* get the
 * accent colour. Returns lines of segments with their widths, in pixels.
 */
function layoutText(g, t, s) {
  const font = FONTS[t.font] ?? FONTS.bricolage;
  const size = t.size * s;
  use(g, font, size);
  const space = g.measureText(' ').width;
  const maxW = t.w * s;
  const lines = [];
  for (const para of String(t.text ?? '').split('\n')) {
    let accent = false;
    const words = [];
    for (const raw of para.split(/\s+/).filter(Boolean)) {
      let word = '';
      let wordAccent = accent;
      for (const ch of raw) {
        if (ch === '*') { accent = !accent; if (!word) wordAccent = accent; continue; }
        word += ch;
      }
      if (word) words.push({ text: word, accent: wordAccent, width: g.measureText(word).width });
    }
    let line = { segments: [], width: 0 };
    for (const w of words) {
      const extra = line.segments.length ? space + w.width : w.width;
      if (line.segments.length && line.width + extra > maxW) {
        lines.push(line);
        line = { segments: [], width: 0 };
      }
      if (line.segments.length) line.segments.push({ text: ' ', accent: w.accent, width: space });
      line.segments.push(w);
      line.width += line.segments.length > 1 ? space + w.width : w.width;
    }
    lines.push(line);
  }
  const lineHeight = font.lineHeight * size;
  return { lines, lineHeight, height: Math.max(1, lines.length) * lineHeight };
}

function use(g, font, size) {
  g.font = `${font.weight} ${font.stretch} ${size}px ${font.family}`;
  if ('fontStretch' in g) g.fontStretch = font.stretch;
  if ('letterSpacing' in g) g.letterSpacing = `${font.tracking * size}px`;
}
