// Entry point for store sets (App Store / Google Play screenshots). Exposes
// window.BezelStore.mount(host, onChange, onState, onRequest); Flutter drives
// it through the returned handle. The set is edited here, with its own undo,
// and Flutter is told after every change (onChange) so it can save.
import { loadCaptionFont } from '../caption.js';
import { pickFile } from '../pick_file.js';
import { drawBackground, drawTexts } from './draw.js';
import { attachInput } from './input.js';
import { drawOverlay } from './overlay.js';
import { createPhones } from './phones.js';
import { createHistory } from './history.js';
import { editText } from './text_edit.js';
import { exportSet, copyScreen, thumbnail } from './export.js';
import { seedLayout } from './presets.js';
import { aspectOf, copy, findItem, layer, newId, sizeOf, widthOf, MAX_SCREENS } from './model.js';

const PAD = { side: 28, top: 34, bottom: 22 };

function mount(host, onChange = () => {}, onState = () => {}, onRequest = () => {}) {
  host.style.position = 'relative';
  host.style.userSelect = 'none';
  host.style.webkitUserSelect = 'none';
  const layerCanvas = (z) => {
    const c = document.createElement('canvas');
    Object.assign(c.style, { position: 'absolute', zIndex: String(z), pointerEvents: 'none' });
    host.appendChild(c);
    return c;
  };
  const bg = layerCanvas(1);
  const phones = createPhones();
  Object.assign(phones.canvas.style, { position: 'absolute', zIndex: '2', pointerEvents: 'none' });
  host.appendChild(phones.canvas);
  const fg = layerCanvas(3);
  const ui = layerCanvas(4);
  ui.style.pointerEvents = 'auto';
  ui.style.inset = '0';
  ui.style.width = '100%';
  ui.style.height = '100%';

  let set = null;
  let selectedId = null;
  let hoveredId = null;
  let editingId = null;
  let stopEditing = null;
  let pending = null;
  let boxes = new Map();
  let geo = { left: 0, top: 0, s: 1, dpr: 1 };
  let showCuts = true;
  let frame = 0;
  const history = createHistory();

  const measure = () => {
    const w = host.clientWidth;
    const h = host.clientHeight;
    const W = widthOf(set);
    const s = Math.max(1, Math.min((w - PAD.side * 2) / W, h - PAD.top - PAD.bottom));
    return {
      left: Math.round((w - W * s) / 2), top: Math.round(PAD.top + (h - PAD.top - PAD.bottom - s) / 2),
      s, dpr: Math.min(window.devicePixelRatio || 1, 2), w, h,
    };
  };

  const place = (c, cssW, cssH, left, top, dpr) => {
    Object.assign(c.style, { left: `${left}px`, top: `${top}px`, width: `${cssW}px`, height: `${cssH}px` });
    const pw = Math.round(cssW * dpr);
    const ph = Math.round(cssH * dpr);
    if (c.width !== pw || c.height !== ph) { c.width = pw; c.height = ph; }
  };

  const draw = () => {
    frame = 0;
    if (!set || !host.clientWidth) return;
    geo = measure();
    const W = widthOf(set) * geo.s;
    const H = geo.s;
    for (const c of [bg, fg]) place(c, W, H, geo.left, geo.top, geo.dpr);
    Object.assign(phones.canvas.style, { left: `${geo.left}px`, top: `${geo.top}px`, width: `${W}px`, height: `${H}px` });
    place(ui, geo.w, geo.h, 0, 0, geo.dpr);
    ui.style.left = '0'; ui.style.top = '0';

    const gb = bg.getContext('2d');
    gb.setTransform(1, 0, 0, 1, 0, 0);
    drawBackground(gb, set, H * geo.dpr, 0);
    phones.sync(set);
    phones.render(set, W, H, geo.dpr);
    const gf = fg.getContext('2d');
    gf.setTransform(1, 0, 0, 1, 0, 0);
    gf.clearRect(0, 0, fg.width, fg.height);
    boxes = drawTexts(gf, set, H * geo.dpr, 0, editingId);
    drawUi();
  };

  const drawUi = () => {
    if (!set) return;
    drawOverlay(ui.getContext('2d'), set, geo, {
      selected: findItem(set, selectedId), hovered: findItem(set, hoveredId),
      ratio: phones.ratio, boxes, showCuts, editing: Boolean(editingId),
    });
  };

  const schedule = () => { if (!frame) frame = requestAnimationFrame(draw); };
  phones.onReady = schedule;

  const emitState = () => onState(JSON.stringify({
    selected: findItem(set, selectedId), canUndo: history.canUndo, canRedo: history.canRedo,
  }));
  const changed = () => { schedule(); emitState(); onChange(JSON.stringify(set)); };

  /** Records an undo step, applies `fn` to the set, and tells Flutter. */
  const change = (fn, key = null) => {
    history.push(JSON.stringify(set), key);
    fn(set);
    changed();
  };

  const select = (id) => {
    if (selectedId === id) return;
    selectedId = id;
    drawUi();
    emitState();
  };

  const screenInView = () => {
    const sel = findItem(set, selectedId);
    const a = aspectOf(set);
    const i = sel ? Math.floor((sel.type === 'text' ? sel.x + sel.w / 2 : sel.x) / a) : 0;
    return Math.min(set.count - 1, Math.max(0, i));
  };

  const startEdit = (id) => {
    const item = findItem(set, id);
    if (!item || item.type !== 'text') return;
    const before = JSON.stringify(set);
    editingId = id;
    selectedId = id;
    draw();
    stopEditing = editText(host, item, geo, (text) => { item.text = text; }, (text) => {
      editingId = null;
      stopEditing = null;
      item.text = text;
      if (JSON.stringify(set) !== before) history.push(before);
      changed();
      ui.focus({ preventScroll: true });
    });
  };

  const commands = {
    undo() { const s = history.undo(JSON.stringify(set)); if (s) { set = JSON.parse(s); changed(); } },
    redo() { const s = history.redo(JSON.stringify(set)); if (s) { set = JSON.parse(s); changed(); } },
    delete() {
      if (!selectedId) return;
      const id = selectedId;
      selectedId = null;
      change((s) => { s.items = s.items.filter((i) => i.id !== id); });
    },
    duplicate() {
      const item = findItem(set, selectedId);
      if (!item) return;
      const dup = { ...copy(item), id: newId(item.id[0]), x: item.x + 0.03, y: item.y + 0.03 };
      change((s) => { s.items.splice(s.items.indexOf(item) + 1, 0, dup); });
      select(dup.id);
    },
    forward() { reorder(1); },
    back() { reorder(-1); },
    addText() {
      const a = aspectOf(set);
      const i = screenInView();
      const t = { id: newId('t'), type: 'text', x: i * a + a * 0.08, y: 0.4, w: a * 0.84, text: 'New *headline*', size: 0.05, color: '#FFFFFF', accent: '#C8FF3D', font: 'bricolage', align: 'left' };
      change((s) => { s.items.push(t); });
      select(t.id);
    },
    addPhone(asset) {
      const a = aspectOf(set);
      const i = screenInView();
      const p = { id: newId('p'), type: 'phone', x: (i + 0.5) * a, y: 0.62, h: 0.72, asset: asset ?? null, turn: 0, tilt: 0, roll: 0 };
      change((s) => { s.items.push(p); });
      select(p.id);
    },
    addCircle() {
      const a = aspectOf(set);
      const c = { id: newId('s'), type: 'circle', x: (screenInView() + 0.5) * a, y: 0.5, r: 0.2, color: '#C8FF3D', opacity: 1, ring: false };
      change((s) => { s.items.push(c); });
      select(c.id);
    },
    replace(asset) {
      const item = findItem(set, selectedId);
      if (item?.type === 'phone') change(() => { item.asset = asset; });
    },
    select(id) { select(id || null); },
    setDevice(id) { change((s) => { s.device = id; }); phones.setDevice(id).then(schedule); },
    relayout(layout) {
      const assets = layer(set, 'phone').map((p) => p.asset).filter(Boolean);
      change((s) => { Object.assign(s, seedLayout(layout, s, assets), { layout }); });
      select(null);
    },
  };

  const reorder = (dir) => {
    const item = findItem(set, selectedId);
    if (!item) return;
    const same = set.items.filter((i) => i.type === item.type);
    const next = same[same.indexOf(item) + dir];
    if (!next) return;
    change((s) => {
      const a = s.items.indexOf(item);
      const b = s.items.indexOf(next);
      [s.items[a], s.items[b]] = [s.items[b], s.items[a]];
    });
  };

  const detach = attachInput(ui, {
    set: () => set,
    geo: () => geo,
    ratio: () => phones.ratio,
    boxes: () => boxes,
    hitPhone: (x, y) => phones.hit(set, x, y),
    selected: () => findItem(set, selectedId),
    select,
    hover: (id) => { if (hoveredId !== id) { hoveredId = id; drawUi(); } },
    begin: () => { pending = JSON.stringify(set); },
    live: (id, fn) => { const it = findItem(set, id); if (it) { fn(it); schedule(); } },
    end: () => {
      if (pending && pending !== JSON.stringify(set)) { history.push(pending); changed(); }
      pending = null;
    },
    startEdit,
    editing: () => Boolean(editingId),
    request: (kind, id) => onRequest(kind, id),
    command: (name, arg) => commands[name]?.(arg),
  });

  const observer = new ResizeObserver(schedule);
  observer.observe(host);
  loadCaptionFont().then(schedule);

  return {
    /** Opens a set (JSON). A set with `seed` gets its layout filled in first. */
    load(json) {
      stopEditing?.();
      set = JSON.parse(json);
      selectedId = null;
      history.clear();
      let seeded = false;
      if (set.seed) {
        Object.assign(set, seedLayout(set.layout ?? 'panorama', set, set.seed.assets ?? []));
        delete set.seed;
        seeded = true;
      }
      phones.setDevice(set.device ?? sizeOf(set).device).then(schedule);
      schedule();
      emitState();
      if (seeded) onChange(JSON.stringify(set));
    },
    addAsset(id, url) { phones.addAsset(id, url); schedule(); },
    /** Changes one item (or the set itself, with id 'set'): patch is JSON. */
    update(id, patchJson) {
      const patch = JSON.parse(patchJson);
      const target = id === 'set' ? set : findItem(set, id);
      if (!target) return;
      if (patch.count) patch.count = Math.min(MAX_SCREENS, Math.max(1, Math.round(patch.count)));
      change(() => { Object.assign(target, patch); }, `${id}:${Object.keys(patch).sort().join()}`);
      if (id === 'set' && patch.device) phones.setDevice(patch.device).then(schedule);
    },
    command(name, arg) { commands[name]?.(arg ?? null); },
    setCutLines(on) { showCuts = on; drawUi(); },
    async exportSet(name) {
      const result = await exportSet(set, phones, name);
      draw();
      return JSON.stringify(result);
    },
    async copyScreen(index) {
      const ok = await copyScreen(set, phones, index ?? screenInView());
      draw();
      return ok;
    },
    snapshot() {
      if (!set || !phones.ratio) return null;
      const url = thumbnail(set, phones);
      draw();
      return url;
    },
    dispose() {
      stopEditing?.();
      detach();
      observer.disconnect();
      if (frame) cancelAnimationFrame(frame);
      phones.dispose();
      host.replaceChildren();
    },
  };
}

/** Opens the file picker for several files. Resolves with [{name, type, bytes}]. */
function pickFiles(accept) {
  return new Promise((resolve) => {
    const input = Object.assign(document.createElement('input'), { type: 'file', accept, multiple: true });
    input.style.display = 'none';
    document.body.appendChild(input);
    let settled = false;
    const finish = (v) => { if (!settled) { settled = true; input.remove(); resolve(v); } };
    input.addEventListener('change', async () => {
      const files = [...(input.files ?? [])];
      finish(await Promise.all(files.map(async (f) => ({ name: f.name, type: f.type, bytes: new Uint8Array(await f.arrayBuffer()) }))));
    });
    input.addEventListener('cancel', () => finish([]));
    input.click();
  });
}

export const BezelStore = { mount, pickFiles, pickFile };
