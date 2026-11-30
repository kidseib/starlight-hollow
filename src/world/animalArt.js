/**
 * The animal friends, painted with the same ink brush as the rest of the
 * world. Every picture a child zaps on a pad is drawn here rather than borrowed
 * from the platform emoji font, so a frog is the same frog on Windows, Android
 * and the web, and its eyes and smile survive at arm's length.
 *
 * Coordinates are a 128 px box, body centred near (64, 76). The caller scales.
 */
export const ANIMAL_PICTURES = [
  'frog',
  'bird',
  'owl',
  'dog',
  'cat',
  'bee',
  'butterfly',
  'ladybug',
  'fish',
  'turtle',
  'crab',
];

const INK = '#26314f';
const CREAM = '#fffaf0';

function ink(ctx, width = 5) {
  ctx.lineJoin = 'round';
  ctx.lineCap = 'round';
  ctx.lineWidth = width;
  ctx.strokeStyle = INK;
}

function fillInked(ctx, color, width = 5) {
  ctx.fillStyle = color;
  ctx.fill();
  ink(ctx, width);
  ctx.stroke();
}

function blob(ctx, x, y, rx, ry, color, rot = 0) {
  ctx.beginPath();
  ctx.ellipse(x, y, rx, ry, rot, 0, Math.PI * 2);
  fillInked(ctx, color);
}

function dot(ctx, x, y, r, color = INK) {
  ctx.beginPath();
  ctx.arc(x, y, r, 0, Math.PI * 2);
  ctx.fillStyle = color;
  ctx.fill();
}

/** One bright eye: cream sclera, dark pupil, a white catch-light. */
function eye(ctx, x, y, r = 6.5) {
  ctx.beginPath();
  ctx.arc(x, y, r, 0, Math.PI * 2);
  fillInked(ctx, CREAM, 3);
  ctx.beginPath();
  ctx.arc(x + r * 0.16, y + r * 0.12, r * 0.52, 0, Math.PI * 2);
  ctx.fillStyle = INK;
  ctx.fill();
  ctx.beginPath();
  ctx.arc(x + r * 0.02, y - r * 0.24, r * 0.19, 0, Math.PI * 2);
  ctx.fillStyle = '#ffffff';
  ctx.fill();
}

function stroke(ctx, pts, width = 4, color = INK) {
  ctx.beginPath();
  ctx.moveTo(pts[0][0], pts[0][1]);
  for (let i = 1; i < pts.length; i++) ctx.lineTo(pts[i][0], pts[i][1]);
  ctx.lineWidth = width;
  ctx.strokeStyle = color;
  ctx.lineCap = 'round';
  ctx.lineJoin = 'round';
  ctx.stroke();
}

function frog(ctx) {
  // Back feet, splayed wide, then the soft pear body.
  blob(ctx, 28, 100, 17, 9, '#6fb746');
  blob(ctx, 100, 100, 17, 9, '#6fb746');
  blob(ctx, 64, 80, 37, 26, '#8ed15a');
  ctx.beginPath();
  ctx.ellipse(64, 88, 22, 12, 0, 0, Math.PI * 2);
  ctx.fillStyle = '#e8f7bf';
  ctx.fill();
  blob(ctx, 40, 100, 9, 6, '#7cc24f');
  blob(ctx, 88, 100, 9, 6, '#7cc24f');
  // Eye bumps on top of the head: the frog's whole silhouette.
  blob(ctx, 43, 43, 15, 15, '#8ed15a');
  blob(ctx, 85, 43, 15, 15, '#8ed15a');
  eye(ctx, 43, 43, 8);
  eye(ctx, 85, 43, 8);
  ctx.beginPath();
  ctx.arc(64, 76, 17, Math.PI * 0.2, Math.PI * 0.8);
  ink(ctx, 4);
  ctx.stroke();
  dot(ctx, 56, 64, 2.2);
  dot(ctx, 72, 64, 2.2);
  ctx.globalAlpha = 0.45;
  dot(ctx, 36, 72, 6, '#ff9ec4');
  dot(ctx, 92, 72, 6, '#ff9ec4');
  ctx.globalAlpha = 1;
}

function bird(ctx) {
  // Tail, body, wing, then a bright beak so it reads as a chick at a glance.
  ctx.beginPath();
  ctx.moveTo(34, 78);
  ctx.lineTo(12, 64);
  ctx.lineTo(18, 92);
  ctx.closePath();
  fillInked(ctx, '#f0a41f');
  blob(ctx, 66, 78, 30, 27, '#ffd45e');
  blob(ctx, 50, 82, 14, 11, '#ffbe3d', -0.35);
  // Feather tuft.
  stroke(ctx, [[58, 52], [54, 36]], 4);
  stroke(ctx, [[66, 50], [66, 33]], 4);
  stroke(ctx, [[74, 52], [79, 37]], 4);
  ctx.beginPath();
  ctx.moveTo(94, 66);
  ctx.lineTo(112, 74);
  ctx.lineTo(94, 81);
  ctx.closePath();
  fillInked(ctx, '#ff9a3c', 4);
  eye(ctx, 83, 64, 6);
  stroke(ctx, [[61, 103], [61, 113]], 4, '#e08a1e');
  stroke(ctx, [[61, 113], [53, 117]], 3, '#e08a1e');
  stroke(ctx, [[61, 113], [69, 117]], 3, '#e08a1e');
  stroke(ctx, [[73, 103], [73, 113]], 4, '#e08a1e');
  stroke(ctx, [[73, 113], [65, 117]], 3, '#e08a1e');
  stroke(ctx, [[73, 113], [81, 117]], 3, '#e08a1e');
  ctx.globalAlpha = 0.4;
  dot(ctx, 74, 76, 5, '#ff9ec4');
  ctx.globalAlpha = 1;
}

function owl(ctx) {
  // Ear tufts, a round body, and two dinner-plate eyes.
  ctx.beginPath();
  ctx.moveTo(38, 24);
  ctx.lineTo(52, 46);
  ctx.lineTo(34, 44);
  ctx.closePath();
  fillInked(ctx, '#9c704a', 4);
  ctx.beginPath();
  ctx.moveTo(90, 24);
  ctx.lineTo(76, 46);
  ctx.lineTo(94, 44);
  ctx.closePath();
  fillInked(ctx, '#9c704a', 4);
  blob(ctx, 64, 76, 31, 34, '#b98a5a');
  blob(ctx, 32, 80, 10, 23, '#9c704a', 0.1);
  blob(ctx, 96, 80, 10, 23, '#9c704a', -0.1);
  blob(ctx, 64, 88, 19, 19, '#f4dfb9');
  blob(ctx, 48, 58, 15, 15, '#fff6e6');
  blob(ctx, 80, 58, 15, 15, '#fff6e6');
  eye(ctx, 48, 58, 7.5);
  eye(ctx, 80, 58, 7.5);
  ctx.beginPath();
  ctx.moveTo(64, 64);
  ctx.lineTo(57, 76);
  ctx.lineTo(71, 76);
  ctx.closePath();
  fillInked(ctx, '#ffb52e', 4);
  stroke(ctx, [[50, 44], [42, 38]], 4, INK);
  stroke(ctx, [[78, 44], [86, 38]], 4, INK);
  stroke(ctx, [[55, 102], [55, 112]], 4, '#e08a1e');
  stroke(ctx, [[73, 102], [73, 112]], 4, '#e08a1e');
}

function dog(ctx) {
  // Floppy ears first so they sit behind the head, then muzzle and nose.
  blob(ctx, 33, 66, 12, 23, '#b97b42', 0.2);
  blob(ctx, 95, 66, 12, 23, '#b97b42', -0.2);
  blob(ctx, 64, 66, 30, 28, '#e0a86a');
  blob(ctx, 64, 82, 19, 13, '#f8e7cd');
  // Tongue: the friendly tell.
  ctx.beginPath();
  ctx.ellipse(64, 92, 6, 5, 0, 0, Math.PI);
  ctx.fillStyle = '#ff8fa3';
  ctx.fill();
  ctx.beginPath();
  ctx.ellipse(64, 78, 7.5, 5.5, 0, 0, Math.PI * 2);
  ctx.fillStyle = INK;
  ctx.fill();
  ctx.beginPath();
  ctx.arc(61.5, 76, 1.8, 0, Math.PI * 2);
  ctx.fillStyle = '#ffffff';
  ctx.fill();
  stroke(ctx, [[64, 84], [64, 88]], 2.5);
  eye(ctx, 51, 58, 5.5);
  eye(ctx, 77, 58, 5.5);
  stroke(ctx, [[43, 48], [49, 45]], 3);
  stroke(ctx, [[85, 48], [79, 45]], 3);
}

function cat(ctx) {
  // Ginger cat: triangles for ears, cream muzzle, whiskers.
  ctx.beginPath();
  ctx.moveTo(36, 42);
  ctx.lineTo(50, 24);
  ctx.lineTo(58, 46);
  ctx.closePath();
  fillInked(ctx, '#f2a05a');
  ctx.beginPath();
  ctx.moveTo(92, 42);
  ctx.lineTo(78, 24);
  ctx.lineTo(70, 46);
  ctx.closePath();
  fillInked(ctx, '#f2a05a');
  ctx.beginPath();
  ctx.moveTo(42, 40);
  ctx.lineTo(50, 32);
  ctx.lineTo(53, 44);
  ctx.closePath();
  ctx.fillStyle = '#ffc7d4';
  ctx.fill();
  ctx.beginPath();
  ctx.moveTo(86, 40);
  ctx.lineTo(78, 32);
  ctx.lineTo(75, 44);
  ctx.closePath();
  ctx.fillStyle = '#ffc7d4';
  ctx.fill();
  blob(ctx, 64, 70, 29, 26, '#f2a05a');
  stroke(ctx, [[56, 46], [60, 52]], 3);
  stroke(ctx, [[64, 45], [64, 52]], 3);
  stroke(ctx, [[72, 46], [68, 52]], 3);
  eye(ctx, 52, 68, 6);
  eye(ctx, 76, 68, 6);
  blob(ctx, 57, 82, 9, 7, '#fff0dd');
  blob(ctx, 71, 82, 9, 7, '#fff0dd');
  ctx.beginPath();
  ctx.moveTo(64, 76);
  ctx.lineTo(59, 80);
  ctx.lineTo(69, 80);
  ctx.closePath();
  fillInked(ctx, '#ff8fa3', 3);
  stroke(ctx, [[64, 80], [64, 85]], 2.5);
  ctx.beginPath();
  ctx.arc(60, 84, 5, 0.1, Math.PI * 0.9);
  ink(ctx, 2.5);
  ctx.stroke();
  ctx.beginPath();
  ctx.arc(68, 84, 5, 0.1, Math.PI * 0.9);
  ctx.stroke();
  stroke(ctx, [[46, 78], [28, 74]], 2.5);
  stroke(ctx, [[46, 83], [28, 84]], 2.5);
  stroke(ctx, [[82, 78], [100, 74]], 2.5);
  stroke(ctx, [[82, 83], [100, 84]], 2.5);
}

function bee(ctx) {
  // Wings first, then a striped body and a cheery dark head.
  ctx.globalAlpha = 0.82;
  blob(ctx, 46, 42, 14, 22, '#fdf6d8', -0.45);
  blob(ctx, 82, 40, 14, 22, '#fdf6d8', 0.45);
  ctx.globalAlpha = 1;
  ctx.beginPath();
  ctx.ellipse(64, 78, 22, 27, 0, 0, Math.PI * 2);
  ctx.fillStyle = '#ffd45e';
  ctx.fill();
  ctx.save();
  ctx.beginPath();
  ctx.ellipse(64, 78, 22, 27, 0, 0, Math.PI * 2);
  ctx.clip();
  ctx.fillStyle = '#3a3f52';
  ctx.fillRect(40, 64, 48, 8);
  ctx.fillRect(40, 82, 48, 8);
  ctx.fillRect(40, 100, 48, 7);
  ctx.restore();
  ink(ctx, 5);
  ctx.beginPath();
  ctx.ellipse(64, 78, 22, 27, 0, 0, Math.PI * 2);
  ctx.stroke();
  blob(ctx, 64, 46, 14, 13, '#3a3f52', 0);
  eye(ctx, 58, 45, 4.5);
  eye(ctx, 70, 45, 4.5);
  stroke(ctx, [[56, 35], [48, 22]], 3);
  stroke(ctx, [[72, 35], [80, 22]], 3);
  dot(ctx, 47, 20, 3.2);
  dot(ctx, 81, 20, 3.2);
  ctx.beginPath();
  ctx.moveTo(64, 104);
  ctx.lineTo(58, 114);
  ctx.lineTo(70, 114);
  ctx.closePath();
  fillInked(ctx, '#3a3f52', 3);
  ctx.beginPath();
  ctx.arc(64, 54, 6, 0.15, Math.PI * 0.85);
  ctx.lineWidth = 2.5;
  ctx.strokeStyle = CREAM;
  ctx.stroke();
}

function butterfly(ctx) {
  // Four wings, cream spots, a slim dark body.
  ctx.save();
  ctx.translate(64, 68);
  ctx.rotate(-0.22);
  blob(ctx, -24, -14, 23, 27, '#c9a8ff');
  blob(ctx, 24, -14, 23, 27, '#c9a8ff');
  ctx.restore();
  blob(ctx, 42, 90, 17, 18, '#ff9ec4', 0.25);
  blob(ctx, 86, 90, 17, 18, '#ff9ec4', -0.25);
  dot(ctx, 40, 52, 6, CREAM);
  dot(ctx, 88, 52, 6, CREAM);
  dot(ctx, 47, 64, 4, CREAM);
  dot(ctx, 81, 64, 4, CREAM);
  ctx.beginPath();
  ctx.ellipse(64, 72, 7, 27, 0, 0, Math.PI * 2);
  fillInked(ctx, '#3a3f52');
  blob(ctx, 64, 44, 8, 8, '#3a3f52');
  eye(ctx, 61, 43, 3.6);
  eye(ctx, 67, 43, 3.6);
  ctx.beginPath();
  ctx.arc(54, 30, 9, Math.PI * 0.8, Math.PI * 1.9);
  ink(ctx, 3);
  ctx.stroke();
  ctx.beginPath();
  ctx.arc(74, 30, 9, Math.PI * 1.1, Math.PI * 2.2);
  ctx.stroke();
  dot(ctx, 47, 24, 3);
  dot(ctx, 81, 24, 3);
}

function ladybug(ctx) {
  // Red shell, four spots, a dark head with a cream face.
  blob(ctx, 64, 80, 30, 29, '#ef5b5b');
  stroke(ctx, [[64, 52], [64, 106]], 4);
  dot(ctx, 48, 70, 6.5);
  dot(ctx, 80, 70, 6.5);
  dot(ctx, 50, 92, 5.5);
  dot(ctx, 79, 94, 6);
  blob(ctx, 64, 46, 15, 13, '#2f3a5e');
  blob(ctx, 59, 47, 4.5, 4, CREAM, 0);
  blob(ctx, 70, 47, 4.5, 4, CREAM, 0);
  dot(ctx, 59, 48, 2);
  dot(ctx, 70, 48, 2);
  stroke(ctx, [[54, 36], [46, 22]], 3);
  stroke(ctx, [[74, 36], [82, 22]], 3);
  dot(ctx, 45, 20, 3);
  dot(ctx, 83, 20, 3);
  ctx.globalAlpha = 0.5;
  dot(ctx, 76, 62, 4, '#ffffff');
  ctx.globalAlpha = 1;
}

function fish(ctx) {
  // Tail behind, then a round teal body, top fin, bubble.
  ctx.beginPath();
  ctx.moveTo(92, 72);
  ctx.lineTo(114, 52);
  ctx.lineTo(114, 92);
  ctx.closePath();
  fillInked(ctx, '#ffb52e');
  ctx.beginPath();
  ctx.moveTo(54, 52);
  ctx.lineTo(70, 52);
  ctx.lineTo(62, 34);
  ctx.closePath();
  fillInked(ctx, '#ffb52e', 4);
  blob(ctx, 56, 72, 34, 24, '#6fd0e0');
  blob(ctx, 50, 78, 22, 14, '#a8ecf4');
  eye(ctx, 42, 66, 7);
  ctx.beginPath();
  ctx.arc(48, 80, 9, 0.15, Math.PI * 0.75);
  ink(ctx, 3);
  ctx.stroke();
  ctx.beginPath();
  ctx.arc(60, 70, 14, -0.6, 0.5);
  ctx.strokeStyle = 'rgba(38,49,79,0.35)';
  ctx.lineWidth = 3;
  ctx.stroke();
  ctx.beginPath();
  ctx.arc(66, 72, 14, -0.5, 0.55);
  ctx.stroke();
  ctx.globalAlpha = 0.8;
  ctx.beginPath();
  ctx.arc(98, 42, 4, 0, Math.PI * 2);
  ctx.fillStyle = '#bfeaf2';
  ctx.fill();
  ctx.beginPath();
  ctx.arc(107, 30, 2.6, 0, Math.PI * 2);
  ctx.fill();
  ctx.globalAlpha = 1;
}

function turtle(ctx) {
  // Flippers and head first, then the shell dome with its warm scutes.
  blob(ctx, 30, 92, 14, 9, '#7cbf6a', -0.4);
  blob(ctx, 98, 92, 14, 9, '#7cbf6a', 0.4);
  blob(ctx, 41, 62, 11, 9, '#7cbf6a', -0.2);
  blob(ctx, 88, 62, 11, 9, '#7cbf6a', 0.2);
  blob(ctx, 98, 76, 15, 12, '#8ed15a');
  eye(ctx, 100, 72, 5.5);
  ctx.beginPath();
  ctx.arc(100, 82, 5, 0.1, Math.PI * 0.8);
  ink(ctx, 2.5);
  ctx.stroke();
  ctx.beginPath();
  ctx.ellipse(62, 76, 38, 28, 0, Math.PI, Math.PI * 2);
  ctx.closePath();
  fillInked(ctx, '#6f9f4a', 5);
  ctx.beginPath();
  ctx.ellipse(62, 76, 38, 26, 0, Math.PI, Math.PI * 2);
  ctx.fillStyle = '#9ec46a';
  ctx.fill();
  ink(ctx, 3);
  for (const [x, y, r] of [[48, 62, 9], [64, 58, 9], [80, 62, 9], [56, 74, 8], [72, 74, 8]]) {
    ctx.beginPath();
    ctx.arc(x, y, r, 0, Math.PI * 2);
    ctx.fillStyle = '#c9e39a';
    ctx.fill();
    ctx.stroke();
  }
}

function crab(ctx) {
  // Legs, claws, then a round red body with eyes on stalks.
  stroke(ctx, [[40, 86], [24, 96], [16, 108]], 5, '#d64545');
  stroke(ctx, [[88, 86], [104, 96], [112, 108]], 5, '#d64545');
  stroke(ctx, [[46, 96], [34, 110]], 5, '#d64545');
  stroke(ctx, [[82, 96], [94, 110]], 5, '#d64545');
  ctx.beginPath();
  ctx.arc(26, 74, 13, 0.2, Math.PI * 1.6);
  ctx.lineTo(30, 88);
  fillInked(ctx, '#ef5b5b', 4);
  ctx.beginPath();
  ctx.moveTo(14, 66);
  ctx.lineTo(24, 60);
  ctx.lineTo(30, 70);
  ctx.closePath();
  fillInked(ctx, '#ef5b5b', 4);
  ctx.beginPath();
  ctx.arc(102, 74, 13, Math.PI * 1.4, Math.PI * 0.8, true);
  ctx.lineTo(98, 88);
  fillInked(ctx, '#ef5b5b', 4);
  ctx.beginPath();
  ctx.moveTo(114, 66);
  ctx.lineTo(104, 60);
  ctx.lineTo(98, 70);
  ctx.closePath();
  fillInked(ctx, '#ef5b5b', 4);
  blob(ctx, 64, 84, 30, 21, '#ef5b5b');
  blob(ctx, 64, 90, 20, 11, '#ffb3b3');
  stroke(ctx, [[54, 66], [50, 52]], 4, '#d64545');
  stroke(ctx, [[74, 66], [78, 52]], 4, '#d64545');
  eye(ctx, 49, 46, 7);
  eye(ctx, 79, 46, 7);
  ctx.beginPath();
  ctx.arc(64, 92, 8, 0.15, Math.PI * 0.85);
  ink(ctx, 3);
  ctx.stroke();
}

const PAINTERS = { frog, bird, owl, dog, cat, bee, butterfly, ladybug, fish, turtle, crab };

export function hasAnimalPicture(name) {
  return Object.prototype.hasOwnProperty.call(PAINTERS, name);
}

/**
 * Paint one animal into a 128 px box at (cx, cy). Unknown names fall back to a
 * friendly star rather than throwing: art must never stop a child playing.
 */
export function paintAnimal(ctx, name, size = 148, cx = 128, cy = 134) {
  ctx.save();
  const k = size / 128;
  ctx.translate(cx, cy);
  ctx.scale(k, k);
  ctx.translate(-64, -64);
  const painter = PAINTERS[name];
  if (painter) {
    painter(ctx);
  } else {
    ctx.beginPath();
    for (let i = 0; i < 10; i++) {
      const r = i % 2 === 0 ? 44 : 20;
      const a = -Math.PI / 2 + (i * Math.PI) / 5;
      const x = 64 + Math.cos(a) * r;
      const y = 64 + Math.sin(a) * r;
      if (i === 0) ctx.moveTo(x, y);
      else ctx.lineTo(x, y);
    }
    ctx.closePath();
    fillInked(ctx, '#ffd166', 5);
  }
  ctx.restore();
}
