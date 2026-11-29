// Undo and redo for a store set: whole-set snapshots. Changes made within
// a moment of each other under the same key (one slider being dragged)
// count as one step.
const LIMIT = 80;
const COALESCE_MS = 600;

export function createHistory() {
  const undo = [];
  const redo = [];
  let lastKey = null;
  let lastAt = 0;
  return {
    /** Call with the set as it was before a change. */
    push(snapshot, key = null) {
      const now = performance.now();
      if (key && key === lastKey && now - lastAt < COALESCE_MS) { lastAt = now; return; }
      lastKey = key;
      lastAt = now;
      undo.push(snapshot);
      if (undo.length > LIMIT) undo.shift();
      redo.length = 0;
    },
    undo(current) { if (!undo.length) return null; redo.push(current); lastKey = null; return undo.pop(); },
    redo(current) { if (!redo.length) return null; undo.push(current); lastKey = null; return redo.pop(); },
    clear() { undo.length = 0; redo.length = 0; lastKey = null; },
    get canUndo() { return undo.length > 0; },
    get canRedo() { return redo.length > 0; },
  };
}
