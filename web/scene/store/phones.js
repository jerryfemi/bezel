// The phones of a store set, in 3D: one prepared device model, copied once
// per phone, each with its own screenshot. A long lens keeps phones across
// the wide set looking alike wherever they sit.
import * as THREE from '../vendor/three_bundle.js';
import { loadDevice } from '../device.js';
import { applyFinish } from '../finish.js';
import { prepare } from '../screen_track.js';
import { drawDefaultWallpaper } from '../default_wallpaper.js';
import { layer, widthOf } from './model.js';

const FOV = 14;
const DISTANCE = 0.5 / Math.tan(THREE.MathUtils.degToRad(FOV / 2)); // set height fills the view

export function createPhones() {
  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true, preserveDrawingBuffer: true });
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  const canvas = renderer.domElement;

  const scene = new THREE.Scene();
  const pmrem = new THREE.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(new THREE.RoomEnvironment(), 0.04).texture;
  const key = new THREE.DirectionalLight('#ffffff', 2.3);
  scene.add(key, key.target, new THREE.AmbientLight('#ffffff', 0.25));
  const camera = new THREE.PerspectiveCamera(FOV, 1, 0.1, 100);
  const raycaster = new THREE.Raycaster();

  let device = null; // {id, profile, root, ratio}
  let loading = null;
  const phones = new Map(); // item id -> {root, material, asset}
  const textures = new Map(); // asset id -> texture
  const urls = new Map(); // asset id -> url
  let blank = null;
  let onReady = () => {};

  const textureFor = (assetId) => {
    if (!device) return null;
    const aspect = device.profile.screens[0].aspect;
    if (!assetId || !urls.has(assetId)) {
      blank ??= prepare(new THREE.CanvasTexture(drawDefaultWallpaper(aspect)), aspect, aspect);
      return blank;
    }
    if (textures.has(assetId)) return textures.get(assetId);
    textures.set(assetId, null);
    new THREE.TextureLoader().loadAsync(urls.get(assetId)).then((t) => {
      textures.set(assetId, prepare(t, t.image.width / t.image.height, aspect));
      for (const p of phones.values()) if (p.asset === assetId) p.asset = undefined; // re-apply
      onReady();
    }).catch(() => textures.delete(assetId));
    return blank;
  };

  const place = (p, item) => {
    p.root.position.set(item.x, -item.y, 0);
    p.root.scale.setScalar(item.h);
    const d = THREE.MathUtils.degToRad;
    // Roll is clockwise on screen, like a CSS rotation.
    p.root.rotation.set(d(item.tilt ?? 0), d(item.turn ?? 0), -d(item.roll ?? 0), 'YXZ');
    if (p.asset !== item.asset) {
      const t = textureFor(item.asset);
      if (t) { p.material.map = t; p.material.needsUpdate = true; }
      if ((t && t !== blank) || !item.asset) p.asset = item.asset;
    }
  };

  const api = {
    canvas,
    /** Width over height of the loaded phone (the selection box uses it). */
    get ratio() { return device?.ratio ?? null; },
    set onReady(fn) { onReady = fn; },

    async setDevice(id) {
      if (device?.id === id) return;
      if (loading?.id === id) return loading.promise;
      const promise = loadDevice(`devices/${id}`).then((d) => {
        applyFinish(d, d.profile.defaultFinish);
        for (const p of phones.values()) scene.remove(p.root);
        phones.clear();
        for (const t of textures.values()) t?.dispose();
        textures.clear();
        blank?.dispose();
        blank = null;
        device = { id, ...d, ratio: d.profile.size?.width ?? 0.48 };
        onReady();
      });
      loading = { id, promise };
      return promise;
    },

    addAsset(id, url) { urls.set(id, url); },

    /** Matches the 3D phones to the set's phone items. */
    sync(set) {
      if (!device) return;
      const items = layer(set, 'phone');
      const keep = new Set(items.map((i) => i.id));
      for (const [id, p] of phones) if (!keep.has(id)) { scene.remove(p.root); p.material.dispose(); phones.delete(id); }
      items.forEach((item, order) => {
        let p = phones.get(item.id);
        if (!p) {
          const root = device.root.clone(true);
          const material = new THREE.MeshBasicMaterial({ toneMapped: false, side: THREE.DoubleSide });
          root.traverse((o) => { if (o.isMesh && o.material?.name === 'bezel:screen') o.material = material; });
          root.userData.itemId = item.id;
          p = { root, material, asset: undefined };
          phones.set(item.id, p);
          scene.add(root);
        }
        p.root.renderOrder = order;
        place(p, item);
      });
    },

    /** Draws the whole set at `w` × `h` CSS pixels. */
    render(set, w, h, dpr) {
      renderer.setPixelRatio(dpr);
      renderer.setSize(w, h, false);
      api.aim(set);
      camera.clearViewOffset();
      renderer.render(scene, camera);
    },

    /** Draws screen `index` alone at `w` × `h` pixels (export). Returns the canvas. */
    renderScreen(set, index, w, h) {
      renderer.setPixelRatio(1);
      renderer.setSize(w, h, false);
      api.aim(set);
      camera.setViewOffset(w * set.count, h, index * w, 0, w, h);
      renderer.render(scene, camera);
      camera.clearViewOffset();
      return canvas;
    },

    aim(set) {
      const W = widthOf(set);
      camera.aspect = W;
      camera.position.set(W / 2, -0.5, DISTANCE);
      camera.updateProjectionMatrix();
      key.position.set(W / 2 - 1.2, 1.5, 3);
      key.target.position.set(W / 2, -0.5, 0);
      key.target.updateMatrixWorld();
    },

    /** The phone under a point (in set units), or null. */
    hit(set, x, y) {
      api.aim(set);
      const W = widthOf(set);
      raycaster.setFromCamera(new THREE.Vector2((x / W) * 2 - 1, 1 - y * 2), camera);
      const roots = [...phones.values()].map((p) => p.root);
      const found = raycaster.intersectObjects(roots, true)[0];
      let o = found?.object;
      while (o && !o.userData.itemId) o = o.parent;
      return o?.userData.itemId ?? null;
    },

    dispose() {
      for (const p of phones.values()) p.material.dispose();
      for (const t of textures.values()) t?.dispose();
      blank?.dispose();
      pmrem.dispose();
      renderer.dispose();
      canvas.remove();
    },
  };
  return api;
}
