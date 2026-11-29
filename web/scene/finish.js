// Applies a finish (body + frame colour) from the device profile. A finish
// with `tint: false` keeps the model's own colours (textured models).

export function applyFinish(device, finishId) {
  const finish = device.profile.finishes.find((f) => f.id === finishId)
    ?? device.profile.finishes[0];
  if (finish.tint === false) return finish.id;
  tint(device.parts.body, finish.body);
  tint(device.parts.frame, finish.frame);
  return finish.id;
}

function tint(meshes, hex) {
  for (const mesh of meshes) mesh.material.color.set(hex);
}
