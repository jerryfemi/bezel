import { CANONICAL } from './materials.mjs';

/**
 * Gives the screen a clean 0..1 UV map across its face, so any image or
 * video fills it edge to edge. Works in the screen's own plane, so a
 * laptop lid tilted back maps as cleanly as an upright phone.
 * Returns the screen's width / height ratio for cropping media.
 */
export function planarScreenUVs(doc) {
  const prims = screenPrimitives(doc);
  if (!prims.length) throw new Error('No screen primitive found');
  const { u, v } = screenAxes(prims);

  // Extent of the screen along each axis.
  let uMin = Infinity, uMax = -Infinity, vMin = Infinity, vMax = -Infinity;
  const p = [];
  for (const prim of prims) {
    const pos = prim.getAttribute('POSITION');
    for (let i = 0; i < pos.getCount(); i++) {
      pos.getElement(i, p);
      const a = dot(p, u), b = dot(p, v);
      uMin = Math.min(uMin, a); uMax = Math.max(uMax, a);
      vMin = Math.min(vMin, b); vMax = Math.max(vMax, b);
    }
  }
  const w = uMax - uMin;
  const h = vMax - vMin;

  for (const prim of prims) {
    const pos = prim.getAttribute('POSITION');
    const uv = new Float32Array(pos.getCount() * 2);
    for (let i = 0; i < pos.getCount(); i++) {
      pos.getElement(i, p);
      uv[i * 2] = (dot(p, u) - uMin) / w;
      uv[i * 2 + 1] = 1 - (dot(p, v) - vMin) / h;
    }
    const accessor = doc.createAccessor().setType('VEC2').setArray(uv)
      .setBuffer(doc.getRoot().listBuffers()[0]);
    prim.setAttribute('TEXCOORD_0', accessor);
  }
  return w / h;
}

/**
 * The screen's facing direction n (area-weighted normal), its horizontal
 * axis u (world +X laid onto the screen) and vertical axis v (pointing up).
 */
export function screenAxes(prims) {
  const n = [0, 0, 0];
  const A = [], B = [], C = [];
  for (const prim of prims) {
    const pos = prim.getAttribute('POSITION');
    const idx = prim.getIndices();
    const count = idx ? idx.getCount() : pos.getCount();
    for (let t = 0; t < count; t += 3) {
      pos.getElement(idx ? idx.getScalar(t) : t, A);
      pos.getElement(idx ? idx.getScalar(t + 1) : t + 1, B);
      pos.getElement(idx ? idx.getScalar(t + 2) : t + 2, C);
      const c = cross(sub(B, A), sub(C, A));
      n[0] += c[0]; n[1] += c[1]; n[2] += c[2];
    }
  }
  // Double-sided screens can cancel out; they face the camera (+Z) anyway.
  const nn = norm(n) > 1e-9 && n[2] > 0 ? normalize(n) : [0, 0, 1];
  const u = normalize(sub([1, 0, 0], scale(nn, nn[0])));
  const v = cross(nn, u);
  return { n: nn, u, v };
}

export function screenPrimitives(doc) {
  return doc.getRoot().listMeshes()
    .flatMap((m) => m.listPrimitives())
    .filter((p) => p.getMaterial()?.getName() === CANONICAL.screen);
}

const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
const sub = (a, b) => [a[0] - b[0], a[1] - b[1], a[2] - b[2]];
const scale = (a, k) => [a[0] * k, a[1] * k, a[2] * k];
const cross = (a, b) => [a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0]];
const norm = (a) => Math.hypot(a[0], a[1], a[2]);
const normalize = (a) => scale(a, 1 / norm(a));
