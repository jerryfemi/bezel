// The live phone in "Make it move": the real Bezel iPhone 13 Pro Max, turning
// slowly and draggable. It uses the studio's own 3D scene files (served under
// /app/ next to this page) and loads only when the section comes into view.
// Until then, or if anything fails, the picture underneath stays.

const APP = '/app/';
const SCREEN = '/images/stride.png';

const host = document.querySelector('[data-live-phone]');
if (host && 'IntersectionObserver' in window) {
  const watch = new IntersectionObserver((entries) => {
    if (!entries.some((e) => e.isIntersecting)) return;
    watch.disconnect();
    start(host).catch((error) => console.info('Live phone not available:', error?.message ?? error));
  }, { rootMargin: '300px' });
  watch.observe(host);
}

async function start(host) {
  const THREE = await import(`${APP}scene/vendor/three_bundle.js`);
  const { loadDevice } = await import(`${APP}scene/device.js`);
  const { applyFinish } = await import(`${APP}scene/finish.js`);
  const { prepare } = await import(`${APP}scene/screen_track.js`);

  const device = await loadDevice(`${APP}devices/iphone-13-pro-max`);
  applyFinish(device, device.profile.defaultFinish);

  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: true });
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 2));

  const scene = new THREE.Scene();
  const pmrem = new THREE.PMREMGenerator(renderer);
  scene.environment = pmrem.fromScene(new THREE.RoomEnvironment(), 0.04).texture;
  const key = new THREE.DirectionalLight('#ffffff', 2.2);
  key.position.set(-1.2, 1.6, 2.5);
  scene.add(key, new THREE.AmbientLight('#ffffff', 0.25));

  // The screenshot on the phone's screen.
  const aspect = device.profile.screens[0].aspect;
  const picture = await new THREE.TextureLoader().loadAsync(SCREEN);
  const screen = new THREE.MeshBasicMaterial({
    map: prepare(picture, picture.image.width / picture.image.height, aspect),
    toneMapped: false,
    side: THREE.DoubleSide,
  });
  for (const mesh of device.parts.screen) mesh.material = screen;

  // Centre the model on the pivot so it turns about its middle.
  const box = new THREE.Box3().setFromObject(device.root);
  device.root.position.sub(box.getCenter(new THREE.Vector3()));
  const pivot = new THREE.Group();
  pivot.add(device.root);
  pivot.rotation.z = THREE.MathUtils.degToRad(-4);
  scene.add(pivot);

  const camera = new THREE.PerspectiveCamera(28, 1, 0.1, 20);
  camera.position.set(0, 0, 0.68 / Math.tan(THREE.MathUtils.degToRad(14)));

  const resize = () => {
    const w = host.clientWidth;
    const h = host.clientHeight;
    renderer.setSize(w, h);
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
  };
  resize();
  new ResizeObserver(resize).observe(host);
  host.appendChild(renderer.domElement);

  // Turning: a slow sway on its own; a drag takes over and lets go with momentum.
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  let turn = -0.45;
  let tilt = 0.12;
  let spin = 0;
  let drag = null;
  let lastInput = -Infinity;

  const canvas = renderer.domElement;
  canvas.addEventListener('pointerdown', (e) => {
    drag = { x: e.clientX, y: e.clientY, turn, tilt };
    spin = 0;
    canvas.setPointerCapture(e.pointerId);
  });
  canvas.addEventListener('pointermove', (e) => {
    if (!drag) return;
    const next = drag.turn + (e.clientX - drag.x) * 0.01;
    spin = next - turn;
    turn = next;
    tilt = Math.max(-0.5, Math.min(0.6, drag.tilt + (e.clientY - drag.y) * 0.006));
  });
  const release = () => { drag = null; lastInput = performance.now(); };
  canvas.addEventListener('pointerup', release);
  canvas.addEventListener('pointercancel', release);

  let visible = true;
  new IntersectionObserver((entries) => { visible = entries.some((e) => e.isIntersecting); }).observe(host);

  const clock = new THREE.Timer();
  renderer.setAnimationLoop(() => {
    if (!visible) return;
    clock.update();
    const dt = Math.min(clock.getDelta(), 0.05);
    const t = clock.getElapsed();
    if (!drag) {
      turn += spin;
      spin *= 0.92;
      // Drift back into the sway a moment after the last drag.
      if (!still && performance.now() - lastInput > 1500) {
        const target = -0.45 + Math.sin(t * 0.6) * 0.5;
        turn += (target - turn) * Math.min(1, dt * 1.5);
        tilt += (0.12 + Math.sin(t * 0.4) * 0.05 - tilt) * Math.min(1, dt * 1.5);
      }
    }
    pivot.rotation.y = turn;
    pivot.rotation.x = tilt;
    renderer.render(scene, camera);
  });

  host.classList.add('is-live');
}
