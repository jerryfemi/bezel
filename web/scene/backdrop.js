// Everything behind the device, drawn in 2D at the canvas's pixel size and
// used as the scene background: the colour, spotlight or image, and the text.
// Because it is part of the 3D canvas, it is part of every exported frame.
import * as THREE from './vendor/three_bundle.js';
import { drawTextBox, loadCaptionFont } from './caption.js';
import { placeDevice } from './layout.js';

export function createBackdrop(stage, pivot) {
  const canvas = document.createElement('canvas');
  const g = canvas.getContext('2d');
  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  stage.scene.background = texture;

  let background = { style: 'spotlight', color: '#1A1F2B' };
  let image = null;
  let captions = []; // [{id, start, end, boxes: [...]}] in time order
  let time = 0;
  let editing = null; // {clip, box}: that box is hidden while typed on the canvas
  let shownKey = '';
  let onBounds = null; // (json) => void, set by Flutter
  let opaque = false; // during a video export, a transparent background gets its colour

  // Text clips can sit side by side but not overlap; any number of boxes
  // show together inside one.
  const active = (t) => captions.filter((c) => t >= c.start && t < c.end);
  const keyFor = (t) => active(t).map((c) => c.id).join('|');

  const draw = () => {
    const { width: w, height: h } = stage.renderer.domElement;
    if (!w || !h) return;
    if (canvas.width !== w || canvas.height !== h) {
      Object.assign(canvas, { width: w, height: h });
      texture.dispose(); // GPU texture size is fixed after upload; reallocate
    }
    paintBackground(g, opaque && background.style === 'transparent'
      ? { ...background, style: 'solid' } : background, image, w, h);
    shownKey = keyFor(time);
    placeDevice(pivot, w / h, stage.deviceWidth);
    const bounds = [];
    for (const clip of active(time)) {
      for (const box of clip.boxes ?? []) {
        const hidden = editing?.clip === clip.id && editing.box === box.id;
        bounds.push({ clip: clip.id, box: box.id, ...drawTextBox(g, box, hidden) });
      }
    }
    if (!stage.locked) onBounds?.(JSON.stringify(bounds));
    texture.needsUpdate = true;
    stage.invalidate();
  };
  stage.onResize.push(draw);
  loadCaptionFont().then(draw);

  return {
    async setBackground(next) {
      background = next;
      image = next.style === 'image' && next.imageUrl ? await loadImage(next.imageUrl) : null;
      draw();
    },
    /** captions: [{id, start, end, boxes: [{id, x, y, width, align, lineHeight, runs}]}]. */
    setCaptions(next) { captions = next; draw(); },
    /** Redraws only when different text is due at `t`. */
    setTime(t) {
      time = t;
      if (keyFor(t) !== shownKey) draw();
    },
    /** Hides box `box` of text clip `clip` while it is typed in place (null: none). */
    setEditing(clip, box) { editing = clip ? { clip, box } : null; draw(); },
    /** Reports [{clip, box, x, y, w, h}] (fractions of the frame) after each draw. */
    onCaptionBounds(fn) { onBounds = fn; draw(); },
    /** Exports that can't keep transparency paint the colour instead. */
    setOpaque(on) {
      if (opaque === on) return;
      opaque = on;
      draw();
    },
    redraw: draw,
    dispose() { texture.dispose(); },
  };
}

function paintBackground(g, bg, image, w, h) {
  if (bg.style === 'transparent') {
    g.clearRect(0, 0, w, h); // nothing behind the device: exports keep the alpha
    return;
  }
  g.fillStyle = bg.color;
  g.fillRect(0, 0, w, h);
  if (bg.style === 'spotlight') {
    const grad = g.createRadialGradient(w * 0.5, h * 0.35, 0, w * 0.5, h * 0.35, Math.max(w, h) * 0.75);
    grad.addColorStop(0, shade(bg.color, 0.22));
    grad.addColorStop(1, shade(bg.color, -0.35));
    g.fillStyle = grad;
    g.fillRect(0, 0, w, h);
  }
  if (image) {
    const s = Math.max(w / image.width, h / image.height);
    const iw = image.width * s;
    const ih = image.height * s;
    g.drawImage(image, (w - iw) / 2, (h - ih) / 2, iw, ih);
  }
}

function rgb(hex) {
  const n = parseInt(hex.replace('#', ''), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
}

/** Lightens (amount > 0) or darkens (amount < 0) a hex colour. */
function shade(hex, amount) {
  const mix = amount > 0 ? 255 : 0;
  const k = Math.abs(amount);
  const [r, g, b] = rgb(hex).map((v) => Math.round(v + (mix - v) * k));
  return `rgb(${r}, ${g}, ${b})`;
}

function loadImage(url) {
  return new Promise((resolve, reject) => {
    const img = new Image();
    img.onload = () => resolve(img);
    img.onerror = reject;
    img.src = url;
  });
}
