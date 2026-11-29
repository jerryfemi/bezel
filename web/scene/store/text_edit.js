// Typing a text item in place: a borderless textarea over the item, in the
// same font and size, while the canvas hides the drawn copy. Enter adds a
// line; Esc or a click elsewhere finishes. *Stars* mark the accent colour.
import { textCss } from './draw.js';

export function editText(host, item, geo, onInput, onDone) {
  const area = document.createElement('textarea');
  const css = textCss(item, geo.s);
  Object.assign(area.style, {
    position: 'absolute',
    left: `${geo.left + item.x * geo.s}px`,
    top: `${geo.top + item.y * geo.s}px`,
    width: `${item.w * geo.s}px`,
    padding: '0', margin: '0', border: '0', outline: '1.5px solid #8FB0FF', outlineOffset: '4px',
    background: 'transparent', color: item.color, caretColor: item.accent ?? item.color,
    resize: 'none', overflow: 'hidden', whiteSpace: 'pre-wrap', textAlign: item.align ?? 'left',
    font: css.font, fontStretch: css.fontStretch, letterSpacing: css.letterSpacing, lineHeight: css.lineHeight,
    zIndex: '5',
  });
  area.value = item.text ?? '';
  area.spellcheck = false;
  const fit = () => { area.style.height = '0px'; area.style.height = `${area.scrollHeight}px`; };

  let finished = false;
  const finish = () => {
    if (finished) return;
    finished = true;
    area.remove();
    onDone(area.value);
  };
  area.addEventListener('input', () => { fit(); onInput(area.value); });
  area.addEventListener('blur', finish);
  area.addEventListener('keydown', (e) => {
    e.stopPropagation();
    if (e.key === 'Escape' || (e.key === 'Enter' && (e.metaKey || e.ctrlKey))) { e.preventDefault(); area.blur(); }
  });
  area.addEventListener('pointerdown', (e) => e.stopPropagation());
  host.appendChild(area);
  fit();
  area.focus();
  area.setSelectionRange(area.value.length, area.value.length);
  return finish;
}
