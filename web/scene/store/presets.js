// The three starting layouts. Each returns the set's background and items
// for `count` screens, using the screenshots in `assets` (ids, in order).
import { aspectOf, newId } from './model.js';

const HEADLINES = [
  'Your app, at a *glance.*',
  'The feature people *love.*',
  'Show it in *action.*',
  'Made to fit *your day.*',
  'Ready when *you are.*',
];
const headline = (i) => HEADLINES[i % HEADLINES.length];

const text = (x, y, w, t, color, accent, size) => ({
  id: newId('t'), type: 'text', x, y, w, text: t, size, color, accent, font: 'bricolage', align: 'left',
});
const phone = (x, y, h, asset, turn = 0, tilt = 0, roll = 0) => ({
  id: newId('p'), type: 'phone', x, y, h, asset: asset ?? null, turn, tilt, roll,
});

export function seedLayout(layout, set, assets) {
  const a = aspectOf(set);
  const n = set.count;
  const pick = (i) => (assets.length ? assets[i % assets.length] : null);
  const items = [];

  if (layout === 'classic') {
    for (let i = 0; i < n; i++) {
      items.push(phone((i + 0.5) * a, 0.62, 0.72, pick(i)));
      items.push(text(i * a + a * 0.09, 0.06, a * 0.82, headline(i), '#0A1033', '#0A1033', 0.046));
    }
    return { background: { stops: ['#C8FF3D', '#C8FF3D'], angle: 180 }, items };
  }

  if (layout === 'big') {
    for (let i = 0; i < n; i++) {
      items.push(phone((i + 0.5) * a, 0.76, 0.86, pick(i), -8, 4, 0));
      items.push(text(i * a + a * 0.09, 0.05, a * 0.82, headline(i), '#FFFFFF', '#C8FF3D', 0.05));
    }
    return { background: { stops: ['#16286E', '#0A1033'], angle: 180 }, items };
  }

  // Panorama: phones alternate between lying across a cut line and sitting
  // in the middle of the next screen, so the set reads as one picture.
  items.push({ id: newId('s'), type: 'circle', x: 2.1 * a, y: 0.83, r: 0.39, color: '#C8FF3D', opacity: 0.92, ring: false });
  items.push({ id: newId('s'), type: 'circle', x: 4.25 * a, y: 0.21, r: 0.48, color: '#C8FF3D', opacity: 0.35, ring: true });
  const rolls = [-18, 6, 16, -6];
  const turns = [-10, 8, -12, 10];
  let x = a;
  for (let k = 0; x < n * a; k++) {
    items.push(phone(x, 0.67, 0.8, pick(k), turns[k % 4], 4, rolls[k % 4]));
    x += 1.5 * a;
  }
  for (let i = 0; i < n; i++) {
    items.push(text(i * a + a * 0.08, 0.055, a * 0.84, headline(i), '#FFFFFF', '#C8FF3D', 0.052));
  }
  return { background: { stops: ['#0A1033', '#16286E', '#0B0D14'], angle: 100 }, items };
}
