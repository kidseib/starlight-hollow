import * as THREE from 'three';
import { paintAnimal, hasAnimalPicture } from './animalArt.js';
import { paintIcon, hasIconPicture } from './iconArt.js';

const FONT = "'Fredoka Variable', 'Baloo 2', 'Trebuchet MS', system-ui, sans-serif";
const INK = '#26314f';
const CREAM = '#fffaf0';

let glowTex = null;
export function glowTexture() {
  if (glowTex) return glowTex;
  const size = 128;
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = size;
  const ctx = canvas.getContext('2d');
  const g = ctx.createRadialGradient(size / 2, size / 2, 0, size / 2, size / 2, size / 2);
  g.addColorStop(0, 'rgba(255,255,255,1)');
  g.addColorStop(0.28, 'rgba(255,255,255,0.72)');
  g.addColorStop(0.62, 'rgba(255,255,255,0.18)');
  g.addColorStop(1, 'rgba(255,255,255,0)');
  ctx.fillStyle = g;
  ctx.fillRect(0, 0, size, size);
  glowTex = new THREE.CanvasTexture(canvas);
  glowTex.colorSpace = THREE.SRGBColorSpace;
  return glowTex;
}

export function makeSprite(color, scale = 1, opacity = 1) {
  const mat = new THREE.SpriteMaterial({
    map: glowTexture(),
    color,
    transparent: true,
    opacity,
    depthWrite: false,
    blending: THREE.AdditiveBlending,
  });
  const sprite = new THREE.Sprite(mat);
  sprite.scale.setScalar(scale);
  return sprite;
}

function roundRect(ctx, x, y, w, h, r) {
  ctx.beginPath();
  ctx.moveTo(x + r, y);
  ctx.arcTo(x + w, y, x + w, y + h, r);
  ctx.arcTo(x + w, y + h, x, y + h, r);
  ctx.arcTo(x, y + h, x, y, r);
  ctx.arcTo(x, y, x + w, y, r);
  ctx.closePath();
}

function drawText(ctx, text, size, fill = CREAM, stroke = INK, strokeWidth = 16, y = 128) {
  ctx.font = `700 ${size}px ${FONT}`;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.lineJoin = 'round';
  ctx.lineWidth = strokeWidth;
  ctx.strokeStyle = stroke;
  ctx.shadowColor = 'rgba(20,26,48,0.45)';
  ctx.shadowBlur = 14;
  ctx.strokeText(text, 128, y);
  ctx.shadowBlur = 0;
  ctx.fillStyle = fill;
  ctx.fillText(text, 128, y);
}

function drawShape(ctx, shape, color, cx = 128, cy = 128, r = 78) {
  ctx.save();
  ctx.beginPath();
  if (shape === 'circle') {
    ctx.arc(cx, cy, r * 0.92, 0, Math.PI * 2);
  } else if (shape === 'square') {
    ctx.rect(cx - r * 0.82, cy - r * 0.82, r * 1.64, r * 1.64);
  } else if (shape === 'triangle') {
    ctx.moveTo(cx, cy - r);
    ctx.lineTo(cx + r * 0.92, cy + r * 0.72);
    ctx.lineTo(cx - r * 0.92, cy + r * 0.72);
    ctx.closePath();
  } else if (shape === 'star') {
    const spikes = 5;
    for (let i = 0; i < spikes * 2; i++) {
      const rad = i % 2 === 0 ? r : r * 0.46;
      const a = (i / (spikes * 2)) * Math.PI * 2 - Math.PI / 2;
      const x = cx + Math.cos(a) * rad;
      const y = cy + Math.sin(a) * rad;
      if (i === 0) ctx.moveTo(x, y);
      else ctx.lineTo(x, y);
    }
    ctx.closePath();
  } else if (shape === 'heart') {
    ctx.moveTo(cx, cy + r * 0.72);
    ctx.bezierCurveTo(cx - r * 1.3, cy - r * 0.1, cx - r * 0.5, cy - r * 1.05, cx, cy - r * 0.42);
    ctx.bezierCurveTo(cx + r * 0.5, cy - r * 1.05, cx + r * 1.3, cy - r * 0.1, cx, cy + r * 0.72);
    ctx.closePath();
  } else {
    ctx.arc(cx, cy, r * 0.9, 0, Math.PI * 2);
  }
  ctx.lineJoin = 'round';
  ctx.lineWidth = 14;
  ctx.strokeStyle = INK;
  ctx.shadowColor = 'rgba(20,26,48,0.4)';
  ctx.shadowBlur = 16;
  ctx.stroke();
  ctx.shadowBlur = 0;
  ctx.fillStyle = color;
  ctx.fill();
  // glossy highlight
  ctx.globalAlpha = 0.35;
  ctx.fillStyle = '#ffffff';
  ctx.beginPath();
  ctx.ellipse(cx - r * 0.28, cy - r * 0.34, r * 0.24, r * 0.15, -0.5, 0, Math.PI * 2);
  ctx.fill();
  ctx.globalAlpha = 1;
  ctx.restore();
}

function drawDots(ctx, count, compact = false) {
  const n = Math.max(1, Math.min(12, count));
  if (compact) {
    // A quiet counting aid under a big numeral.
    const radius = 11;
    const gap = 28;
    const y = 212;
    for (let i = 0; i < n; i++) {
      const x = 128 + (i - (n - 1) / 2) * gap;
      ctx.beginPath();
      ctx.arc(x, y, radius, 0, Math.PI * 2);
      ctx.fillStyle = '#8fd6ff';
      ctx.fill();
      ctx.lineWidth = 4;
      ctx.strokeStyle = INK;
      ctx.stroke();
    }
    return;
  }
  const perRow = n <= 4 ? n : n <= 8 ? 4 : 4;
  const rows = Math.ceil(n / perRow);
  const radius = n <= 6 ? 23 : 19;
  const gap = radius * 2 + 10;
  let left = n;
  for (let row = 0; row < rows; row++) {
    const inRow = Math.min(perRow, left);
    left -= inRow;
    const y = 128 + (row - (rows - 1) / 2) * gap;
    for (let i = 0; i < inRow; i++) {
      const x = 128 + (i - (inRow - 1) / 2) * gap;
      ctx.beginPath();
      ctx.arc(x, y, radius, 0, Math.PI * 2);
      ctx.fillStyle = '#6fc3ff';
      ctx.fill();
      ctx.lineWidth = 6;
      ctx.strokeStyle = INK;
      ctx.stroke();
      ctx.beginPath();
      ctx.arc(x - radius * 0.3, y - radius * 0.34, radius * 0.3, 0, Math.PI * 2);
      ctx.fillStyle = 'rgba(255,255,255,0.85)';
      ctx.fill();
    }
  }
}

/** A warm round picture plate behind a group of emoji. */
function drawBondFrame(ctx, spec) {
  // A twenty frame: ten beads in each row. The lit beads are the number the
  // child already has, so the empty beads are the bond they are working out.
  drawPlate(ctx);
  const total = Math.max(2, Math.min(20, Math.trunc(spec.total ?? 20)));
  const have = Math.max(0, Math.min(total, Math.trunc(spec.have ?? 0)));
  const perRow = Math.ceil(total / 2);
  const r = 10;
  const gap = 22;
  for (let i = 0; i < total; i += 1) {
    const row = Math.floor(i / perRow);
    const col = i % perRow;
    const cols = row === 0 ? perRow : total - perRow;
    const x = 128 + (col - (cols - 1) / 2) * gap;
    const y = 96 + row * 64;
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fillStyle = i < have ? '#ffd45e' : '#fffaf0';
    ctx.fill();
    ctx.lineWidth = 4;
    ctx.strokeStyle = i < have ? '#b8792a' : 'rgba(38,49,79,0.45)';
    ctx.stroke();
    if (i < have) {
      ctx.beginPath();
      ctx.arc(x - 2, y - 2, 3, 0, Math.PI * 2);
      ctx.fillStyle = '#fff6d8';
      ctx.fill();
    }
  }
}

function drawPlaceBundle(ctx, spec) {
  // One tight bundle of ten pebbles, then the loose ones beside it. The bundle
  // is tied with a dark band so it reads as a ten, not as more loose pebbles.
  drawPlate(ctx);
  const tens = Math.max(0, Math.min(3, Math.trunc(spec.tens ?? 0)));
  const ones = Math.max(0, Math.min(9, Math.trunc(spec.ones ?? 0)));
  const pebble = (x, y, r = 8) => {
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fillStyle = '#9fe6ff';
    ctx.fill();
    ctx.lineWidth = 3.5;
    ctx.strokeStyle = INK;
    ctx.stroke();
  };
  const bundleX = 80;
  const bundleY = 128;
  for (let i = 0; i < 10; i += 1) {
    pebble(bundleX + (i % 2 === 0 ? -13 : 13), bundleY - 36 + Math.floor(i / 2) * 9, 8);
  }
  ctx.beginPath();
  ctx.roundedRect?.(bundleX - 28, bundleY - 48, 56, 84, 14);
  if (!ctx.roundedRect) ctx.rect(bundleX - 28, bundleY - 48, 56, 84);
  ctx.lineWidth = 5;
  ctx.strokeStyle = '#7a5a9a';
  ctx.stroke();
  // One dark twine band around the middle of the bundle.
  ctx.beginPath();
  ctx.moveTo(bundleX - 29, bundleY);
  ctx.lineTo(bundleX + 29, bundleY);
  ctx.lineWidth = 7;
  ctx.strokeStyle = '#5b4a6e';
  ctx.stroke();
  for (let i = 0; i < ones; i += 1) {
    pebble(165 + (i % 3) * 24, 146 + Math.floor(i / 3) * 22, 9);
  }
  void tens;
}

function drawPlate(ctx) {
  const plate = ctx.createRadialGradient(112, 100, 12, 128, 128, 118);
  plate.addColorStop(0, '#fffdf6');
  plate.addColorStop(1, '#ffe9c4');
  ctx.beginPath();
  ctx.arc(128, 128, 112, 0, Math.PI * 2);
  ctx.fillStyle = plate;
  ctx.fill();
  ctx.lineWidth = 7;
  ctx.strokeStyle = 'rgba(38,49,79,0.55)';
  ctx.stroke();
}

function drawEmoji(ctx, text, x, y, size) {
  ctx.font = `${size}px ${FONT}`;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.shadowColor = 'rgba(20,26,48,0.28)';
  ctx.shadowBlur = 10;
  ctx.fillText(text, x, y);
  ctx.shadowBlur = 0;
}

/**
 * A big plus or minus, drawn as a shape so it stays crisp and unambiguous at
 * distance (text dashes shrink into nothing on a sign).
 */
function drawOperator(ctx, kind, x, y, size) {
  const h = size / 2;
  const t = size * 0.23;
  ctx.save();
  ctx.translate(x, y);
  ctx.beginPath();
  if (kind === '+') {
    ctx.moveTo(-t, -h);
    ctx.lineTo(t, -h);
    ctx.lineTo(t, -t);
    ctx.lineTo(h, -t);
    ctx.lineTo(h, t);
    ctx.lineTo(t, t);
    ctx.lineTo(t, h);
    ctx.lineTo(-t, h);
    ctx.lineTo(-t, t);
    ctx.lineTo(-h, t);
    ctx.lineTo(-h, -t);
    ctx.lineTo(-t, -t);
    ctx.closePath();
  } else {
    const r = t;
    const w = h;
    ctx.moveTo(-w + r, -r);
    ctx.lineTo(w - r, -r);
    ctx.quadraticCurveTo(w, -r, w, 0);
    ctx.quadraticCurveTo(w, r, w - r, r);
    ctx.lineTo(-w + r, r);
    ctx.quadraticCurveTo(-w, r, -w, 0);
    ctx.quadraticCurveTo(-w, -r, -w + r, -r);
    ctx.closePath();
  }
  ctx.lineJoin = 'round';
  ctx.lineWidth = 7;
  ctx.strokeStyle = '#fff8ea';
  ctx.fillStyle = INK;
  ctx.shadowColor = 'rgba(20,26,48,0.35)';
  ctx.shadowBlur = 8;
  ctx.stroke();
  ctx.shadowBlur = 0;
  ctx.fill();
  ctx.restore();
}

/**
 * Paint one named picture: an animal friend or one of the small icons (moon,
 * sock, berry...). Every picture pad goes through here so no pad depends on the
 * platform emoji font.
 */
function paintPicture(ctx, name, size, cx, cy) {
  if (hasAnimalPicture(name)) paintAnimal(ctx, name, size, cx, cy);
  else if (hasIconPicture(name)) paintIcon(ctx, name, size, cx, cy);
  else paintAnimal(ctx, name, size, cx, cy);
}

/**
 * A pair of little painted footprints, used on B-17's planks. Length is shown
 * by how many of these a plank carries, not by a numeral: a five-step gap and a
 * five-step plank are the same picture.
 */
function drawStepMark(ctx, x, y, size = 13) {
  ctx.save();
  ctx.translate(x, y);
  ctx.fillStyle = '#fff8e4';
  ctx.strokeStyle = 'rgba(38,49,79,0.55)';
  ctx.lineWidth = 2;
  ctx.beginPath();
  ctx.ellipse(-size * 0.22, size * 0.16, size * 0.32, size * 0.45, -0.18, 0, Math.PI * 2);
  ctx.fill();
  ctx.stroke();
  ctx.beginPath();
  ctx.ellipse(size * 0.24, -size * 0.18, size * 0.3, size * 0.36, 0.16, 0, Math.PI * 2);
  ctx.fill();
  ctx.stroke();
  ctx.restore();
}

/** A loose plank with a countable row of painted steps. */
function drawPlank(ctx, spec) {
  const steps = Math.max(1, Math.min(9, Number(spec.steps) || 1));
  const max = Math.max(steps, Number(spec.max) || 5);
  // The board grows with its length, so a two-step plank is visibly shorter
  // than a five-step plank even before a child counts the marks on it.
  const width = 72 + (steps / max) * 144;
  const height = 68;
  const left = 128 - width / 2;
  const top = 128 - height / 2;
  ctx.save();
  ctx.shadowColor = 'rgba(20,26,48,0.35)';
  ctx.shadowBlur = 8;
  ctx.fillStyle = '#b97a43';
  roundRect(ctx, left, top, width, height, 14);
  ctx.fill();
  ctx.shadowBlur = 0;
  ctx.lineWidth = 5;
  ctx.strokeStyle = '#5a3a21';
  ctx.stroke();
  // A darker underside edge and a few grain strokes make it read as wood.
  ctx.beginPath();
  ctx.moveTo(left + 10, top + height - 8);
  ctx.lineTo(left + width - 10, top + height - 8);
  ctx.strokeStyle = 'rgba(72,42,22,0.5)';
  ctx.lineWidth = 3;
  ctx.stroke();
  for (let i = 1; i < 4; i++) {
    const y = top + (height / 4) * i;
    ctx.beginPath();
    ctx.moveTo(left + 14, y);
    ctx.bezierCurveTo(left + width * 0.35, y - 5, left + width * 0.65, y + 5, left + width - 14, y);
    ctx.strokeStyle = 'rgba(92,51,22,0.22)';
    ctx.lineWidth = 2;
    ctx.stroke();
  }
  const gap = width / (steps + 1);
  for (let i = 0; i < steps; i++) {
    drawStepMark(ctx, left + gap * (i + 1), 128, Math.min(15, gap * 0.24));
  }
  // End bands read as the cut ends of the board.
  ctx.fillStyle = 'rgba(93,56,30,0.55)';
  ctx.fillRect(left + 5, top + 7, 5, height - 14);
  ctx.fillRect(left + width - 10, top + 7, 5, height - 14);
  ctx.restore();
}

/**
 * B-13: the three painted drum faces. A hand means clap, a boot means stomp and
 * a mallet on a woodblock means tap. They are drawn by the game's brush, not a
 * platform emoji font, so the same three instruments read on every build.
 */
function drawBeat(ctx, beat) {
  ctx.save();
  ctx.translate(128, 128);
  ctx.lineJoin = 'round';
  ctx.lineCap = 'round';
  ctx.shadowColor = 'rgba(20,26,48,0.35)';
  ctx.shadowBlur = 10;

  const spark = (x, y, len, angle) => {
    ctx.save();
    ctx.translate(x, y);
    ctx.rotate(angle);
    ctx.beginPath();
    ctx.moveTo(0, 0);
    ctx.lineTo(len, 0);
    ctx.strokeStyle = '#ffe08a';
    ctx.lineWidth = 7;
    ctx.stroke();
    ctx.restore();
  };

  if (beat === 'clap') {
    // Two mitts meeting in the middle, with a little burst of sound.
    for (const side of [-1, 1]) {
      ctx.save();
      ctx.translate(side * 30, 4);
      ctx.rotate(side * -0.34);
      ctx.beginPath();
      roundRect(ctx, -20, -30, 40, 66, 17);
      ctx.fillStyle = '#ffd08a';
      ctx.fill();
      ctx.strokeStyle = INK;
      ctx.lineWidth = 7;
      ctx.stroke();
      // Four little finger bumps along the top edge.
      for (let i = 0; i < 4; i += 1) {
        ctx.beginPath();
        ctx.arc(-14 + i * 9.4, -30, 6, Math.PI, Math.PI * 2);
        ctx.fillStyle = '#ffd08a';
        ctx.fill();
        ctx.strokeStyle = INK;
        ctx.lineWidth = 3.5;
        ctx.stroke();
      }
      ctx.beginPath();
      ctx.ellipse(side * 18, 26, 13, 8, 0, 0, Math.PI * 2);
      ctx.fillStyle = '#ffd08a';
      ctx.fill();
      ctx.strokeStyle = INK;
      ctx.lineWidth = 4;
      ctx.stroke();
      ctx.restore();
    }
    for (const [x, y, len, a] of [[0, -66, 20, -1.1], [52, -52, 16, -0.5], [-52, -52, 16, 3.64]]) {
      spark(x, y, len, a);
    }
    ctx.beginPath();
    ctx.arc(0, 3, 7, 0, Math.PI * 2);
    ctx.fillStyle = '#fff6d8';
    ctx.fill();
  } else if (beat === 'stomp') {
    // A chunky boot print: toe, sole and heel, landing with impact lines.
    ctx.save();
    ctx.rotate(-0.2);
    ctx.beginPath();
    ctx.moveTo(-28, -45);
    ctx.quadraticCurveTo(-14, -62, 2, -52);
    ctx.quadraticCurveTo(16, -46, 14, -18);
    ctx.lineTo(42, 18);
    ctx.quadraticCurveTo(52, 38, 34, 50);
    ctx.quadraticCurveTo(10, 60, -8, 42);
    ctx.lineTo(-34, 8);
    ctx.quadraticCurveTo(-44, -10, -38, -28);
    ctx.closePath();
    ctx.fillStyle = '#f7a05f';
    ctx.fill();
    ctx.strokeStyle = INK;
    ctx.lineWidth = 8;
    ctx.stroke();
    // Sole tread: three little cream bars, so it reads as a boot at a glance.
    for (let i = 0; i < 3; i += 1) {
      ctx.beginPath();
      roundRect(ctx, -22 + i * 14, 22, 9, 16, 4);
      ctx.fillStyle = '#fff3d1';
      ctx.fill();
    }
    ctx.restore();
    for (const [x, y, len, a] of [[-68, -58, 22, -1.4], [70, -58, 22, -1.7], [-74, 42, 18, 3.4]]) {
      spark(x, y, len, a);
    }
  } else {
    // A little wooden block and its mallet: tap-tap.
    ctx.beginPath();
    roundRect(ctx, -65, 8, 108, 62, 12);
    ctx.fillStyle = '#c47a43';
    ctx.fill();
    ctx.strokeStyle = INK;
    ctx.lineWidth = 8;
    ctx.stroke();
    ctx.beginPath();
    roundRect(ctx, -50, 28, 78, 10, 5);
    ctx.fillStyle = '#6f4324';
    ctx.fill();
    // Mallet crossing the block.
    ctx.save();
    ctx.translate(26, -30);
    ctx.rotate(0.55);
    ctx.beginPath();
    roundRect(ctx, -8, -52, 14, 92, 7);
    ctx.fillStyle = '#ffe1a4';
    ctx.fill();
    ctx.strokeStyle = INK;
    ctx.lineWidth = 5;
    ctx.stroke();
    ctx.beginPath();
    ctx.arc(0, -54, 17, 0, Math.PI * 2);
    ctx.fillStyle = '#9ce8d4';
    ctx.fill();
    ctx.strokeStyle = INK;
    ctx.lineWidth = 6;
    ctx.stroke();
    ctx.restore();
    for (const [x, y, len, a] of [[-52, -58, 20, -1.0], [-72, -34, 15, 3.3]]) {
      spark(x, y, len, a);
    }
  }
  ctx.restore();
}

/** One horizontal line of pictures, centred on cx. */
function drawRow(ctx, picture, count, cx, cy, size, gap) {
  const n = Math.max(1, Math.min(6, count));
  const total = n * size + (n - 1) * gap;
  for (let i = 0; i < n; i++) {
    paintPicture(ctx, picture, size, cx - total / 2 + size / 2 + i * (size + gap), cy);
  }
}

/** A vertical stack of pictures, centred on cy. */
function drawColumn(ctx, picture, count, cx, cy, size, maxSize) {
  const n = Math.max(1, Math.min(5, count));
  const s = Math.min(maxSize, size * (n <= 2 ? 1 : n === 3 ? 0.82 : 0.7));
  const gap = 4;
  const total = n * s + (n - 1) * gap;
  for (let i = 0; i < n; i++) {
    paintPicture(ctx, picture, s, cx, cy - total / 2 + s / 2 + i * (s + gap));
  }
}

/** A tidy grid of painted pictures inside a box, used for counting groups. */
function drawGrid(ctx, picture, count, box) {
  const n = Math.max(1, Math.min(9, count));
  const cols = Math.min(3, n);
  const rows = Math.ceil(n / cols);
  const cellW = box.w / cols;
  const cellH = box.h / rows;
  const size = Math.min(cellW, cellH) * 0.92;
  for (let i = 0; i < n; i++) {
    const r = Math.floor(i / cols);
    const c = i % cols;
    const inRow = Math.min(cols, n - r * cols);
    const x = box.x + box.w / 2 + (c - (inRow - 1) / 2) * cellW;
    const y = box.y + box.h / 2 + (r - (rows - 1) / 2) * cellH;
    paintPicture(ctx, picture, size, x, y);
  }
}

/**
 * How many counting dots belong under a numeral. Only a single digit gets
 * them; nine dots under "16" would teach a child the wrong number.
 */
export function numberDots(text) {
  const n = parseInt(text, 10);
  return Number.isFinite(n) && n >= 1 && n <= 9 ? n : 0;
}

/** Build a 256px transparent glyph canvas texture for a pad or sign. */
export function glyphTexture(spec) {
  const canvas = document.createElement('canvas');
  canvas.width = 256;
  canvas.height = 256;
  const ctx = canvas.getContext('2d');
  ctx.clearRect(0, 0, 256, 256);

  const kind = spec.kind || 'letter';
  if (kind === 'letter') {
    // No borrowed emoji pictures: the letter is the learning, and the spoken
    // line names the sound. One big hand-lettered glyph reads at any size.
    drawText(ctx, spec.text, 190);
  } else if (kind === 'number') {
    drawText(ctx, spec.text, 150, CREAM, INK, 15, 94);
    // Counting dots only under a single digit: nine dots under sixteen would
    // teach the wrong number, and the teens are read from the numeral itself.
    const dots = numberDots(spec.text);
    if (dots) drawDots(ctx, dots, true);
  } else if (kind === 'word') {
    drawText(ctx, spec.text, 74, CREAM, INK, 12);
  } else if (kind === 'dots') {
    drawDots(ctx, spec.count);
  } else if (kind === 'shape') {
    drawShape(ctx, spec.shape, spec.color || '#ffd166');
  } else if (kind === 'picture') {
    // Every picture a pad asks for is painted by the world's own brush, never
    // borrowed from the platform emoji font, so every platform sees the same
    // character.
    drawPlate(ctx);
    paintPicture(ctx, spec.picture, 150, 128, 134);
  } else if (kind === 'icon') {
    // Kept for world portal markers, which are scenery rather than pads. Pads
    // never use this branch any more.
    drawPlate(ctx);
    drawEmoji(ctx, spec.text, 128, 134, 148);
  } else if (kind === 'group') {
    // A countable group of one thing: how many ladybugs are there?
    drawPlate(ctx);
    drawGrid(ctx, spec.picture, spec.count ?? 1, { x: 18, y: 26, w: 220, h: 200 });
  } else if (kind === 'sum') {
    drawPlate(ctx);
    drawColumn(ctx, spec.picture, spec.a, 56, 128, 56, 62);
    drawOperator(ctx, '+', 128, 128, 66);
    drawColumn(ctx, spec.picture, spec.b, 202, 128, 54, 44);
  } else if (kind === 'take') {
    drawPlate(ctx);
    const topSize = Math.min(40, 214 / Math.max(1, spec.from));
    drawRow(ctx, spec.picture, spec.from, 128, 62, topSize, 4);
    drawOperator(ctx, '-', 62, 176, 96);
    drawRow(ctx, spec.picture, spec.take, 162, 176, 40, 4);
  } else if (kind === 'seq') {
    // Sign for "what comes next": a few tiles and one empty slot.
    drawPlate(ctx);
    const items = spec.items ?? [];
    const slots = 3;
    const w = 58;
    const gap = 9;
    const total = slots * w + (slots - 1) * gap;
    for (let i = 0; i < slots; i++) {
      const cx = 128 - total / 2 + w / 2 + i * (w + gap);
      const top = 128 - w / 2;
      roundRect(ctx, cx - w / 2, top, w, w, 14);
      ctx.fillStyle = i < items.length ? 'rgba(255,255,255,0.94)' : 'rgba(255,255,255,0.4)';
      ctx.fill();
      ctx.lineWidth = 4;
      ctx.strokeStyle = 'rgba(38,49,79,0.45)';
      ctx.stroke();
      if (i < items.length) {
        const item = items[i];
        if (item.kind === 'shape') drawShape(ctx, item.shape, item.color || '#ffd166', cx, 128, 21);
        else paintPicture(ctx, item.picture, 54, cx, 128);
      } else {
        ctx.beginPath();
        roundRect(ctx, cx - w / 2 + 3, top + 3, w - 6, w - 6, 12);
        ctx.setLineDash([6, 5]);
        ctx.lineWidth = 4;
        ctx.strokeStyle = 'rgba(38,49,79,0.6)';
        ctx.stroke();
        ctx.setLineDash([]);
        ctx.font = `700 34px ${FONT}`;
        ctx.textAlign = 'center';
        ctx.textBaseline = 'middle';
        ctx.fillStyle = 'rgba(38,49,79,0.55)';
        ctx.fillText('?', cx, 130);
      }
    }
  } else if (kind === 'plank') {
    drawPlank(ctx, spec);
  } else if (kind === 'beat') {
    drawBeat(ctx, spec.beat);
  } else if (kind === 'bond') {
    drawBondFrame(ctx, spec);
  } else if (kind === 'place') {
    drawPlaceBundle(ctx, spec);
  } else if (kind === 'mystery') {
    drawText(ctx, '?', 190, '#ffe9a8', INK, 18);
  }

  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.anisotropy = 4;
  tex.needsUpdate = true;
  return tex;
}

/** Rounded label plaque used for portal names. */
export function labelTexture(text, color = '#5b4bd6') {
  const canvas = document.createElement('canvas');
  canvas.width = 512;
  canvas.height = 160;
  const ctx = canvas.getContext('2d');
  ctx.clearRect(0, 0, 512, 160);
  ctx.fillStyle = 'rgba(255,250,240,0.96)';
  roundRect(ctx, 8, 20, 496, 120, 46);
  ctx.fill();
  ctx.lineWidth = 8;
  ctx.strokeStyle = color;
  ctx.stroke();
  const size = text.length > 13 ? 44 : text.length > 10 ? 52 : 60;
  ctx.font = `600 ${size}px ${FONT}`;
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';
  ctx.fillStyle = INK;
  ctx.fillText(text, 256, 82);
  const tex = new THREE.CanvasTexture(canvas);
  tex.colorSpace = THREE.SRGBColorSpace;
  tex.anisotropy = 4;
  return tex;
}
