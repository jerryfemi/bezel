// The editing layer over a store set: screen numbers, cut lines, and the
// selected item's box and handles. Never exported. `geo` maps set units to
// host pixels: px = geo.left + x * geo.s, py = geo.top + y * geo.s.
import { aspectOf, PHONE_RATIO } from './model.js';

const ACCENT = '#8FB0FF';
const HANDLE = 8;
const KNOB_GAP = 26;

/** The selected item's outline: centre, size and clockwise angle, in host px. */
export function frameOf(item, geo, ratio, textBox) {
  const px = (x) => geo.left + x * geo.s;
  const py = (y) => geo.top + y * geo.s;
  if (item.type === 'phone') {
    const h = item.h * geo.s;
    return { cx: px(item.x), cy: py(item.y), w: h * (ratio ?? PHONE_RATIO), h, angle: item.roll ?? 0 };
  }
  if (item.type === 'circle') {
    const r = item.r * geo.s;
    return { cx: px(item.x), cy: py(item.y), w: r * 2, h: r * 2, angle: 0 };
  }
  const b = textBox ?? { x: item.x, y: item.y, w: item.w, h: item.size };
  return { cx: px(b.x + b.w / 2), cy: py(b.y + b.h / 2), w: b.w * geo.s, h: b.h * geo.s, angle: 0 };
}

/** Where the handles are for this kind of item. */
export function handlesOf(item, f) {
  const at = (dx, dy) => {
    const a = (f.angle * Math.PI) / 180;
    return { x: f.cx + dx * Math.cos(a) - dy * Math.sin(a), y: f.cy + dx * Math.sin(a) + dy * Math.cos(a) };
  };
  const w = f.w / 2;
  const h = f.h / 2;
  if (item.type === 'phone') {
    return [
      { kind: 'scale', ...at(-w, -h) }, { kind: 'scale', ...at(w, -h) },
      { kind: 'scale', ...at(-w, h) }, { kind: 'scale', ...at(w, h) },
      { kind: 'roll', ...at(0, -h - KNOB_GAP), stem: at(0, -h) },
    ];
  }
  if (item.type === 'circle') return [{ kind: 'radius', ...at(w, 0) }];
  return [{ kind: 'width', ...at(w, 0) }, { kind: 'size', ...at(w, h) }];
}

export function drawOverlay(g, set, geo, { selected, hovered, ratio, boxes, showCuts, editing }) {
  const { width, height } = g.canvas;
  const dpr = geo.dpr;
  g.setTransform(dpr, 0, 0, dpr, 0, 0);
  g.clearRect(0, 0, width / dpr, height / dpr);
  const a = aspectOf(set) * geo.s;

  g.font = "500 11px 'IBM Plex Mono', monospace";
  g.textAlign = 'center';
  g.textBaseline = 'bottom';
  for (let i = 0; i < set.count; i++) {
    const on = selected && touches(selected, i, set, boxes);
    g.fillStyle = on ? ACCENT : '#8E8E93';
    g.fillText(String(i + 1), geo.left + (i + 0.5) * a, geo.top - 8);
  }

  if (showCuts) {
    g.save();
    g.setLineDash([5, 5]);
    g.strokeStyle = 'rgba(255,255,255,0.55)';
    g.lineWidth = 1.5;
    for (let i = 1; i < set.count; i++) {
      const x = Math.round(geo.left + i * a) + 0.5;
      g.beginPath(); g.moveTo(x, geo.top); g.lineTo(x, geo.top + geo.s); g.stroke();
    }
    g.restore();
  }

  if (hovered && hovered !== selected) outline(g, frameOf(hovered, geo, ratio, boxes.get(hovered.id)), 'rgba(143,176,255,0.6)', 1);
  if (!selected || editing) return;
  const f = frameOf(selected, geo, ratio, boxes.get(selected.id));
  outline(g, f, ACCENT, 1.5);
  for (const h of handlesOf(selected, f)) {
    if (h.stem) {
      g.strokeStyle = ACCENT; g.lineWidth = 1.5;
      g.beginPath(); g.moveTo(h.stem.x, h.stem.y); g.lineTo(h.x, h.y); g.stroke();
      dot(g, h.x, h.y, 6);
    } else square(g, h.x, h.y);
  }
  if (selected.type === 'phone' && selected.roll) {
    label(g, `Roll ${selected.roll > 0 ? '' : '−'}${Math.abs(Math.round(selected.roll))}°`, f.cx, f.cy - f.h / 2 - KNOB_GAP - 22);
  }
}

/** Whether the item reaches into screen `i` (to light up its number). */
function touches(item, i, set, boxes) {
  const a = aspectOf(set);
  let lo;
  let hi;
  if (item.type === 'text') { const b = boxes.get(item.id) ?? item; lo = b.x; hi = b.x + b.w; }
  else if (item.type === 'circle') { lo = item.x - item.r; hi = item.x + item.r; }
  else { const half = (item.h * PHONE_RATIO) / 2; lo = item.x - half; hi = item.x + half; }
  return hi > i * a && lo < (i + 1) * a;
}

function outline(g, f, color, width) {
  g.save();
  g.translate(f.cx, f.cy);
  g.rotate((f.angle * Math.PI) / 180);
  g.strokeStyle = color;
  g.lineWidth = width;
  g.strokeRect(-f.w / 2, -f.h / 2, f.w, f.h);
  g.restore();
}

function square(g, x, y) {
  g.fillStyle = '#FFFFFF';
  g.strokeStyle = '#2F62E0';
  g.lineWidth = 1.5;
  g.fillRect(x - HANDLE / 2, y - HANDLE / 2, HANDLE, HANDLE);
  g.strokeRect(x - HANDLE / 2, y - HANDLE / 2, HANDLE, HANDLE);
}

function dot(g, x, y, r) {
  g.beginPath();
  g.arc(x, y, r, 0, Math.PI * 2);
  g.fillStyle = '#FFFFFF';
  g.fill();
  g.strokeStyle = '#2F62E0';
  g.lineWidth = 1.5;
  g.stroke();
}

function label(g, text, x, y) {
  g.font = "600 11px Inter, sans-serif";
  const w = g.measureText(text).width + 14;
  g.fillStyle = '#2F62E0';
  g.beginPath();
  g.roundRect(x - w / 2, y - 10, w, 20, 5);
  g.fill();
  g.fillStyle = '#FFFFFF';
  g.textAlign = 'center';
  g.textBaseline = 'middle';
  g.fillText(text, x, y);
}
