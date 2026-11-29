// A store set: one wide canvas cut into store screenshots on export.
// Units: the screen height is 1, so a screen is `aspect` wide and the whole
// set is `count * aspect` wide. Items are drawn in three layers: shapes
// (behind), phones, then text (on top); within a layer, in list order.

export const SIZES = {
  iphone69: { w: 1320, h: 2868, device: 'iphone-13-pro-max' },
  ipad13: { w: 2064, h: 2752, device: 'ipad-pro' },
  play: { w: 1080, h: 1920, device: 'iphone-13-pro-max' },
};

export const MAX_SCREENS = 10;

export const sizeOf = (set) => SIZES[set.size] ?? SIZES.iphone69;
export const aspectOf = (set) => { const s = sizeOf(set); return s.w / s.h; };
export const widthOf = (set) => set.count * aspectOf(set);

export const copy = (set) => JSON.parse(JSON.stringify(set));

let counter = 0;
export const newId = (prefix) => `${prefix}${Date.now().toString(36)}${(counter++).toString(36)}`;

export const findItem = (set, id) => set.items.find((i) => i.id === id) ?? null;

/** Items of one layer, in drawing order. */
export const layer = (set, type) => set.items.filter((i) => i.type === type);

/** Phone width over height, for handles before the 3D model reports it. */
export const PHONE_RATIO = 0.48;
