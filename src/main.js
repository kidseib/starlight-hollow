import "@fontsource-variable/fredoka";
import * as THREE from 'three';
import { Capacitor } from '@capacitor/core';
import { Input } from './engine/input.js';
import { GameAudio } from './engine/audio.js';
import { Voice } from './engine/voice.js';
import { writeSave, importSave } from './engine/save.js';
import { HUD } from './ui/hud.js';
import { TouchControls } from './ui/touch.js';
import { TitleDemo, startKey, padStartEdge, padStartHeld } from './ui/titleDemo.js';
import { Game } from './game/game.js';
import { reducedMotion, setReducedMotion } from './engine/motion.js';
import { AdaptiveResolution } from './engine/renderQuality.js';
import { attachLifecycle } from './engine/lifecycle.js';
import './saveCode.css';

// A save code restored from the pause screen is applied before anything reads
// the disk. The reload that follows can flush the old progress on its way out;
// this runs afterwards and wins, so a restore is never a half-restore.
function applyPendingRestore() {
  let code = null;
  try { code = sessionStorage.getItem('starlight-hollow-restore'); } catch { return; }
  if (!code) return;
  try { sessionStorage.removeItem('starlight-hollow-restore'); } catch { /* best effort */ }
  const imported = importSave(code);
  if (imported) writeSave(imported);
}
applyPendingRestore();

const canvas = document.getElementById('game');

const coarsePointer = typeof matchMedia === 'function' && matchMedia('(pointer: coarse)').matches;
const nativeAndroid = Capacitor.isNativePlatform() && Capacitor.getPlatform() === 'android';
const renderer = new THREE.WebGLRenderer({
  canvas,
  // MSAA is expensive on phone GPUs and high-DPI screens hide the jaggies.
  antialias: !coarsePointer,
  powerPreference: 'high-performance',
  alpha: false,
});
renderer.setSize(window.innerWidth, window.innerHeight, false);
renderer.outputColorSpace = THREE.SRGBColorSpace;
renderer.toneMapping = THREE.ACESFilmicToneMapping;
renderer.toneMappingExposure = 1.08;

// Render at a sane resolution and let the governor lower it only when frames
// are actually slow. A 3x phone screen does not need 3x the pixels to look good.
const quality = new AdaptiveResolution(renderer, {
  deviceRatio: window.devicePixelRatio || 1,
  // Reallocating a WebGL drawing buffer can expose the WebView background for
  // one frame on Android. Keep a fixed, affordable buffer while playing.
  maxRatio: nativeAndroid ? 1.25 : 1.75,
  adaptive: !nativeAndroid,
});
const perf = { fps: 0, frameMs: 0, drawCalls: 0, triangles: 0, pixelRatio: quality.pixelRatio, qualitySteps: 0 };

const scene = new THREE.Scene();
const camera = new THREE.PerspectiveCamera(74, window.innerWidth / window.innerHeight, 0.1, 900);
scene.add(camera);

const input = new Input(canvas);
const audio = new GameAudio({ nativeAndroid });
const voice = new Voice();
voice.onSpeechStart = () => audio.setSpeechActive(true);
voice.onSpeechEnd = () => audio.setSpeechActive(false);
const hud = new HUD({ voice, audio });
voice.onUnavailable = () => hud.showHint('Speech is unavailable. Ask a grown-up to install an English voice in Android settings.', 8000);
const game = new Game({ scene, camera, renderer, input, audio, voice, hud });

const touchControls = new TouchControls({ input, coarsePointer });
touchControls.setVisible(false);

input.onDevice = (device) => {
  hud.setDevice(device);
  touchControls.syncForDevice(device);
};
input.onPause = () => {
  // Start is a toggle, like Escape: a pad-only child can always pause and come back.
  if (game.state === 'play') game.pause();
  else if (game.state === 'paused') game.resume();
  else if (game.state === 'shop') game.closeShop();
};
input.onRepeat = () => game.repeatInstruction();
hud.setDevice(input.device);

game.hud.setVisible(false);
hud.setFadeImmediate(false);

const titleScreen = document.getElementById('title-screen');
const playBtn = document.getElementById('play-btn');
const resumeBtn = document.getElementById('resume-btn');
const muteBtn = document.getElementById('mute-btn');
const endingBtn = document.getElementById('ending-btn');

let started = false;

// B-07: the title demonstrates itself. The loop runs silently so a child who
// only watches still sees walk, look and zap; the first touch anywhere lets Pip
// name the three poses, then the rest pose points at the one big button.
const demoStage = document.getElementById('demo-stage');
titleScreen?.classList.toggle('calm', reducedMotion());
const titleDemo = new TitleDemo({ stage: demoStage, voice, calm: reducedMotion() });
titleDemo.start();

function beginPlay() {
  if (started) return;
  started = true;
  audio.init();
  void audio.resume().then(() => audio.ui());
  voice.warmUp();
  titleDemo.stop();
  titleScreen?.classList.add('hidden');
  // The title button is now hidden; leaving focus on it strands keyboard and
  // screen-reader focus behind the game. Return focus to the page before the
  // world takes over.
  playBtn?.blur();
  game.start();
}

playBtn?.addEventListener('click', beginPlay);

// A first gesture unlocks audio (browsers refuse speech before one) and is the
// moment Pip starts talking. It never starts the game by itself.
let titleGreeted = false;
function greetFromTitle() {
  if (started || titleGreeted) return;
  titleGreeted = true;
  audio.init();
  void audio.resume();
  voice.warmUp();
  titleDemo.narrate();
}

// Touch and mouse: a tap anywhere but the Play button is what makes Pip speak.
// Tapping Play itself goes straight in, because that is the whole invitation.
document.addEventListener('pointerdown', (event) => {
  if (event.target?.closest?.('#play-btn')) return;
  greetFromTitle();
}, { passive: true });

let titlePadPrev = false;
function pollTitlePad() {
  if (started) return;
  const pads = typeof navigator.getGamepads === 'function' ? navigator.getGamepads() : null;
  const pad = pads ? Array.from(pads).find((p) => p && p.connected !== false) : null;
  const buttons = pad?.buttons;
  if (padStartEdge(titlePadPrev, buttons)) beginPlay();
  titlePadPrev = padStartHeld(buttons);
}

// B-10 also has to work for a pad-only child. The shelf is DOM, so the browser
// will not move its focus for us: left/right walk the jars, A (or RT) zaps the
// aimed one, and Start closes the market through the existing pause path.
let shopPadPrev = { a: false, left: false, right: false };
let shopPadWasOpen = false;
function pollShopPad() {
  if (game.state !== 'shop') {
    shopPadPrev = { a: false, left: false, right: false };
    shopPadWasOpen = false;
    return;
  }
  const pads = typeof navigator.getGamepads === 'function' ? navigator.getGamepads() : null;
  const pad = pads ? Array.from(pads).find((p) => p && p.connected !== false) : null;
  const buttons = pad?.buttons;
  const axis = pad?.axes?.[0] ?? 0;
  const a = !!(buttons?.[0]?.pressed || buttons?.[7]?.pressed);
  const left = !!(buttons?.[14]?.pressed) || axis < -0.55;
  const right = !!(buttons?.[15]?.pressed) || axis > 0.55;
  // The A press that opened the market must not immediately quote a jar. Seed
  // the edge detector with whatever is held on the first shop frame.
  if (!shopPadWasOpen) {
    shopPadPrev = { a, left, right };
    shopPadWasOpen = true;
    return;
  }
  if (left && !shopPadPrev.left) hud.moveShopFocus(-1);
  if (right && !shopPadPrev.right) hud.moveShopFocus(1);
  if (a && !shopPadPrev.a) hud.zapShopFocus();
  shopPadPrev = { a, left, right };
}

resumeBtn?.addEventListener('click', () => {
  audio.ui();
  // The pause screen is hidden immediately; leaving focus on its button would
  // strand keyboard/switch focus behind the game. Put focus back on the page.
  resumeBtn?.blur();
  game.resume();
});

endingBtn?.addEventListener('click', () => {
  audio.ui();
  game.continueAfterEnding();
});

let muted = false;
function setMuted(next) {
  muted = next;
  audio.setMuted(muted);
  voice.setEnabled(!muted);
  if (muteBtn) muteBtn.textContent = muted ? 'Sound: off' : 'Sound: on';
}
muteBtn?.addEventListener('click', () => {
  audio.ui();
  setMuted(!muted);
});
document.getElementById('sound-test-btn')?.addEventListener('click', () => {
  if (muted) setMuted(false);
  audio.init();
  void audio.resume().then(() => audio.chime(2));
  voice.say('Pip here! I can tell you where to go and what to try next.');
});

const motionBtn = document.getElementById('motion-btn');
function paintMotion() {
  if (motionBtn) motionBtn.textContent = `Calm motion: ${reducedMotion() ? 'on' : 'off'}`;
}
paintMotion();
motionBtn?.addEventListener('click', () => {
  audio.ui();
  setReducedMotion(!reducedMotion());
  paintMotion();
});

const repeatInstruction = () => game.repeatInstruction();
hud.repeatBtn?.addEventListener('click', repeatInstruction);
document.getElementById('goal-speak')?.addEventListener('click', () => game.speakObjective());

// Android can suspend Web Audio on a focus change. A real tap is allowed to
// resume it; this also restores effects after returning from system settings.
document.addEventListener('pointerdown', () => audio.resume(), { passive: true });

window.addEventListener('keydown', (e) => {
  // On the title any movement key or Enter/Space is an invitation to play, and
  // every other key is a first touch that makes Pip speak. Both are forgiving:
  // nothing is required and nothing can be got wrong.
  if (!started) {
    if (startKey(e)) beginPlay();
    else if (!e.repeat) greetFromTitle();
  }
  if (e.code === 'KeyR' && !e.repeat && !e.ctrlKey && !e.metaKey && !e.altKey) {
    repeatInstruction();
  }
  if (e.code === 'Escape') {
    if (game.state === 'play') game.pause();
    else if (game.state === 'paused') game.resume();
    else if (game.state === 'shop') game.closeShop();
  }
  if (e.code === 'KeyM') setMuted(!muted);
});

// Android pauses the whole WebView when the child leaves the app. One owner
// for that transition: pause, flush the save, and restore audio and speech on
// return, so a phone call never costs progress or leaves Pip mute.
attachLifecycle({ doc: document, win: window, game, audio, voice });

// If the browser refuses pointer lock, tell the child how to look around.
canvas.addEventListener('pointerlockerror', () => {
  hud.showHint('Hold the mouse button and drag to look around!', 6000);
});

let viewportWidth = window.innerWidth;
let viewportHeight = window.innerHeight;
let resizeTimer = null;
window.addEventListener('resize', () => {
  clearTimeout(resizeTimer);
  resizeTimer = setTimeout(() => {
    if (window.innerWidth === viewportWidth && window.innerHeight === viewportHeight) return;
    viewportWidth = window.innerWidth;
    viewportHeight = window.innerHeight;
    camera.aspect = viewportWidth / viewportHeight;
    camera.updateProjectionMatrix();
    renderer.setSize(viewportWidth, viewportHeight, false);
  }, nativeAndroid ? 180 : 0);
});

let lastTime = performance.now();
let elapsed = 0;
let perfFrames = 0;
let perfTime = 0;

function loop(now) {
  const raw = Math.max(0.0005, (now - lastTime) / 1000);
  const dt = Math.min(0.05, raw);
  lastTime = now;
  elapsed += dt;
  input.pollGamepad(dt);
  pollTitlePad();
  pollShopPad();
  titleDemo.update(dt);
  game.update(dt, elapsed);
  renderer.render(scene, camera);

  perfFrames++;
  perfTime += Math.min(raw, 0.5);
  if (perfTime >= 0.5) {
    perf.fps = Math.round(perfFrames / perfTime);
    perf.frameMs = +((perfTime * 1000) / perfFrames).toFixed(1);
    perfFrames = 0;
    perfTime = 0;
  }
  perf.drawCalls = renderer.info.render.calls;
  perf.triangles = renderer.info.render.triangles;
  perf.pixelRatio = quality.pixelRatio;
  perf.qualitySteps = quality.steps;
  if (!document.hidden) quality.sample(Math.min(raw, 0.25));

  requestAnimationFrame(loop);
}

requestAnimationFrame(loop);

// Expose for quick console debugging during development.
window.__starlight = { game, scene, camera, renderer, audio, voice, hud, perf, quality };
