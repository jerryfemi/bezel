// Encodes a canvas as a PNG with no alpha channel. The App Store refuses
// screenshots that have one, even a fully opaque one, and canvas.toBlob
// always writes it. Uses the browser's own deflate (CompressionStream).
import { crc32 } from '../export/zip.js';

export async function opaquePng(canvas) {
  const { width: w, height: h } = canvas;
  const rgba = canvas.getContext('2d').getImageData(0, 0, w, h).data;
  const raw = new Uint8Array((w * 3 + 1) * h); // each row: filter byte 0, then RGB
  for (let y = 0, i = 0, o = 0; y < h; y++) {
    raw[o++] = 0;
    for (let x = 0; x < w; x++, i += 4) {
      raw[o++] = rgba[i];
      raw[o++] = rgba[i + 1];
      raw[o++] = rgba[i + 2];
    }
  }
  const zlib = new Uint8Array(await new Response(
    new Blob([raw]).stream().pipeThrough(new CompressionStream('deflate')),
  ).arrayBuffer());

  const header = new Uint8Array(13);
  const v = new DataView(header.buffer);
  v.setUint32(0, w);
  v.setUint32(4, h);
  header.set([8, 2, 0, 0, 0], 8); // 8-bit, truecolour (RGB), no interlace
  return new Blob([
    new Uint8Array([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', header), chunk('IDAT', zlib), chunk('IEND', new Uint8Array(0)),
  ], { type: 'image/png' });
}

function chunk(type, data) {
  const out = new Uint8Array(12 + data.length);
  const v = new DataView(out.buffer);
  v.setUint32(0, data.length);
  out.set([...type].map((c) => c.charCodeAt(0)), 4);
  out.set(data, 8);
  v.setUint32(8 + data.length, crc32(out.subarray(4, 8 + data.length)));
  return out;
}
