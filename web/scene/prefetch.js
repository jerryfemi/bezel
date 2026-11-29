// Warms the browser cache with device models while the person is still on
// Home, so opening a project shows the device almost at once. Runs when the
// page is idle, one file at a time, at low priority.
const done = new Set();

const idle = () => new Promise((resolve) =>
  (window.requestIdleCallback ?? ((cb) => setTimeout(cb, 300)))(() => resolve()));

/** `baseUrls`: device folders such as `devices/iphone-13-pro-max`. */
export async function prefetchDevices(baseUrls) {
  for (const baseUrl of baseUrls) {
    if (done.has(baseUrl)) continue;
    done.add(baseUrl);
    await idle();
    try {
      const profile = await (await fetch(`${baseUrl}/profile.json`, { priority: 'low' })).json();
      const model = new URL(profile.model, new URL(`${baseUrl}/`, document.baseURI));
      await (await fetch(model, { priority: 'low' })).arrayBuffer();
    } catch (_) {
      done.delete(baseUrl); // offline or missing: the editor loads it as usual
    }
  }
}
