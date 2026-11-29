/** The small JSON file the app reads to know what a device offers. */
export function buildProfile(device, size, screenAspect) {
  return {
    id: device.id,
    name: device.name,
    model: 'model.glb',
    size: round(size),
    screens: [{ id: 'front', aspect: +screenAspect.toFixed(4) }],
    kind: device.kind ?? 'phone',
    // Wide devices start zoomed out a little so they sit well in the frame.
    defaultZoom: device.defaultZoom ?? 1,
    finishes: device.finishes ?? [ORIGINAL(device)],
    defaultFinish: (device.finishes ?? [ORIGINAL(device)])[0].id,
  };
}

/**
 * Devices whose colours come from textures can't be re-tinted cleanly, so
 * they ship one finish that keeps the model's own colours (tint: false).
 * `swatch` is only the colour shown on its button.
 */
const ORIGINAL = (device) => ({
  id: 'original', name: 'Original', body: device.swatch ?? '#8E8E93', frame: device.swatch ?? '#8E8E93', tint: false,
});

function round(obj) {
  return Object.fromEntries(Object.entries(obj).map(([k, v]) => [k, +v.toFixed(4)]));
}
