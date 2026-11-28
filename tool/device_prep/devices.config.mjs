// One entry per device Bezel ships. `source` is relative to the repo root.
// `frontAxis` is the direction the screen faces in the source file; prep
// rotates every model so the screen faces +Z with +Y up.
// `screenGlassMeshes` / `islandMeshes` (optional) name meshes whose material
// is shared with unrelated parts, so they get their own.
// Finish colours are close approximations of Apple's published finishes.
// `kind` groups the picker (phone, tablet, computer). Devices without
// `finishes` keep the model's own colours; `swatch` colours their button.
export const devices = [
  {
    id: 'iphone-13-pro-max',
    name: 'iPhone 13 Pro Max',
    source: 'assets/devices/apple_iphone_13_pro_max.glb',
    frontAxis: '-z',
    materials: {
      screen: ['Wallpaper'],
      screenGlass: ['Screen_Glass'],
      body: ['Body'],
      frame: ['Frame', 'Frame2'],
    },
    finishes: [
      { id: 'graphite', name: 'Graphite', body: '#54524F', frame: '#4A4946' },
      { id: 'silver', name: 'Silver', body: '#E9EAE5', frame: '#D6D7D2' },
      { id: 'gold', name: 'Gold', body: '#F4E1C5', frame: '#E3C9A1' },
      { id: 'sierra-blue', name: 'Sierra Blue', body: '#A7C1D9', frame: '#9AB3CB' },
      { id: 'alpine-green', name: 'Alpine Green', body: '#576856', frame: '#4D5C4C' },
    ],
  },
  {
    id: 'iphone-16-pro-max',
    name: 'iPhone 16 Pro Max',
    source: 'assets/devices/iphone_16_pro_max.glb',
    frontAxis: '-x',
    // The front glass shares its material with the lens covers, so it is
    // split out by mesh name and given its own screen-glass material.
    screenGlassMeshes: ['Cube.014_glass.002_0'],
    // The glass over the Dynamic Island; restyled as glossy black at runtime.
    islandMeshes: ['Cube.016_glass.002_0'],
    materials: {
      screen: ['screen.001'],
      screenGlass: [],
      body: ['basecolor.001'],
      frame: ['metalframe.002'],
    },
    finishes: [
      { id: 'black-titanium', name: 'Black Titanium', body: '#3C3C3D', frame: '#4A4A4C' },
      { id: 'white-titanium', name: 'White Titanium', body: '#F2F1ED', frame: '#D9D7D1' },
      { id: 'natural-titanium', name: 'Natural Titanium', body: '#C2BCB2', frame: '#A9A399' },
      { id: 'desert-titanium', name: 'Desert Titanium', body: '#BFA48F', frame: '#A88E79' },
    ],
  },
  {
    id: 'iphone-17-pro-max', name: 'iPhone 17 Pro Max', kind: 'phone',
    source: 'assets/devices/apple_iphone_17_pro_max.glb', frontAxis: '+z', swatch: '#F26B2A',
    materials: { screen: ['BsXHDwLKqtDOfrW'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'iphone-16-plus', name: 'iPhone 16 Plus', kind: 'phone',
    source: 'assets/devices/iphone_16_plus_green.glb', frontAxis: '+z', swatch: '#9FCBC6',
    materials: { screen: ['XucwLEVEEcLuQUI'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'iphone-duo', name: 'iPhone Duo (fold)', kind: 'phone',
    source: 'assets/devices/apple_iphone_duo_fold.glb', frontAxis: '+z', swatch: '#E8E4DC',
    materials: { screen: ['C_StarWhite_Screen_Inner'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'ipad-mini', name: 'iPad mini', kind: 'tablet', defaultZoom: 0.7,
    source: 'assets/devices/ipad_mini_6_2021.glb', frontAxis: '-z', swatch: '#8E8AA8',
    materials: { screen: ['Screen'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'ipad-pro', name: 'iPad Pro', kind: 'tablet', defaultZoom: 0.7,
    source: 'assets/devices/apple_ipad_pro.glb', frontAxis: '+z', swatch: '#2A2A2C',
    materials: { screen: ['screen'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'ipad-pro-keyboard-black', name: 'iPad Pro + Keyboard', kind: 'tablet', defaultZoom: 0.7,
    source: 'assets/devices/ipad_pro13in_black_m4.glb', frontAxis: '+x', swatch: '#1F1F21',
    materials: { screen: ['jcIAFNBmpIebNBE'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'ipad-pro-keyboard-silver', name: 'iPad Pro + Keyboard (silver)', kind: 'tablet', defaultZoom: 0.7,
    source: 'assets/devices/ipad_pro_13in_silver_m4.glb', frontAxis: '+x', swatch: '#D8D8DA',
    materials: { screen: ['otqLWQuZkhmipQs'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'macbook-air-15', name: 'MacBook Air 15"', kind: 'computer', defaultZoom: 0.7,
    source: 'assets/devices/apple_macbook_air_15_space_gray_2023.glb', frontAxis: '+z', swatch: '#545659',
    materials: { screen: ['VNZklasZKSWjWUk'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'macbook-air-15-m2', name: 'MacBook Air 15" (M2)', kind: 'computer', defaultZoom: 0.7,
    source: 'assets/devices/mackbook_air_15_m2.glb', frontAxis: '+z', swatch: '#2E3440',
    materials: { screen: ['Glass_-_Heavy_Color'], screenGlass: [], body: [], frame: [] },
    // The lid's front is one painted piece; give it a black border.
    insetScreen: { left: 0.016, right: 0.016, top: 0.03, bottom: 0.05 },
  },
  {
    id: 'macbook-pro-16', name: 'MacBook Pro 16"', kind: 'computer', defaultZoom: 0.7,
    source: 'assets/devices/macbook_pro_m3_16_inch_2024.glb', frontAxis: '+z', swatch: '#B0B2B4',
    materials: { screen: ['sfCQkHOWyrsLmor'], screenGlass: [], body: [], frame: [] },
  },
  {
    id: 'imac', name: 'iMac', kind: 'computer', defaultZoom: 0.7,
    source: 'assets/devices/apple_imac.glb', frontAxis: '-z', swatch: '#C9D6E8',
    materials: { screen: ['Matriau.001'], screenGlass: [], body: [], frame: [] },
    // The front is one painted piece; give it the iMac's light border and chin.
    insetScreen: { left: 0.022, right: 0.022, top: 0.032, bottom: 0.19, color: [0.93, 0.93, 0.92] },
  },
];
