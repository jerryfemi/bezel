// Renders the clip frame by frame at an exact size and encodes it. Every
// frame uses the same pose, caption and screen logic as the live preview, so
// the file matches what the user saw.
import { poseAt } from '../player.js';
import { createVideoEncoder } from './encode_video.js';
import { createGifEncoder, GIF_FPS } from './encode_gif.js';
import { mixAudio } from './mix_audio.js';
import { pickAudioCodec } from './encode_audio.js';
import { zipFiles } from './zip.js';

const STILL_CLIP_SECONDS = 3; // a clip with nothing timed exports as a 3 s hold

/**
 * `ctx`: {stage, timeline(), tracks(), duration(), applyPose(p), screen(), backdrop, assets, pause()}.
 * `settings`: {format: mp4|webm|gif|png, width, height, fps, name}.
 */
export async function exportClip(ctx, settings, onProgress, isCancelled) {
  const { stage } = ctx;
  const { format, width, height, name } = settings;
  const restoreSize = () => { stage.locked = false; stage.resize(); };
  ctx.pause();
  // Only PNG keeps a see-through background; videos get the chosen colour.
  ctx.backdrop.setOpaque(!settings.transparent);
  stage.locked = true;
  stage.setRenderSize(width, height, 1);

  try {
    if (format === 'png') return await exportStills(ctx, name, onProgress, isCancelled);

    const fps = format === 'gif' ? GIF_FPS : settings.fps;
    const timeline = ctx.timeline();
    const duration = ctx.duration() > 0 ? ctx.duration() : STILL_CLIP_SECONDS;
    const total = Math.max(1, Math.round(duration * fps));

    let audio = null;
    if (format !== 'gif') {
      const codec = await pickAudioCodec(format);
      const buffer = codec ? await mixAudio(ctx.assets, ctx.tracks(), duration) : null;
      if (buffer) audio = { buffer, codec };
    }
    const encoder = format === 'gif'
      ? createGifEncoder({ width, height })
      : await createVideoEncoder({ format, width, height, fps, audio });

    for (let i = 0; i < total; i++) {
      if (isCancelled()) { encoder.cancel(); return null; }
      const t = i / fps;
      const pose = poseAt(timeline, t);
      if (pose) ctx.applyPose(pose);
      ctx.backdrop.setTime(t);
      await ctx.screen()?.prepareFrame(t);
      stage.renderer.render(stage.scene, stage.camera);
      await encoder.addFrame(stage.renderer.domElement, i);
      onProgress(i + 1, total);
      if (i % 4 === 0) await new Promise((r) => setTimeout(r, 0)); // let the UI breathe
    }
    const blob = await encoder.finish();
    return download(blob, `${name}.${format}`);
  } finally {
    ctx.backdrop.setOpaque(false);
    restoreSize();
    ctx.restore?.();
  }
}

/**
 * One screen clip: the frame as it looks now. Several: one PNG per clip, each
 * taken just after the clip starts, in a .zip.
 */
async function exportStills(ctx, name, onProgress, isCancelled) {
  const { stage } = ctx;
  const capture = () => {
    stage.renderer.render(stage.scene, stage.camera);
    return new Promise((r) => stage.renderer.domElement.toBlob(r, 'image/png'));
  };
  const clips = [...(ctx.tracks().screens ?? [])].sort((a, b) => a.start - b.start);
  if (clips.length < 2) {
    onProgress(1, 1);
    return download(await capture(), `${name}.png`);
  }
  const timeline = ctx.timeline();
  const files = [];
  for (let i = 0; i < clips.length; i++) {
    if (isCancelled()) return null;
    const clip = clips[i];
    const t = clip.start + Math.min(0.1, (clip.end - clip.start) / 2);
    const pose = poseAt(timeline, t);
    if (pose) ctx.applyPose(pose);
    ctx.backdrop.setTime(t);
    await ctx.screen()?.prepareFrame(t);
    const number = String(i + 1).padStart(2, '0');
    files.push({ name: `${name}-${number}.png`, blob: await capture() });
    onProgress(i + 1, clips.length);
  }
  return download(await zipFiles(files), `${name}.zip`);
}

function download(blob, filename) {
  const url = URL.createObjectURL(blob);
  const a = Object.assign(document.createElement('a'), { href: url, download: filename });
  document.body.appendChild(a);
  a.click();
  a.remove();
  setTimeout(() => URL.revokeObjectURL(url), 10_000);
  return { filename, bytes: blob.size };
}
