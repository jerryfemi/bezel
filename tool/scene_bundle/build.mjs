// Run after `flutter build web` (from this folder: npm install, then npm run build).
//
// Bundles build/web/scene/bezel_scene.js and everything it imports into one
// minified file named after its content hash and points index.html at it.
// Browsers then always fetch the new scene after a deploy.
import { build } from 'esbuild';
import { createHash } from 'node:crypto';
import { readFile, writeFile, rm, readdir } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const web = resolve(dirname(fileURLToPath(import.meta.url)), '../../build/web');
const sceneDir = join(web, 'scene');

if (!existsSync(join(sceneDir, 'bezel_scene.js'))) {
  const done = existsSync(sceneDir) && (await readdir(sceneDir)).find((f) => /^bezel_scene\..+\.js$/.test(f));
  console.error(done
    ? `build/web is already bundled (scene/${done}). Run \`flutter build web --release\` again to rebuild.`
    : 'No build/web/scene/bezel_scene.js. Run `flutter build web --release` from the project root first.');
  process.exit(1);
}

const result = await build({
  absWorkingDir: sceneDir,
  entryPoints: ['./bezel_scene.js'],
  bundle: true,
  format: 'esm',
  minify: true,
  legalComments: 'none',
  write: false,
});
const code = result.outputFiles[0].contents;
const hash = createHash('sha256').update(code).digest('hex').slice(0, 10);
const name = `bezel_scene.${hash}.js`;

// Remove only the old entry file. The other loose modules stay: the landing
// page's live phone imports scene/device.js, finish.js, screen_track.js and
// vendor/three_bundle.js directly. The studio itself only loads the bundle.
await rm(join(sceneDir, 'bezel_scene.js'));
await writeFile(join(sceneDir, name), code);

const indexPath = join(web, 'index.html');
const html = await readFile(indexPath, 'utf8');
if (!html.includes('scene/bezel_scene.js')) throw new Error('index.html has no scene/bezel_scene.js script tag');
await writeFile(indexPath, html.replace('scene/bezel_scene.js', `scene/${name}`));

console.log(`scene/${name}  ${(code.length / 1024).toFixed(0)} KB`);
