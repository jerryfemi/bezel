// Cuts a store set into its screenshots at the store's exact size: each
// screen is drawn on its own (background, phones, text), so a phone that
// crosses a cut line lines up exactly in the two files.
import { zipFiles } from '../export/zip.js';
import { drawBackground, drawTexts } from './draw.js';
import { sizeOf } from './model.js';
import { opaquePng } from './png_rgb.js';

/** One screen as a canvas, `index` from 0. `scale` shrinks it (previews). */
export function drawScreen(set, phones, index, scale = 1) {
  const size = sizeOf(set);
  const w = Math.round(size.w * scale);
  const h = Math.round(size.h * scale);
  const out = Object.assign(document.createElement('canvas'), { width: w, height: h });
  const g = out.getContext('2d');
  const ox = index * w;
  drawBackground(g, set, h, ox);
  g.drawImage(phones.renderScreen(set, index, w, h), 0, 0);
  drawTexts(g, set, h, ox);
  return out;
}

const pngOf = (canvas) => new Promise((r) => canvas.toBlob(r, 'image/png'));

/** Every screen as `<name>-01.png`…, in one zip. Resolves with {filename, bytes}. */
export async function exportSet(set, phones, name, onProgress = () => {}) {
  const files = [];
  for (let i = 0; i < set.count; i++) {
    const blob = await opaquePng(drawScreen(set, phones, i));
    files.push({ name: `${name}-${String(i + 1).padStart(2, '0')}.png`, blob });
    onProgress(i + 1, set.count);
    await new Promise((r) => setTimeout(r, 0)); // let the page breathe
  }
  const zip = files.length === 1 ? files[0].blob : await zipFiles(files);
  const filename = files.length === 1 ? files[0].name : `${name}.zip`;
  download(zip, filename);
  return { filename, bytes: zip.size };
}

/** Puts one screen on the clipboard as a PNG. Resolves false where unsupported. */
export async function copyScreen(set, phones, index) {
  if (!navigator.clipboard?.write || typeof ClipboardItem === 'undefined') return false;
  const blob = pngOf(drawScreen(set, phones, index));
  await navigator.clipboard.write([new ClipboardItem({ 'image/png': blob })]);
  return true;
}

/** The whole set, small, as a JPEG data URL (the project's card on Home). */
export function thumbnail(set, phones, width = 640) {
  const size = sizeOf(set);
  const scale = width / (size.w * set.count);
  const parts = Array.from({ length: set.count }, (_, i) => drawScreen(set, phones, i, scale));
  const h = parts[0]?.height ?? 1;
  const out = Object.assign(document.createElement('canvas'), { width: parts.reduce((s, c) => s + c.width, 0), height: h });
  const g = out.getContext('2d');
  let x = 0;
  for (const c of parts) { g.drawImage(c, x, 0); x += c.width; }
  return out.toDataURL('image/jpeg', 0.8);
}

function download(blob, filename) {
  const url = URL.createObjectURL(blob);
  const a = Object.assign(document.createElement('a'), { href: url, download: filename });
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 10_000);
}
