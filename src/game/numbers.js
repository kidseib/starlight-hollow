/**
 * Numbers, spoken and counted.
 *
 * B-12 in the backlog asks for a number-crossing family: the counting
 * counterpart of the Sound Arch. A child stands at a sleeping brook, hears
 * "one, two, three, four, five", and zaps the number stones in counting order.
 * Each correct stone raises a real stepping stone out of the water, so the way
 * across is built by counting rather than by guessing.
 *
 * Rules only — no scene, no DOM, no save, no sound. The crossing art lives in
 * `src/world/puzzleArt.js` (the count-crossing mechanism gains a progressive
 * rise), the wiring in `src/game/game.js`, and the number words are baked like
 * every other spoken line by `scripts/voice-script.mjs`.
 *
 * The words are baked, never synthesised at play time: "seven" must sound like
 * seven on a phone with no voice installed, and it must be the same seven every
 * time so counting stays consistent.
 */

/** Number words for the counts a five-to-seven-year-old meets here. */
export const NUMBER_WORDS = [
  'zero', 'one', 'two', 'three', 'four', 'five', 'six', 'seven', 'eight', 'nine',
  'ten', 'eleven', 'twelve', 'thirteen', 'fourteen', 'fifteen',
  'sixteen', 'seventeen', 'eighteen', 'nineteen', 'twenty',
];

/** The highest number baked into a clip. Keep in step with the bake. */
export const HIGHEST_BAKED = NUMBER_WORDS.length - 1;

/**
 * The spoken form of a count, or null when there is no such number. Ids are
 * strings because every puzzle choice id is a string.
 */
export function countWord(id) {
  // "" would coerce to 0; a blank is not the number zero.
  if (typeof id !== 'string' || id.trim() === '') return null;
  const n = Number(id);
  if (!Number.isInteger(n) || n < 0 || n > HIGHEST_BAKED) return null;
  return NUMBER_WORDS[n];
}

/** Counting order for a crossing of `length` steps: "1"…"5". */
export function countingOrder(length = 5) {
  return Array.from({ length: Math.max(0, length) }, (_, i) => String(i + 1));
}

/**
 * A run of counting steps that starts higher up: the teens from sixteen.
 * `countingRange(16, 5)` is "16"…"20". Used by the second crossing, where the
 * child has already counted one to five and now counts the teens to twenty.
 */
export function countingRange(start = 1, length = 5) {
  const first = Math.max(0, Math.floor(start));
  return Array.from({ length: Math.max(0, length) }, (_, i) => String(first + i));
}

/** The counting steps that take a child from sixteen to twenty. */
export const TEENS_TO_TWENTY = countingRange(16, 5);

/** The stone face for a number. */
export function numberGlyph(id) {
  return { kind: 'number', text: String(id) };
}

/**
 * A number that is not in the crossing, offered as the one wrong stone, so the
 * choice can never be right by accident.
 */
export function distractorNumber(sequence = []) {
  const used = new Set(sequence);
  for (let n = sequence.length + 1; n <= Math.max(sequence.length + 1, HIGHEST_BAKED); n += 1) {
    if (!used.has(String(n))) return String(n);
  }
  return String(Math.max(1, sequence.length + 1));
}

/** The next number the crossing is asking for, or null when it is complete. */
export function crossingStep(sequence, progress = 0) {
  return sequence[Math.max(0, progress)] ?? null;
}

export function crossingIsNext(sequence, progress, id) {
  return crossingStep(sequence, progress) === id;
}

export function crossingComplete(sequence, progress = 0) {
  return sequence.length > 0 && progress >= sequence.length;
}

/**
 * Whether a number really is the next one in counting order. This is what makes
 * the gate honest: a child can only raise the next stone, never skip ahead.
 */
export function isNextCount(sequence, progress, id) {
  const next = crossingStep(sequence, progress);
  return next !== null && String(id) === String(next);
}

/** The even numbers a child skip-counts in the falls: 2, 4, 6, 8, 10. */
export const SKIP_BY_TWOS = ['2', '4', '6', '8', '10'];

/** Skip-counting steps: `count` numbers, each `step` beyond the last. */
export function skipOrder(step = 2, count = 5) {
  return Array.from({ length: Math.max(0, count) }, (_, i) => String((i + 1) * step));
}

/** The next number a skip-counting station waits for, or null when done. */
export function skipStep(sequence, progress = 0) {
  return sequence[Math.max(0, progress)] ?? null;
}

export function skipIsNext(sequence, progress, id) {
  return skipStep(sequence, progress) === id;
}

export function skipComplete(sequence, progress = 0) {
  return sequence.length > 0 && progress >= sequence.length;
}

/**
 * A number that is not a step of this sequence. For a multiples-of-two walk it
 * is always odd, so a distractor can never look like a valid next step.
 */
export function skipDistractor(sequence) {
  const used = new Set(sequence);
  for (let n = 1; n <= HIGHEST_BAKED; n += 2) {
    if (!used.has(String(n))) return String(n);
  }
  return '1';
}

/** The groups a child counts on the ferry: five, ten, fifteen. */
export const GROUP_OF_FIVE = ['5', '10', '15'];

/** Group-counting steps: `count` multiples of `step`. */
export function groupOrder(count = 3, step = 5) {
  return Array.from({ length: Math.max(0, count) }, (_, i) => String((i + 1) * step));
}

export function groupStep(sequence, progress = 0) {
  return sequence[Math.max(0, progress)] ?? null;
}

export function groupIsNext(sequence, progress, id) {
  return groupStep(sequence, progress) === id;
}

export function groupComplete(sequence, progress = 0) {
  return sequence.length > 0 && progress >= sequence.length;
}

/**
 * A number that is not a group of five. Counting in fives is the whole lesson,
 * so the single distractor is never a multiple of five.
 */
export function groupDistractor(sequence) {
  const used = new Set(sequence);
  for (let n = 5; n <= HIGHEST_BAKED; n += 1) {
    if (n % 5 !== 0 && !used.has(String(n))) return String(n);
  }
  return '6';
}
