import { CANONICAL } from './materials.mjs';
import { screenAxes, screenPrimitives } from './screen_uv.mjs';

/**
 * For models whose display and border are one painted surface (iMac,
 * MacBook Air M2): the old surface becomes a plain black frame, and a new
 * screen is laid just in front of it, inset to where the real display sits.
 * `inset` = { left, right, top, bottom } as fractions of that surface, and
 * optionally `color` ([r, g, b], 0–1) for the border, black by default.
 */
export function insetScreen(doc, inset) {
  if (!inset) return;
  const prims = screenPrimitives(doc);
  const { n, u, v } = screenAxes(prims);
  const ext = extent(prims, n, u, v);

  // The old surface: matte black, no longer the screen.
  const screenMaterial = prims[0].getMaterial();
  const frame = screenMaterial.clone().setName('bezel:bezel_black')
    .setBaseColorTexture(null).setEmissiveTexture(null)
    .setBaseColorFactor([...(inset.color ?? [0.01, 0.01, 0.012]), 1]).setEmissiveFactor([0, 0, 0])
    .setMetallicFactor(0).setRoughnessFactor(0.35);
  prims.forEach((p) => p.setMaterial(frame));

  // The new screen: a quad over the display area, a hair in front.
  const w = ext.u1 - ext.u0, h = ext.v1 - ext.v0;
  const u0 = ext.u0 + w * inset.left, u1 = ext.u1 - w * inset.right;
  const v0 = ext.v0 + h * inset.bottom, v1 = ext.v1 - h * inset.top;
  const d = ext.n1 + Math.max(w, h) * 0.0015;
  const at = (a, b) => [0, 1, 2].map((i) => u[i] * a + v[i] * b + n[i] * d);
  const corners = [at(u0, v0), at(u1, v0), at(u1, v1), at(u0, v1)];

  const buffer = doc.getRoot().listBuffers()[0];
  const position = doc.createAccessor().setType('VEC3').setBuffer(buffer)
    .setArray(new Float32Array(corners.flat()));
  const normal = doc.createAccessor().setType('VEC3').setBuffer(buffer)
    .setArray(new Float32Array([...n, ...n, ...n, ...n]));
  const indices = doc.createAccessor().setType('SCALAR').setBuffer(buffer)
    .setArray(new Uint16Array([0, 1, 2, 0, 2, 3]));
  const quad = doc.createPrimitive().setMaterial(screenMaterial)
    .setAttribute('POSITION', position).setAttribute('NORMAL', normal).setIndices(indices);
  const mesh = doc.createMesh('bezel_screen').addPrimitive(quad);
  const node = doc.createNode('bezel_screen').setMesh(mesh);
  doc.getRoot().listScenes()[0].addChild(node);
  screenMaterial.setName(CANONICAL.screen).setDoubleSided(false);
}

function extent(prims, n, u, v) {
  const e = { u0: Infinity, u1: -Infinity, v0: Infinity, v1: -Infinity, n1: -Infinity };
  const p = [];
  for (const prim of prims) {
    const pos = prim.getAttribute('POSITION');
    for (let i = 0; i < pos.getCount(); i++) {
      pos.getElement(i, p);
      const a = dot(p, u), b = dot(p, v), c = dot(p, n);
      e.u0 = Math.min(e.u0, a); e.u1 = Math.max(e.u1, a);
      e.v0 = Math.min(e.v0, b); e.v1 = Math.max(e.v1, b);
      e.n1 = Math.max(e.n1, c);
    }
  }
  return e;
}

const dot = (a, b) => a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
