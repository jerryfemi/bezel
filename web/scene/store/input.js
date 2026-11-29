// Mouse and touch on a store set: click to select, drag to move, the handles
// to resize, turn (roll) or widen, double-click text to type. `ctx` is the
// scene's editing interface (see store_scene.js).
import { aspectOf, layer } from './model.js';
import { frameOf, handlesOf } from './overlay.js';

const GRAB = 10; // px around a handle that still grabs it
const SNAP = 6; // px: phones snap to screen centres and cut lines

export function attachInput(el, ctx) {
  let drag = null;

  const point = (e) => {
    const r = el.getBoundingClientRect();
    const geo = ctx.geo();
    const px = e.clientX - r.left;
    const py = e.clientY - r.top;
    return { px, py, x: (px - geo.left) / geo.s, y: (py - geo.top) / geo.s };
  };

  const frame = (item) => frameOf(item, ctx.geo(), ctx.ratio(), ctx.boxes().get(item.id));

  const handleAt = (p) => {
    const item = ctx.selected();
    if (!item) return null;
    for (const h of handlesOf(item, frame(item))) {
      if (Math.hypot(h.x - p.px, h.y - p.py) <= GRAB) return h.kind;
    }
    return null;
  };

  /** The item under a point: text on top, then phones, then shapes. */
  const itemAt = (p) => {
    const set = ctx.set();
    const boxes = ctx.boxes();
    const texts = layer(set, 'text');
    for (let i = texts.length - 1; i >= 0; i--) {
      const b = boxes.get(texts[i].id);
      if (b && p.x >= b.x && p.x <= b.x + b.w && p.y >= b.y && p.y <= b.y + b.h) return texts[i].id;
    }
    const phone = ctx.hitPhone(p.x, p.y) ?? phoneBoxAt(p);
    if (phone) return phone;
    const circles = layer(set, 'circle');
    const edge = GRAB / ctx.geo().s;
    for (let i = circles.length - 1; i >= 0; i--) {
      const c = circles[i];
      const d = Math.hypot(p.x - c.x, p.y - c.y);
      if (c.ring ? Math.abs(d - c.r) <= edge : d <= c.r) return c.id;
    }
    return null;
  };

  /** Backup for the 3D hit test: inside a phone's (rolled) outline. */
  const phoneBoxAt = (p) => {
    const phones = layer(ctx.set(), 'phone');
    for (let i = phones.length - 1; i >= 0; i--) {
      const f = frame(phones[i]);
      const a = (-f.angle * Math.PI) / 180;
      const dx = p.px - f.cx;
      const dy = p.py - f.cy;
      const lx = dx * Math.cos(a) - dy * Math.sin(a);
      const ly = dx * Math.sin(a) + dy * Math.cos(a);
      if (Math.abs(lx) <= f.w / 2 && Math.abs(ly) <= f.h / 2) return phones[i].id;
    }
    return null;
  };

  const snapX = (x) => {
    const set = ctx.set();
    const half = aspectOf(set) / 2;
    const n = Math.round(x / half);
    return Math.abs(n * half - x) * ctx.geo().s <= SNAP ? n * half : x;
  };

  const onDown = (e) => {
    if (e.button !== 0 || ctx.editing()) return;
    e.preventDefault(); // no text selection on double-click
    el.focus({ preventScroll: true });
    const p = point(e);
    const kind = handleAt(p);
    let item = ctx.selected();
    if (!kind) {
      const id = itemAt(p);
      ctx.select(id);
      item = id ? ctx.selected() : null;
      if (!item) return;
    }
    el.setPointerCapture(e.pointerId);
    ctx.begin();
    drag = { kind: kind ?? 'move', id: item.id, start: p, item: { ...item }, f: frame(item) };
  };

  const onMove = (e) => {
    const p = point(e);
    if (!drag) {
      const over = handleAt(p) ?? null;
      el.style.cursor = over === 'roll' ? 'grab' : over ? 'nwse-resize' : itemAt(p) ? 'move' : 'default';
      ctx.hover(over ? null : itemAt(p));
      return;
    }
    const { item: from, start, f } = drag;
    const s = ctx.geo().s;
    ctx.live(drag.id, (it) => {
      switch (drag.kind) {
        case 'move':
          it.x = from.x + (p.x - start.x);
          it.y = from.y + (p.y - start.y);
          if (it.type === 'phone' && !e.altKey) it.x = snapX(it.x);
          break;
        case 'scale': {
          const k = Math.hypot(p.px - f.cx, p.py - f.cy) / Math.max(1, Math.hypot(start.px - f.cx, start.py - f.cy));
          it.h = Math.min(3, Math.max(0.1, from.h * k));
          break;
        }
        case 'roll': {
          let deg = (Math.atan2(p.py - f.cy, p.px - f.cx) * 180) / Math.PI + 90;
          if (deg > 180) deg -= 360;
          if (e.shiftKey) deg = Math.round(deg / 15) * 15;
          else if (Math.abs(deg) < 3) deg = 0;
          it.roll = Math.round(deg * 10) / 10;
          break;
        }
        case 'width':
          it.w = Math.max(0.05, from.w + (p.x - start.x));
          break;
        case 'size': {
          const left = f.cx - f.w / 2;
          const top = f.cy - f.h / 2;
          const k = Math.hypot(p.px - left, p.py - top) / Math.max(1, Math.hypot(start.px - left, start.py - top));
          it.size = Math.min(0.3, Math.max(0.01, from.size * k));
          it.w = Math.max(0.05, from.w * k);
          break;
        }
        case 'radius':
          it.r = Math.max(0.01, Math.hypot(p.px - f.cx, p.py - f.cy) / s);
          break;
        default:
      }
    });
  };

  const onUp = (e) => {
    if (!drag) return;
    const { kind, id, start } = drag;
    drag = null;
    ctx.end();
    // A tap (not a drag) on a phone with no screenshot asks for one.
    const p = point(e);
    const item = ctx.set().items.find((i) => i.id === id);
    if (kind === 'move' && item?.type === 'phone' && !item.asset && Math.hypot(p.px - start.px, p.py - start.py) < 4) {
      ctx.request('replace', id);
    }
  };

  const onDouble = (e) => {
    const id = itemAt(point(e));
    const item = id && ctx.set().items.find((i) => i.id === id);
    if (item?.type === 'text') ctx.startEdit(id);
    else if (item?.type === 'phone') ctx.request('replace', id);
  };

  const onKey = (e) => {
    if (ctx.editing()) return;
    const mod = e.metaKey || e.ctrlKey;
    const key = e.key.toLowerCase();
    let done = true;
    if (mod && key === 'z') ctx.command(e.shiftKey ? 'redo' : 'undo');
    else if (mod && key === 'y') ctx.command('redo');
    else if (mod && key === 'd') ctx.command('duplicate');
    else if (mod) done = false;
    else if (key === 'delete' || key === 'backspace') ctx.command('delete');
    else if (key === 'escape') ctx.select(null);
    else if (key === 'enter' && ctx.selected()?.type === 'text') ctx.startEdit(ctx.selected().id);
    else if (key.startsWith('arrow') && ctx.selected()) {
      const step = (e.shiftKey ? 10 : 1) / ctx.geo().s;
      const dx = key === 'arrowleft' ? -step : key === 'arrowright' ? step : 0;
      const dy = key === 'arrowup' ? -step : key === 'arrowdown' ? step : 0;
      ctx.begin();
      ctx.live(ctx.selected().id, (it) => { it.x += dx; it.y += dy; });
      ctx.end();
    } else done = false;
    if (done) e.preventDefault();
  };

  el.tabIndex = 0;
  el.style.outline = 'none';
  el.style.userSelect = 'none';
  el.style.webkitUserSelect = 'none';
  el.addEventListener('pointerdown', onDown);
  el.addEventListener('pointermove', onMove);
  el.addEventListener('pointerup', onUp);
  el.addEventListener('pointercancel', onUp);
  el.addEventListener('dblclick', onDouble);
  el.addEventListener('keydown', onKey);
  return () => {
    el.removeEventListener('pointerdown', onDown);
    el.removeEventListener('pointermove', onMove);
    el.removeEventListener('pointerup', onUp);
    el.removeEventListener('pointercancel', onUp);
    el.removeEventListener('dblclick', onDouble);
    el.removeEventListener('keydown', onKey);
  };
}
