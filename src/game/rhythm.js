/**
 * B-13: listen to a rhythm, then copy it on three drums.
 *
 * This is the syllables/listening strand, not another number pad. Pip plays a
 * short pattern; the child answers on a hand drum, a foot drum and a little
 * woodblock. The first rhythm uses three beats; the second uses four and is
 * only offered after the first is copied. Nothing is read: every drum carries a
 * painted hand, boot or tapping finger, and the beat ribbon lights the pattern
 * one tile at a time.
 *
 * Rules only: no scene, no DOM, no save, no sound. The glade art lives in
 * `src/world/puzzleArt.js`, the one world puzzle in `worldPuzzles.js`, and the
 * spoken lines are baked by the Kokoro pipeline.
 */

/** The two call-and-response rhythms, in the order the child hears them. */
export const RHYTHM_ROUNDS = [
  {
    word: 'Starberry',
    parts: 3,
    beats: ['clap', 'clap', 'stomp'],
    line: 'Listen: Starberry. Three parts, three beats. Copy the beats.',
  },
  {
    word: 'Starlight Hollow',
    parts: 4,
    beats: ['stomp', 'clap', 'tap', 'clap'],
    line: 'That was Starberry! Listen: Starlight Hollow. Four parts, four beats. Copy them.',
  },
];

/** The three drums. Positions are island-local, in front of the bandstand. */
export const RHYTHM_PADS = [
  { id: 'clap', beat: 'clap', at: { x: 31.8, z: -12.2 } },
  { id: 'stomp', beat: 'stomp', at: { x: 35.6, z: -11.4 } },
  { id: 'tap', beat: 'tap', at: { x: 39.2, z: -13.2 } },
];

/** The all-rounds sequence, used by the shared progress and narrowing rules. */
export const RHYTHM_SEQUENCE = RHYTHM_ROUNDS.flatMap((round) => round.beats);

/** First flat index of each round. */
export const RHYTHM_STARTS = RHYTHM_ROUNDS.reduce((starts, round, index) => {
  starts.push(index === 0 ? 0 : starts[index - 1] + RHYTHM_ROUNDS[index - 1].beats.length);
  return starts;
}, []);

/** True for one of the three real drums. */
export function rhythmPad(id) {
  return RHYTHM_PADS.find((pad) => pad.id === id) ?? null;
}

/** First flat index of one round. */
export function rhythmRoundStart(index = 0) {
  return RHYTHM_STARTS[Math.max(0, Math.min(RHYTHM_STARTS.length - 1, index))] ?? 0;
}

/** The painted face a drum carries. */
export function rhythmGlyph(beat) {
  return { kind: 'beat', beat: String(beat) };
}

/** Which round a flat progress count is inside. */
export function rhythmRoundIndex(progress = 0) {
  const p = Math.max(0, Math.min(RHYTHM_SEQUENCE.length, Number(progress) || 0));
  for (let i = RHYTHM_STARTS.length - 1; i >= 0; i -= 1) {
    if (p >= RHYTHM_STARTS[i]) return i;
  }
  return 0;
}

/** The current round, its start and how far into its beats the child is. */
export function rhythmRound(progress = 0) {
  const index = rhythmRoundIndex(progress);
  const start = RHYTHM_STARTS[index];
  const round = RHYTHM_ROUNDS[index];
  return {
    index,
    start,
    round,
    beats: round.beats,
    offset: Math.max(0, Math.min(round.beats.length, Number(progress) - start)),
  };
}

/** The beat the child must copy right now, or null when both rounds are done. */
export function rhythmStep(progress = 0) {
  const p = Math.max(0, Math.min(RHYTHM_SEQUENCE.length, Number(progress) || 0));
  return RHYTHM_SEQUENCE[p] ?? null;
}

/** True only when the current round has just been finished. */
export function rhythmRoundComplete(progress = 0) {
  const p = Math.max(0, Number(progress) || 0);
  const starts = RHYTHM_STARTS;
  for (let i = 0; i < RHYTHM_ROUNDS.length; i += 1) {
    const end = starts[i] + RHYTHM_ROUNDS[i].beats.length;
    if (p === end) return i;
  }
  return -1;
}

/** True when every beat of every round has been copied. */
export function rhythmComplete(progress = 0) {
  return Number(progress) >= RHYTHM_SEQUENCE.length;
}

/** The spoken line for a round, always one whole sentence. */
export function rhythmRoundLine(index = 0) {
  return RHYTHM_ROUNDS[Math.max(0, Math.min(RHYTHM_ROUNDS.length - 1, index))]?.line ?? '';
}
