// B-07: the title screen teaches the controls by showing them.
//
// A child who cannot read should not have to decode a card of key names. Instead
// Pip demonstrates the three things a first minute needs — walk, look, zap — in
// a hands-off loop on the title, and says them out loud the moment the child
// touches anything. One giant Play button is the only thing to press.
//
// The timing is pure data so it can be tested without a browser: the demo poses
// walk, look and zap across three seconds, rests for three, then starts again.

import { lineForId } from '../dialogue.js';

export const DEMO_ACTION_SECONDS = 3;
export const DEMO_REST_SECONDS = 3;
export const DEMO_PERIOD = DEMO_ACTION_SECONDS + DEMO_REST_SECONDS;

/** The poses the stage shows, in order, one second apart. */
export const DEMO_CUES = ['walk', 'look', 'zap'];

/** Where in the three-second demonstration a cue starts. */
export const CUE_AT = { walk: 0, look: 1, zap: 2 };

/** The voice script ids, in the order the guided demonstration speaks them. */
export const DEMO_LINES = ['title-walk', 'title-look', 'title-zap', 'title-play'];

/** Keys that mean "let me play" while the title is up. */
const START_CODES = new Set([
  'Enter', 'NumpadEnter', 'Space',
  'KeyW', 'KeyA', 'KeyS', 'KeyD',
  'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight',
]);

// A few environments (remote control, on-screen keyboards, some accessibility
// tools) send a key but no physical code. Accept those too so the biggest
// button in the game can never fail to answer.
const START_KEYS = new Set([
  'Enter', ' ', 'Spacebar',
  'w', 'a', 's', 'd', 'W', 'A', 'S', 'D',
  'ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight',
]);

/**
 * Which pose is showing at `seconds` into the loop, or null during the rest.
 * Times outside one period wrap, so the loop is seamless and cannot drift.
 */
export function cueAt(seconds) {
  const period = ((Number(seconds) || 0) % DEMO_PERIOD + DEMO_PERIOD) % DEMO_PERIOD;
  if (period >= DEMO_ACTION_SECONDS) return null;
  return DEMO_CUES[Math.floor(period)] ?? null;
}

/** A keydown that should start the game rather than be ignored. */
export function startKey(event) {
  if (!event || event.repeat) return false;
  if (event.ctrlKey || event.metaKey || event.altKey) return false;
  return START_CODES.has(event.code) || START_KEYS.has(event.key);
}

const held = (buttons, index) => {
  const button = buttons?.[index];
  return !!(button && (button.pressed || button.value > 0.35));
};

/** True while a pad is holding A (button 0) or Start (button 9). */
export function padStartHeld(buttons) {
  return held(buttons, 0) || held(buttons, 9);
}

/**
 * A gamepad A or Start that was not held on the previous poll. Takes the
 * previous state so one press can never start twice.
 */
export function padStartEdge(previous, buttons) {
  return padStartHeld(buttons) && !previous;
}

/**
 * The title demonstration. `stage` gets `is-walk`, `is-look` or `is-zap` (or
 * none, for the rest pose); the CSS turns those into poses. `voice` is the same
 * Voice the game uses, so every line is a baked clip and fallback is shared.
 */
export class TitleDemo {
  constructor({ stage = null, voice = null, calm = false } = {}) {
    this.stage = stage;
    this.voice = voice;
    this.calm = !!calm;
    this.time = 0;
    this.cue = null;
    this.narrating = false;
    this.hold = 0;
    this.stopped = true;
    this._timers = [];
    this._activeEl = null;
  }

  start() {
    this.stopped = false;
    this._setCue(null);
  }

  stop() {
    this.stopped = true;
    this.narrating = false;
    this._clearTimers();
    this.cue = null;
    this.stage?.classList?.remove('is-walk', 'is-look', 'is-zap', 'is-point');
  }

  _clearTimers() {
    for (const id of this._timers) clearTimeout(id);
    this._timers = [];
  }

  _later(fn, ms) {
    const id = setTimeout(() => {
      this._timers = this._timers.filter((held) => held !== id);
      fn();
    }, ms);
    this._timers.push(id);
    return id;
  }

  /** Advance the silent, hands-off loop. Called once a frame from the game. */
  update(dt) {
    if (this.stopped || this.narrating) return;
    const step = Math.max(0, dt);
    // Just after the guided tour, stay on the invitation for a moment so the
    // pointer at the Play button is not overwritten by the loop mid-blink.
    if (this.hold > 0) {
      this.hold = Math.max(0, this.hold - step);
      this._setCue(null);
      return;
    }
    this.time = (this.time + step) % DEMO_PERIOD;
    this._setCue(cueAt(this.time));
  }

  _setCue(cue) {
    if (this.stage && cue !== this.cue) {
      this.stage.classList?.remove('is-walk', 'is-look', 'is-zap', 'is-point');
      // The rest pose points at the one thing left to do: the big Play button.
      this.stage.classList?.add(cue ? `is-${cue}` : 'is-point');
      this.cue = cue;
    }
  }

  /**
   * The first touch, tap, key or button: unlock the voice and walk through the
   * same three poses with Pip naming each one, then invite the child to press
   * Play. If speech is unavailable the poses still advance on a floor timer so
   * the demonstration never collapses into a single frame.
   */
  narrate() {
    if (this.stopped || this.narrating || !this.voice) return false;
    this.narrating = true;
    this._clearTimers();
    const lines = DEMO_LINES.map((id) => lineForId(id)?.text).filter(Boolean);
    if (lines.length !== DEMO_LINES.length) { this.narrating = false; return false; }
    let index = 0;
    const step = () => {
      if (this.stopped) return;
      if (index >= lines.length) {
        this.narrating = false;
        this.time = 0;
        this.hold = 4;
        this._setCue(null);
        return;
      }
      const line = lines[index];
      const pose = index < DEMO_CUES.length ? DEMO_CUES[index] : null;
      this._setCue(pose);
      let advanced = false;
      const once = () => {
        if (advanced || this.stopped) return;
        advanced = true;
        this._later(() => { index += 1; step(); }, 60);
      };
      this.voice.say(line, { onEnd: once });
      // A missing audio device finishes "say" immediately, and a dead one
      // never calls back at all. The floor is deliberately far longer than any
      // baked clip so it can never cut a real sentence short; it only rescues
      // the demonstration from an engine that never answers.
      const dwell = 6000;
      this._later(() => {
        if (advanced) return;
        advanced = true;
        index += 1;
        step();
      }, dwell);
    };
    step();
    return true;
  }
}
