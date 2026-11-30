/**
 * B-17: measure a gap, choose a plank that is the same length.
 *
 * This is the maths family's measure strand, not another number pad. The
 * ravine has two broken spans. Each span carries a row of glowing steps; each
 * loose plank carries the same painted step marks. A child compares the rows,
 * chooses the matching plank, and the bridge itself grows.
 *
 * Rules only: no scene, no DOM, no save, no sound. The bridge art lives in
 * `src/world/puzzleArt.js`, the one puzzle definition in
 * `src/game/worldPuzzles.js`, and every line is baked by the Kokoro pipeline.
 */

import { NUMBER_WORDS } from './numbers.js';

/** The two gaps, in the order the child crosses them. */
export const MEASURE_GAPS = [3, 5];

/** The loose planks on offer. Two are wrong for every gap. */
export const MEASURE_PLANKS = [2, 3, 5];

/** The length the current gap asks for, or null when the bridge is whole. */
export function measureGap(progress = 0) {
  return MEASURE_GAPS[Math.max(0, Math.min(MEASURE_GAPS.length, progress))] ?? null;
}

/** True only when this plank is exactly the gap's length. */
export function plankFits(steps, gap) {
  return Number.isInteger(steps) && Number.isInteger(gap) && steps === gap;
}

/** The spoken length line. It names the comparison, never a digit. */
export function plankLine(steps) {
  const n = Number(steps);
  if (!Number.isInteger(n) || n < 0 || n >= NUMBER_WORDS.length) return '';
  const word = NUMBER_WORDS[n];
  if (n === 2) return `${word[0].toUpperCase()}${word.slice(1)} steps. Too short for this gap.`;
  if (n === 3) return `${word[0].toUpperCase()}${word.slice(1)} steps. This is the near plank.`;
  if (n === 5) return `${word[0].toUpperCase()}${word.slice(1)} steps. This is the far plank.`;
  return `${word[0].toUpperCase()}${word.slice(1)} steps.`;
}

/** The glyph a loose plank carries: its length and painted step marks. */
export function plankGlyph(steps, max = 5) {
  return { kind: 'plank', steps: Number(steps), max: Number(max) };
}
