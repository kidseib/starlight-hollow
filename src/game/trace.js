/**
 * B-14: draw a capital letter in the air with the reticle.
 *
 * This is the handwriting strand, not another answer pad. A letter is a short
 * ordered run of straight strokes; the child starts at a glowing star, follows
 * the direction of the stroke, and lifts between strokes. The slate teaches the
 * order and direction first with a silent demonstration, then accepts a
 * forgiving freehand tracing. Crossing a wrong way never removes work and never
 * counts as a miss: it only brings the hint back.
 *
 * Rules only: no scene, no DOM, no save, no sound. The slate art lives in
 * `src/world/puzzleArt.js`, the one puzzle definition in `worldPuzzles.js`, and
 * every spoken line is baked by the Kokoro pipeline.
 */

/**
 * Two capitals with an unambiguous, developmentally sensible stroke order:
 * L is "down, then across"; T is "across, then down". Both start at the top or
 * top-left, so a child hears and sees the same top-to-bottom, left-to-right
 * direction every time. Capitals are used because this is the first letter
 * formation family; lowercase joins are a later skill.
 */
export const TRACE_LETTERS = [
  {
    id: 'L',
    name: 'capital L',
    strokes: [
      {
        points: [[-0.5, 0.72], [-0.5, -0.62]],
      },
      {
        points: [[-0.5, -0.62], [0.55, -0.62]],
      },
    ],
    line:
      'Capital L. Start at the glowing star at the top. Straight down, then across to the right.',
    turn:
      'Your turn. Start at the star at the top. Straight down, then across to the right.',
    hint:
      'Start at the glowing star at the top. Draw straight down, then across to the right.',
    success: 'A capital L! Straight down, then across. Beautiful.',
  },
  {
    id: 'T',
    name: 'capital T',
    strokes: [
      {
        points: [[-0.55, 0.64], [0.55, 0.64]],
      },
      {
        points: [[0, 0.64], [0, -0.7]],
      },
    ],
    line:
      'Capital T. Across the top first, then straight down the middle.',
    turn:
      'Your turn. Across the top first, then down the middle.',
    hint:
      'Start at the glowing star at the top left. Across the top first, then straight down the middle.',
    success: 'A capital T! Across the top, then down the middle. You wrote it yourself.',
  },
];

/** Start/finish tolerances are deliberately generous for young hands. */
export const TRACE_START_RADIUS = 0.36;
export const TRACE_PATH_TOLERANCE = 0.21;
export const TRACE_END_RADIUS = 0.34;

const clamp = (value, min, max) => Math.max(min, Math.min(max, value));

function asPoint(point) {
  if (Array.isArray(point)) return { x: Number(point[0]), y: Number(point[1]) };
  return { x: Number(point?.x), y: Number(point?.y) };
}

function usablePoint(point) {
  return Number.isFinite(point.x) && Number.isFinite(point.y);
}

function distance(a, b) {
  return Math.hypot(a.x - b.x, a.y - b.y);
}

/** One letter by index, clamped to a real letter. */
export function traceLetter(index = 0) {
  const i = clamp(Math.trunc(Number(index) || 0), 0, TRACE_LETTERS.length - 1);
  return TRACE_LETTERS[i];
}

/** One letter by its visible capital, or null. */
export function traceLetterById(id) {
  return TRACE_LETTERS.find((letter) => letter.id === id) ?? null;
}

/** The points of one stroke, copied into `{x, y}` objects. */
export function traceStrokePoints(letterOrId, strokeIndex = 0) {
  const letter = typeof letterOrId === 'number'
    ? traceLetter(letterOrId)
    : typeof letterOrId === 'string' ? traceLetterById(letterOrId) : letterOrId;
  const stroke = letter?.strokes?.[strokeIndex];
  return (stroke?.points ?? []).map(asPoint);
}

/** Segment lengths and the cumulative total for one stroke. */
export function traceStrokeGeometry(letterOrId, strokeIndex = 0) {
  const points = traceStrokePoints(letterOrId, strokeIndex);
  const segments = [];
  let total = 0;
  for (let i = 1; i < points.length; i += 1) {
    const a = points[i - 1];
    const b = points[i];
    const length = distance(a, b);
    segments.push({ a, b, length, start: total });
    total += length;
  }
  return { points, segments, total };
}

/** The point at an arc length along a stroke, for resume and demonstration. */
export function tracePointAt(letterOrId, strokeIndex = 0, progress = 0) {
  const { points, segments, total } = traceStrokeGeometry(letterOrId, strokeIndex);
  if (!points.length) return { x: 0, y: 0 };
  const along = clamp(Number(progress) || 0, 0, total);
  if (!segments.length) return points[0];
  for (const segment of segments) {
    if (along <= segment.start + segment.length || segment === segments[segments.length - 1]) {
      const t = segment.length > 0 ? clamp((along - segment.start) / segment.length, 0, 1) : 0;
      return {
        x: segment.a.x + (segment.b.x - segment.a.x) * t,
        y: segment.a.y + (segment.b.y - segment.a.y) * t,
      };
    }
  }
  return points[points.length - 1];
}

/** The start point of the stroke the child is on. */
export function traceStartPoint(letterOrId, strokeIndex = 0) {
  return traceStrokePoints(letterOrId, strokeIndex)[0] ?? { x: 0, y: 0 };
}

/** The end point of the stroke the child is on. */
export function traceEndPoint(letterOrId, strokeIndex = 0) {
  const points = traceStrokePoints(letterOrId, strokeIndex);
  return points[points.length - 1] ?? { x: 0, y: 0 };
}

/** Fresh tracing state for one letter. */
export function createTraceState(letterIndex = 0) {
  const letter = traceLetter(letterIndex);
  return {
    index: TRACE_LETTERS.indexOf(letter),
    letter,
    strokeIndex: 0,
    started: false,
    progress: 0,
    path: [],
    strokeDone: false,
    done: false,
    wrongDirection: false,
    offPath: false,
    status: 'ready',
  };
}

/** The letter-level fraction completed, for a progress ring or tests. */
export function traceProgress(state) {
  if (!state?.letter) return 0;
  if (state.done) return 1;
  const strokes = state.letter.strokes;
  const current = traceStrokeGeometry(state.letter, state.strokeIndex);
  const part = current.total > 0 ? clamp(state.progress / current.total, 0, 1) : 0;
  return clamp((state.strokeIndex + part) / strokes.length, 0, 1);
}

/**
 * The nearest point on the current stroke, with the arc length travelled to
 * that point. Used both to accept strokes and to tell a backwards drag from a
 * child simply wobbling on the line.
 */
export function traceNearest(state, point) {
  const input = asPoint(point);
  if (!usablePoint(input) || !state?.letter) return null;
  const geometry = traceStrokeGeometry(state.letter, state.strokeIndex);
  let best = null;
  for (const segment of geometry.segments) {
    const dx = segment.b.x - segment.a.x;
    const dy = segment.b.y - segment.a.y;
    const len2 = dx * dx + dy * dy;
    const t = len2 > 0
      ? clamp(((input.x - segment.a.x) * dx + (input.y - segment.a.y) * dy) / len2, 0, 1)
      : 0;
    const x = segment.a.x + dx * t;
    const y = segment.a.y + dy * t;
    const dist = Math.hypot(input.x - x, input.y - y);
    if (!best || dist < best.distance) {
      best = {
        distance: dist,
        along: segment.start + segment.length * t,
        t,
        point: { x, y },
        total: geometry.total,
      };
    }
  }
  return best;
}

function startResult(state, extra = {}) {
  state.status = 'tracing';
  return { started: true, progress: traceProgress(state), ...extra };
}

/**
 * Feed one reticle sample. The caller may call this every frame; nothing here
 * advances on a miss, resets progress, or requires a perfect line. A stroke
 * completes when the end is reached, and the letter completes only after the
 * child lifts between its strokes.
 */
export function traceSample(state, point) {
  if (!state?.letter) return { ignored: true };
  if (state.done) return { letterDone: true, progress: 1 };
  if (state.strokeDone) return { strokeDone: true, needsLift: true, progress: traceProgress(state) };

  const input = asPoint(point);
  if (!usablePoint(input)) return { ignored: true, progress: traceProgress(state) };

  const stroke = state.letter.strokes[state.strokeIndex];
  const start = traceStartPoint(state.letter, state.strokeIndex);
  const end = traceEndPoint(state.letter, state.strokeIndex);
  const resume = tracePointAt(state.letter, state.strokeIndex, state.progress);

  if (!state.started) {
    // Re-aiming after a walk-away may resume partway through the current
    // stroke. Check this before the start star: a child who has already earned
    // part of the line must not be mistaken for a child starting over.
    if (state.progress > 0.08 && distance(input, resume) <= TRACE_START_RADIUS) {
      state.started = true;
      state.path.push(input);
      state.wrongDirection = false;
      state.offPath = false;
      return startResult(state, { point: resume, resumed: true });
    }
    if (distance(input, start) <= TRACE_START_RADIUS) {
      state.started = true;
      state.progress = Math.max(state.progress, 0.015);
      state.path = [start, input];
      state.wrongDirection = false;
      state.offPath = false;
      return startResult(state, { point: start });
    }
    // A child who puts the pen down at the end has not done anything wrong;
    // they have shown the direction they are about to follow. The caption and
    // the glowing start star say where to begin, and no progress is lost.
    if (distance(input, end) <= TRACE_END_RADIUS) {
      state.wrongDirection = true;
      state.status = 'wrong-direction';
      return { wrongDirection: true, started: false, progress: traceProgress(state) };
    }
    state.status = 'away';
    return { away: true, progress: traceProgress(state) };
  }

  const near = traceNearest(state, input);
  if (!near) return { ignored: true, progress: traceProgress(state) };

  if (near.distance > TRACE_PATH_TOLERANCE) {
    state.offPath = true;
    state.status = 'off-path';
    return { offPath: true, progress: traceProgress(state) };
  }

  // Moving backwards along the same line is not a miss. It simply does not
  // earn progress; the hint can show the forward direction again.
  if (near.along + 0.08 < state.progress) {
    state.wrongDirection = true;
    state.status = 'wrong-direction';
    return { wrongDirection: true, progress: traceProgress(state) };
  }

  state.offPath = false;
  state.wrongDirection = false;
  state.progress = Math.max(state.progress, near.along);
  state.path.push(input);
  state.status = 'tracing';

  if (state.progress >= near.total - 0.035 && distance(input, end) <= TRACE_END_RADIUS) {
    state.progress = near.total;
    state.strokeDone = true;
    state.status = 'stroke-done';
    return {
      strokeDone: true,
      needsLift: true,
      progress: traceProgress(state),
      strokeIndex: state.strokeIndex,
    };
  }

  return { progress: traceProgress(state), strokeProgress: near.total > 0 ? state.progress / near.total : 1 };
}

/**
 * The child lifted the reticle trigger. A completed stroke advances only now,
 * which makes "lift between strokes" part of the taught order. A partial stroke
 * keeps its progress and can be resumed.
 */
export function traceRelease(state) {
  if (!state?.letter) return { letterDone: false };
  if (state.done) return { letterDone: true };
  if (state.strokeDone) {
    if (state.strokeIndex >= state.letter.strokes.length - 1) {
      state.done = true;
      state.started = false;
      state.status = 'done';
      return { letterDone: true };
    }
    state.strokeIndex += 1;
    state.progress = 0;
    state.started = false;
    state.strokeDone = false;
    state.path = [];
    state.wrongDirection = false;
    state.offPath = false;
    state.status = 'next-stroke';
    return { nextStroke: true, letterDone: false };
  }
  state.started = false;
  state.status = 'paused';
  return { letterDone: false };
}

/** The complete guide for a letter, convenient for art and tests. */
export function traceGuide(letterIndex = 0) {
  const letter = traceLetter(letterIndex);
  return {
    id: letter.id,
    name: letter.name,
    line: letter.line,
    turn: letter.turn,
    hint: letter.hint,
    success: letter.success,
    strokes: letter.strokes.map((stroke, index) => ({
      index,
      points: stroke.points.map(asPoint),
      ...traceStrokeGeometry(letter, index),
    })),
  };
}
