/**
 * B-15: the Sun Clock in Sunbeam Meadow.
 *
 * This is the time strand, not another answer pad. A carved dial carries three
 * suns — sunrise, midday and sunset — and a long shadow. Pip names one sun at a
 * time; the child holds the golden handle with the existing zap trigger and
 * sweeps the reticle to turn the shadow until it rests on that sun. Nothing is
 * ever lost: a turn that misses only keeps the shadow moving and brings the
 * hint back.
 *
 * Rules only: no scene, no DOM, no save, no sound. The art lives in
 * `src/world/puzzleArt.js`, the one hub puzzle in `worldPuzzles.js`, and every
 * spoken line is baked by the Kokoro pipeline.
 */

export const SUNDIAL_ID = 'meadow-sundial';

/** A clear pocket west of the landing path, facing the child who walks in. */
export const SUNDIAL_AT = { x: -26, z: 32 };
export const SUNDIAL_POCKET = { x: -33, z: 36.7, r: 5.5 };
export const SUNDIAL_FACE_TO = { x: 0, z: 30 };
/** The gate and terrace sit beside the dial, not hidden directly behind it. */
export const SUNDIAL_GATE_SIDE = -4.2;
/** The aim point is the golden knob at the centre of the dial face. */
export const SUNDIAL_CHOICE_AT = { x: -26, z: 31.1 };

/** The shadow can travel a little past the outer suns without leaving the dial. */
export const SUNDIAL_LIMIT = 1.28;
/** A forgiving seat: about twelve degrees either side of the carved sun. */
export const SUNDIAL_TOLERANCE = 0.22;
/** The child only has to hold the shadow still for a moment; no precise release. */
export const SUNDIAL_DWELL = 0.52;

/**
 * The three suns, in the order they happen in a day. Angle 0 is the top of the
 * dial; negative is left and positive is right. The shadow is a pointer, so
 * these are also the angles the child is asked to find.
 */
export const SUNDIAL_ROUNDS = [
  {
    id: 'sunrise',
    name: 'sunrise',
    angle: -0.86,
    colour: 0xffc46b,
    line: 'Sunrise. The sun is low and the world is waking up. Turn the shadow to the sunrise sun.',
    hint: 'Turn the shadow to the sun low on the left. That is sunrise.',
    success: 'Sunrise! The shadow found the low morning sun.',
  },
  {
    id: 'midday',
    name: 'midday',
    angle: 0,
    colour: 0xffe08a,
    line: 'Midday. The sun is high overhead. Turn the shadow to the midday sun.',
    hint: 'Turn the shadow straight up to the sun at the top. That is midday.',
    success: 'Midday! The shadow found the sun high in the sky.',
  },
  {
    id: 'sunset',
    name: 'sunset',
    angle: 0.86,
    colour: 0xff9a76,
    line: 'Sunset. The sun is low and the sky is turning gold. Turn the shadow to the sunset sun.',
    hint: 'Turn the shadow to the sun low on the right. That is sunset.',
    success: 'Sunset! The shadow found the sun sinking behind the hills.',
  },
];

export const SUNDIAL_MARKS = SUNDIAL_ROUNDS.map((round) => ({
  id: round.id,
  angle: round.angle,
  colour: round.colour,
}));

const clamp = (value, min, max) => Math.max(min, Math.min(max, value));

/** One round, clamped so a stale progress value never reads past the end. */
export function sundialRound(progress = 0) {
  return SUNDIAL_ROUNDS[Math.max(0, Math.min(SUNDIAL_ROUNDS.length - 1, Math.trunc(Number(progress) || 0)))];
}

/** The target angle for a round index. */
export function sundialTarget(progress = 0) {
  return sundialRound(progress).angle;
}

/** The next unfinished round, or null when every sun has been found. */
export function sundialNextRound(progress = 0) {
  return SUNDIAL_ROUNDS[Math.trunc(Number(progress) || 0)] ?? null;
}

/** True only after all three suns have been seated. */
export function sundialComplete(progress = 0) {
  return Number(progress) >= SUNDIAL_ROUNDS.length;
}

/** The shadow angle from a point in the dial's normalized face space. */
export function shadowAngleFromPoint(point) {
  if (!point || !Number.isFinite(Number(point.x)) || !Number.isFinite(Number(point.y))) return null;
  const x = Number(point.x);
  const y = Number(point.y);
  if (Math.hypot(x, y) < 0.08) return null;
  return clamp(Math.atan2(x, y), -SUNDIAL_LIMIT, SUNDIAL_LIMIT);
}

/** The end of the shadow at a given angle, in face coordinates. */
export function shadowPoint(angle, radius = 1) {
  const a = clamp(Number(angle) || 0, -SUNDIAL_LIMIT, SUNDIAL_LIMIT);
  return { x: Math.sin(a) * radius, y: Math.cos(a) * radius };
}

/** The nearest round a shadow is pointing at, for the gentle visual guide. */
export function sundialNearest(angle) {
  const a = Number(angle) || 0;
  let best = SUNDIAL_ROUNDS[0];
  let distance = Infinity;
  for (const round of SUNDIAL_ROUNDS) {
    const d = Math.abs(a - round.angle);
    if (d < distance) {
      distance = d;
      best = round;
    }
  }
  return best;
}

/** True when the shadow is close enough to the named sun to settle. */
export function sundialSeat(angle, roundOrAngle = 0, tolerance = SUNDIAL_TOLERANCE) {
  const target = typeof roundOrAngle === 'object' ? roundOrAngle?.angle : roundOrAngle;
  if (!Number.isFinite(Number(angle)) || !Number.isFinite(Number(target))) return false;
  return Math.abs(Number(angle) - Number(target)) <= tolerance;
}

/** A short, exact sentence for the current round, used by tests and art. */
export function sundialLine(progress = 0) {
  return sundialRound(progress).line;
}

/** A whole-sentence reminder, never a stitched direction fragment. */
export function sundialHint(progress = 0) {
  return sundialRound(progress).hint;
}

/** The world-changing line after the final sun is seated. */
export function sundialSuccess() {
  return 'You set the whole day! The sun gate is opening. A sunlit terrace is waiting.';
}

/** The replay invitation; the gate stays open and no reward is paid twice. */
export function sundialReplayLine() {
  return 'The Sun Clock is ready again. Sunrise, midday, sunset: turn the shadow to each sun.';
}

export function sundialReplaySuccess() {
  return 'The whole day again! The Sun Clock is smiling.';
}

/** The terrace's one discovery: the stone the three suns left behind. */
export function sunstoneDiscovery() {
  return 'The Sunstone! It is warm from a whole day of sunshine, and it remembers every sunrise.';
}
