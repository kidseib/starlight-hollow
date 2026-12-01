/**
 * The small pictures that are not animals: the moon and sun a child sorts,
 * the sock and hat that rhyme, the leaf, the eyes that mean "watch", and the
 * countable things (berries, apples, pearls) a group is made of.
 *
 * They are painted by the same ink brush as the world, in a 128 px box, so a
 * pad looks identical on Windows, Android and the web and never falls back to
 * a platform emoji font. Each picture keeps a dark outline and one bright
 * accent so it survives the distance of an arm's length.
 *
 * Coordinates are a 128 px box with the subject centred near (64, 66).
 */

export const ICON_PICTURES = [
  'moon',
  'sun',
  'leaf',
  'hat',
  'sock',
  'eyes',
  'star',
  'twinkle',
  'flower',
  'apple',
  'berry',
  'wave',
  'ball',
  'palette',
  'sparkle',
  'scales',
  'digits',
  'ear',
  'book',
];

const INK = '#26314f';
const CREAM = '#fffaf0';
const FONT = "'Fredoka Variable', 'Baloo 2', 'Trebuchet MS', system-ui, sans-serif";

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

/** One bright eye: cream sclera, dark pupil, a white catch-light. */
function eye(ctx, x, y, r = 8) {
  ctx.beginPath();
  ctx.arc(x, y, r, 0, Math.PI * 2);
  fillInked(ctx, CREAM, 3.5);
  ctx.beginPath();
  ctx.arc(x + r * 0.12, y + r * 0.1, r * 0.52, 0, Math.PI * 2);
  ctx.fillStyle = INK;
  ctx.fill();
  ctx.beginPath();
  ctx.arc(x - r * 0.06, y - r * 0.3, r * 0.18, 0, Math.PI * 2);
  ctx.fillStyle = '#ffffff';
  ctx.fill();
}

function moon(ctx) {
  // A thick crescent drawn as one stroked arc, so the shape stays complete at
  // any scale; two tiny stars keep it from reading as a banana.
  ctx.beginPath();
  ctx.arc(62, 64, 27, Math.PI * 0.62, Math.PI * 1.38);
  ctx.lineCap = 'round';
  ctx.lineWidth = 25;
  ctx.strokeStyle = INK;
  ctx.stroke();
  ctx.lineWidth = 17;
  ctx.strokeStyle = '#ffe08a';
  ctx.stroke();
  // A warmer inner edge and two shine pips.
  ctx.beginPath();
  ctx.arc(62, 64, 27, Math.PI * 0.7, Math.PI * 1.3);
  ctx.lineWidth = 5;
  ctx.strokeStyle = '#ffc94d';
  ctx.stroke();
  dot(ctx, 44, 46, 3, '#fff6d8');
  dot(ctx, 40, 78, 2.4, '#fff6d8');
  // Two little stars beside the moon.
  sparkleShape(ctx, 100, 40, 9);
  sparkleShape(ctx, 104, 74, 6);
}

function sun(ctx) {
  // Rays first, then the disc, then a face.
  ctx.strokeStyle = INK;
  ctx.lineCap = 'round';
  for (let i = 0; i < 8; i++) {
    const a = (i / 8) * Math.PI * 2;
    const x1 = 64 + Math.cos(a) * 42;
    const y1 = 64 + Math.sin(a) * 42;
    const x2 = 64 + Math.cos(a) * 54;
    const y2 = 64 + Math.sin(a) * 54;
    ctx.beginPath();
    ctx.moveTo(x1, y1);
    ctx.lineTo(x2, y2);
    ctx.lineWidth = 11;
    ctx.stroke();
    ctx.beginPath();
    ctx.moveTo(x1, y1);
    ctx.lineTo(x2, y2);
    ctx.lineWidth = 5;
    ctx.strokeStyle = '#ffb52e';
    ctx.stroke();
    ctx.strokeStyle = INK;
  }
  blob(ctx, 64, 64, 33, 33, '#ffd45e');
  // Warm lower half.
  ctx.beginPath();
  ctx.arc(64, 64, 33, 0.1, Math.PI - 0.1);
  ctx.closePath();
  ctx.fillStyle = '#ffc33d';
  ctx.fill();
  ink(ctx, 5);
  ctx.beginPath();
  ctx.arc(64, 64, 33, 0, Math.PI * 2);
  ctx.stroke();
  eye(ctx, 53, 58, 5.5);
  eye(ctx, 75, 58, 5.5);
  ctx.beginPath();
  ctx.arc(64, 68, 13, 0.2, Math.PI - 0.2);
  ink(ctx, 4);
  ctx.stroke();
  ctx.globalAlpha = 0.4;
  dot(ctx, 44, 74, 5, '#ff9ec4');
  dot(ctx, 84, 74, 5, '#ff9ec4');
  ctx.globalAlpha = 1;
}

function leaf(ctx) {
  // A pointed leaf turning up at the tip, one vein and two side veins.
  ctx.save();
  ctx.translate(64, 66);
  ctx.rotate(-0.5);
  ctx.beginPath();
  ctx.moveTo(-34, 0);
  ctx.bezierCurveTo(-34, -30, -6, -42, 36, -36);
  ctx.bezierCurveTo(34, 2, 8, 30, -34, 0);
  ctx.closePath();
  fillInked(ctx, '#8ed15a');
  ctx.beginPath();
  ctx.moveTo(-30, -2);
  ctx.bezierCurveTo(-10, -6, 12, -16, 32, -32);
  ctx.lineWidth = 8;
  ctx.strokeStyle = INK;
  ctx.stroke();
  ctx.lineWidth = 3.5;
  ctx.strokeStyle = '#4f9c32';
  ctx.stroke();
  stroke(ctx, [[-6, -8], [2, -20]], 3, '#4f9c32');
  stroke(ctx, [[8, -12], [16, -24]], 3, '#4f9c32');
  ctx.restore();
  // A dew drop on the leaf.
  ctx.beginPath();
  ctx.arc(84, 84, 5, 0, Math.PI * 2);
  fillInked(ctx, '#bfeaf2', 3);
}

function hat(ctx) {
  // A magician's top hat: brim, crown, a pink band and one star.
  blob(ctx, 64, 92, 46, 12, '#3a3f52');
  ctx.beginPath();
  ctx.moveTo(30, 90);
  ctx.lineTo(32, 34);
  ctx.quadraticCurveTo(64, 22, 96, 34);
  ctx.lineTo(98, 90);
  ctx.closePath();
  fillInked(ctx, '#4b5370');
  // Crown highlight on the left.
  ctx.beginPath();
  ctx.moveTo(42, 40);
  ctx.lineTo(44, 84);
  ctx.lineWidth = 5;
  ctx.strokeStyle = 'rgba(255,255,255,0.28)';
  ctx.stroke();
  ctx.beginPath();
  ctx.rect(31, 74, 66, 15);
  ctx.fillStyle = '#ff8fa3';
  ctx.fill();
  ink(ctx, 4);
  ctx.stroke();
  starShape(ctx, 64, 81, 6, '#ffe08a');
  // A curl of ribbon from the brim.
  ctx.beginPath();
  ctx.moveTo(96, 90);
  ctx.quadraticCurveTo(112, 92, 108, 76);
  ink(ctx, 4);
  ctx.strokeStyle = '#ff8fa3';
  ctx.lineWidth = 5;
  ctx.stroke();
}

function sock(ctx) {
  // A striped sock standing on its toe, cuff at the top.
  ctx.beginPath();
  ctx.moveTo(40, 26);
  ctx.lineTo(74, 26);
  ctx.lineTo(74, 74);
  ctx.quadraticCurveTo(74, 88, 90, 88);
  ctx.lineTo(96, 88);
  ctx.quadraticCurveTo(104, 88, 104, 96);
  ctx.quadraticCurveTo(104, 106, 92, 106);
  ctx.lineTo(66, 106);
  ctx.quadraticCurveTo(40, 106, 40, 82);
  ctx.closePath();
  fillInked(ctx, '#c9f0ff');
  // Cuff.
  ctx.beginPath();
  ctx.rect(38, 22, 38, 14);
  ctx.fillStyle = '#ff9ec4';
  ctx.fill();
  ink(ctx, 4);
  ctx.stroke();
  // Stripes across the leg.
  ctx.save();
  ctx.beginPath();
  ctx.moveTo(40, 26);
  ctx.lineTo(74, 26);
  ctx.lineTo(74, 74);
  ctx.quadraticCurveTo(74, 88, 90, 88);
  ctx.lineTo(96, 88);
  ctx.quadraticCurveTo(104, 88, 104, 96);
  ctx.quadraticCurveTo(104, 106, 92, 106);
  ctx.lineTo(66, 106);
  ctx.quadraticCurveTo(40, 106, 40, 82);
  ctx.closePath();
  ctx.clip();
  ctx.fillStyle = '#ff9ec4';
  ctx.fillRect(40, 44, 34, 9);
  ctx.fillRect(40, 62, 34, 9);
  ctx.fillRect(74, 86, 30, 9);
  ctx.restore();
  // Heel patch and a darned star.
  ctx.beginPath();
  ctx.arc(48, 96, 9, 0, Math.PI * 2);
  ctx.fillStyle = '#9ad8ef';
  ctx.fill();
  ink(ctx, 3);
  ctx.stroke();
  starShape(ctx, 88, 62, 5, '#ffe08a');
}

function eyes(ctx) {
  // A pair of wide, watching eyes with brows: "look here".
  blob(ctx, 36, 66, 25, 27, CREAM);
  blob(ctx, 92, 66, 25, 27, CREAM);
  eye(ctx, 38, 68, 15);
  eye(ctx, 90, 68, 15);
  stroke(ctx, [[16, 36], [50, 30]], 6);
  stroke(ctx, [[78, 30], [112, 36]], 6);
  // A little sparkle between them, so the pair reads as one sign.
  sparkleShape(ctx, 64, 34, 8);
}

function star(ctx) {
  starShape(ctx, 64, 60, 42, '#ffd45e');
  dot(ctx, 52, 48, 3.4, '#fff6d8');
  sparkleShape(ctx, 100, 32, 8);
  sparkleShape(ctx, 30, 96, 6);
}

function twinkle(ctx) {
  // A four-point sparkle star, warmer and sharper than the five-point one so a
  // memory pad can never confuse the two.
  sparkleShape(ctx, 64, 60, 46);
  sparkleShape(ctx, 98, 96, 12);
  sparkleShape(ctx, 34, 32, 9);
}

function flower(ctx) {
  const petals = 5;
  for (let i = 0; i < petals; i++) {
    const a = -Math.PI / 2 + (i / petals) * Math.PI * 2;
    blob(ctx, 64 + Math.cos(a) * 24, 58 + Math.sin(a) * 24, 17, 17, '#ff9ec4');
  }
  blob(ctx, 64, 58, 17, 17, '#ffd45e');
  dot(ctx, 58, 52, 2.4, INK);
  dot(ctx, 70, 52, 2.4, INK);
  ctx.beginPath();
  ctx.arc(64, 58, 7, 0.2, Math.PI - 0.2);
  ink(ctx, 3);
  ctx.stroke();
  // Stem and a leaf.
  stroke(ctx, [[64, 84], [64, 112]], 6, '#4f9c32');
  ctx.beginPath();
  ctx.moveTo(64, 98);
  ctx.quadraticCurveTo(84, 88, 88, 104);
  ctx.quadraticCurveTo(72, 110, 64, 98);
  ctx.closePath();
  fillInked(ctx, '#8ed15a', 3);
}

function apple(ctx) {
  // Two lobes, a stem, one leaf and a shine.
  ctx.beginPath();
  ctx.moveTo(64, 46);
  ctx.bezierCurveTo(48, 28, 20, 38, 22, 68);
  ctx.bezierCurveTo(24, 96, 44, 112, 64, 104);
  ctx.bezierCurveTo(84, 112, 104, 96, 106, 68);
  ctx.bezierCurveTo(108, 38, 80, 28, 64, 46);
  ctx.closePath();
  fillInked(ctx, '#ef5b5b');
  // Warm blush on the right.
  ctx.globalAlpha = 0.35;
  dot(ctx, 84, 76, 15, '#ffb3b3');
  ctx.globalAlpha = 1;
  stroke(ctx, [[64, 44], [62, 26]], 6, '#7a4a2a');
  ctx.beginPath();
  ctx.moveTo(64, 30);
  ctx.quadraticCurveTo(84, 16, 94, 28);
  ctx.quadraticCurveTo(78, 40, 64, 30);
  ctx.closePath();
  fillInked(ctx, '#8ed15a', 3.5);
  ctx.globalAlpha = 0.6;
  dot(ctx, 42, 56, 6, '#ffffff');
  ctx.globalAlpha = 1;
}

function berry(ctx) {
  // A strawberry: heart-shaped body, seed pips and a leafy crown.
  ctx.beginPath();
  ctx.moveTo(64, 108);
  ctx.bezierCurveTo(34, 92, 24, 66, 34, 48);
  ctx.bezierCurveTo(44, 32, 58, 40, 64, 46);
  ctx.bezierCurveTo(70, 40, 84, 32, 94, 48);
  ctx.bezierCurveTo(104, 66, 94, 92, 64, 108);
  ctx.closePath();
  fillInked(ctx, '#ef5b5b');
  for (const [x, y] of [[50, 60], [64, 56], [78, 60], [54, 78], [74, 78], [64, 94]]) {
    ctx.beginPath();
    ctx.ellipse(x, y, 2.6, 3.6, 0, 0, Math.PI * 2);
    ctx.fillStyle = '#ffe08a';
    ctx.fill();
  }
  // A three-leaf crown folded over the top: two leaves lean out, one stands up.
  for (const [x, y, rot] of [[46, 30, -0.9], [64, 24, 0], [82, 30, 0.9]]) {
    ctx.beginPath();
    ctx.ellipse(x, y, 7, 13, rot, 0, Math.PI * 2);
    fillInked(ctx, '#6fbf4a', 3);
    stroke(ctx, [[x, y + 10], [64, 40]], 2, '#4f9c32');
  }
}

function wave(ctx) {
  // Two curls of water with a foam cap, so a memory pad can say "wave".
  ctx.beginPath();
  ctx.moveTo(14, 84);
  ctx.quadraticCurveTo(26, 54, 48, 62);
  ctx.quadraticCurveTo(64, 70, 62, 84);
  ctx.quadraticCurveTo(48, 76, 38, 86);
  ctx.quadraticCurveTo(28, 96, 14, 84);
  ctx.closePath();
  fillInked(ctx, '#6fd0e0');
  ctx.beginPath();
  ctx.moveTo(60, 84);
  ctx.quadraticCurveTo(74, 50, 100, 60);
  ctx.quadraticCurveTo(116, 68, 114, 86);
  ctx.quadraticCurveTo(100, 74, 88, 88);
  ctx.quadraticCurveTo(74, 100, 60, 84);
  ctx.closePath();
  fillInked(ctx, '#4fb8d8');
  // Foam beads.
  dot(ctx, 44, 58, 4, CREAM);
  dot(ctx, 54, 52, 3, CREAM);
  dot(ctx, 96, 56, 4.5, CREAM);
  dot(ctx, 106, 50, 3.2, CREAM);
  // A little boat riding the lower swell.
  ctx.beginPath();
  ctx.moveTo(44, 88);
  ctx.lineTo(66, 88);
  ctx.lineTo(60, 98);
  ctx.lineTo(50, 98);
  ctx.closePath();
  fillInked(ctx, '#ffb52e', 3);
  stroke(ctx, [[55, 88], [55, 72]], 3, '#7a4a2a');
  ctx.beginPath();
  ctx.moveTo(56, 72);
  ctx.lineTo(70, 80);
  ctx.lineTo(56, 82);
  ctx.closePath();
  fillInked(ctx, CREAM, 3);
}

function ball(ctx) {
  // A round ball with dark patches and a bright rim light.
  blob(ctx, 64, 64, 40, 40, '#fdf6e6');
  // Centre pentagon and three edge patches.
  const patches = [
    [64, 58, 15],
  ];
  for (const [x, y, r] of patches) {
    ctx.beginPath();
    for (let i = 0; i < 5; i++) {
      const a = -Math.PI / 2 + (i / 5) * Math.PI * 2;
      const px = x + Math.cos(a) * r;
      const py = y + Math.sin(a) * r;
      if (i === 0) ctx.moveTo(px, py);
      else ctx.lineTo(px, py);
    }
    ctx.closePath();
    fillInked(ctx, '#3a3f52', 3);
  }
  for (const [x, y] of [[38, 38], [94, 40], [44, 96], [92, 94]]) {
    ctx.beginPath();
    ctx.arc(x, y, 9, 0, Math.PI * 2);
    ctx.fillStyle = '#3a3f52';
    ctx.fill();
  }
  ctx.beginPath();
  ctx.arc(64, 64, 40, 0, Math.PI * 2);
  ink(ctx, 5);
  ctx.stroke();
  ctx.globalAlpha = 0.55;
  ctx.beginPath();
  ctx.arc(52, 48, 12, Math.PI * 1.05, Math.PI * 1.7);
  ctx.lineWidth = 6;
  ctx.strokeStyle = '#ffffff';
  ctx.stroke();
  ctx.globalAlpha = 1;
}

function palette(ctx) {
  // A painter's palette with four paint blobs and a thumb hole.
  ctx.beginPath();
  ctx.moveTo(26, 44);
  ctx.bezierCurveTo(38, 20, 88, 18, 102, 44);
  ctx.bezierCurveTo(114, 68, 92, 76, 76, 84);
  ctx.bezierCurveTo(64, 90, 66, 104, 52, 104);
  ctx.bezierCurveTo(30, 104, 14, 74, 26, 44);
  ctx.closePath();
  fillInked(ctx, '#e8c79a');
  const colors = ['#ef5b5b', '#ffd45e', '#6fd0e0', '#8ed15a'];
  colors.forEach((color, i) => {
    const a = -Math.PI * 0.85 + i * 0.42;
    dot(ctx, 64 + Math.cos(a) * 26, 56 + Math.sin(a) * 18, 8, color);
    ctx.beginPath();
    ctx.arc(64 + Math.cos(a) * 26, 56 + Math.sin(a) * 18, 8, 0, Math.PI * 2);
    ink(ctx, 2.5);
    ctx.stroke();
  });
  ctx.beginPath();
  ctx.ellipse(66, 88, 9, 7, 0.2, 0, Math.PI * 2);
  ctx.fillStyle = '#c9a06a';
  ctx.fill();
  ink(ctx, 3);
  ctx.stroke();
  // A brush resting across the palette.
  ctx.save();
  ctx.rotate(-0.55);
  ctx.beginPath();
  ctx.rect(88, 26, 7, 34);
  ctx.fillStyle = '#a9744f';
  ctx.fill();
  ink(ctx, 3);
  ctx.stroke();
  ctx.beginPath();
  ctx.moveTo(88, 60);
  ctx.lineTo(95, 60);
  ctx.lineTo(92, 72);
  ctx.closePath();
  fillInked(ctx, '#4b5370', 2.5);
  ctx.restore();
}

function sparkle(ctx) {
  sparkleShape(ctx, 58, 58, 40);
  sparkleShape(ctx, 100, 92, 14);
  sparkleShape(ctx, 28, 96, 10);
  sparkleShape(ctx, 98, 32, 8);
}

function scales(ctx) {
  // A balance: post, beam, two pans, and a warm counterweight.
  stroke(ctx, [[64, 30], [64, 108]], 6);
  ctx.beginPath();
  ctx.moveTo(28, 110);
  ctx.lineTo(100, 110);
  ctx.lineWidth = 8;
  ctx.strokeStyle = INK;
  ctx.lineCap = 'round';
  ctx.stroke();
  stroke(ctx, [[26, 44], [102, 44]], 6);
  dot(ctx, 64, 34, 5, '#ffd45e');
  ctx.beginPath();
  ctx.arc(64, 34, 5, 0, Math.PI * 2);
  ink(ctx, 3);
  ctx.stroke();
  // Left pan: a hanging bowl.
  stroke(ctx, [[34, 44], [26, 66]], 2.5);
  stroke(ctx, [[34, 44], [42, 66]], 2.5);
  ctx.beginPath();
  ctx.arc(34, 66, 16, 0, Math.PI);
  ctx.closePath();
  fillInked(ctx, '#ffd45e', 4);
  // Right pan, a little higher to show it is weighing.
  stroke(ctx, [[94, 44], [86, 62]], 2.5);
  stroke(ctx, [[94, 44], [102, 62]], 2.5);
  ctx.beginPath();
  ctx.arc(94, 62, 16, 0, Math.PI);
  ctx.closePath();
  fillInked(ctx, '#8fd6ff', 4);
  // Little berries in each pan so the picture says "which is more".
  dot(ctx, 28, 64, 4, '#ef5b5b');
  dot(ctx, 38, 63, 4, '#ef5b5b');
  dot(ctx, 91, 60, 4, '#ef5b5b');
  dot(ctx, 99, 60, 3, '#ef5b5b');
}

function ear(ctx) {
  // A listening ear, with two soft sound arcs. The Storykeeper's sound pages
  // use this instead of a letter, so the page never gives the answer away.
  ctx.beginPath();
  ctx.moveTo(78, 30);
  ctx.bezierCurveTo(42, 28, 30, 58, 40, 82);
  ctx.bezierCurveTo(48, 102, 58, 102, 58, 118);
  ctx.bezierCurveTo(58, 126, 64, 130, 72, 128);
  ctx.bezierCurveTo(84, 125, 86, 112, 78, 102);
  ctx.bezierCurveTo(70, 92, 62, 86, 62, 70);
  ctx.bezierCurveTo(62, 54, 70, 46, 84, 46);
  ctx.bezierCurveTo(98, 46, 104, 56, 104, 70);
  ctx.bezierCurveTo(104, 84, 96, 90, 96, 102);
  ctx.lineWidth = 15;
  ctx.strokeStyle = INK;
  ctx.lineCap = 'round';
  ctx.stroke();
  ctx.lineWidth = 8;
  ctx.strokeStyle = '#ffd9a0';
  ctx.stroke();
  ctx.beginPath();
  ctx.moveTo(78, 63);
  ctx.bezierCurveTo(68, 64, 67, 77, 76, 80);
  ctx.lineWidth = 5;
  ctx.strokeStyle = '#b8792a';
  ctx.stroke();
  for (const [r, alpha] of [[17, 0.9], [27, 0.55]]) {
    ctx.beginPath();
    ctx.arc(112, 68, r, -0.75, 0.75);
    ctx.lineWidth = 5;
    ctx.strokeStyle = `rgba(143,214,255,${alpha})`;
    ctx.stroke();
  }
}

function book(ctx) {
  // An open storybook: two warm pages, a dark spine and a ribbon bookmark.
  ctx.beginPath();
  ctx.moveTo(24, 44);
  ctx.quadraticCurveTo(62, 38, 64, 50);
  ctx.lineTo(64, 98);
  ctx.quadraticCurveTo(44, 92, 24, 100);
  ctx.closePath();
  fillInked(ctx, '#fff3d0', 5);
  ctx.beginPath();
  ctx.moveTo(104, 44);
  ctx.quadraticCurveTo(66, 38, 64, 50);
  ctx.lineTo(64, 98);
  ctx.quadraticCurveTo(84, 92, 104, 100);
  ctx.closePath();
  fillInked(ctx, '#ffe6b0', 5);
  stroke(ctx, [[64, 50], [64, 98]], 4, '#7a5a4a');
  stroke(ctx, [[35, 58], [54, 55]], 3, 'rgba(38,49,79,0.45)');
  stroke(ctx, [[35, 68], [54, 65]], 3, 'rgba(38,49,79,0.45)');
  stroke(ctx, [[74, 55], [93, 58]], 3, 'rgba(38,49,79,0.45)');
  stroke(ctx, [[74, 65], [93, 68]], 3, 'rgba(38,49,79,0.45)');
  ctx.beginPath();
  ctx.moveTo(58, 49);
  ctx.lineTo(58, 82);
  ctx.lineTo(50, 76);
  ctx.lineTo(42, 82);
  ctx.lineTo(42, 48);
  ctx.closePath();
  fillInked(ctx, '#ff9ec4', 3);
}

function digits(ctx) {
  // Three numbered tiles: the picture for "put the numbers in order".
  const tiles = [
    [30, 58, '1', '#8fd6ff'],
    [64, 58, '2', '#ffd45e'],
    [98, 58, '3', '#ff9ec4'],
  ];
  for (const [x, y, text, color] of tiles) {
    ctx.beginPath();
    ctx.rect(x - 17, y - 17, 34, 34);
    ctx.fillStyle = color;
    ctx.fill();
    ink(ctx, 4);
    ctx.stroke();
    ctx.font = `700 26px ${FONT}`;
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillStyle = INK;
    ctx.fillText(text, x, y + 1);
  }
  // An arrow beneath: the order they go in.
  stroke(ctx, [[28, 96], [96, 96]], 4);
  ctx.beginPath();
  ctx.moveTo(96, 96);
  ctx.lineTo(86, 90);
  ctx.moveTo(96, 96);
  ctx.lineTo(86, 102);
  ctx.lineWidth = 4;
  ctx.strokeStyle = INK;
  ctx.stroke();
}

/** A filled five-point star with an ink outline. */
function starShape(ctx, cx, cy, r, color) {
  ctx.beginPath();
  for (let i = 0; i < 10; i++) {
    const rad = i % 2 === 0 ? r : r * 0.46;
    const a = -Math.PI / 2 + (i * Math.PI) / 5;
    const x = cx + Math.cos(a) * rad;
    const y = cy + Math.sin(a) * rad;
    if (i === 0) ctx.moveTo(x, y);
    else ctx.lineTo(x, y);
  }
  ctx.closePath();
  fillInked(ctx, color, Math.max(3, r * 0.14));
}

/** A four-point sparkle with a bright core. */
function sparkleShape(ctx, cx, cy, r) {
  ctx.beginPath();
  ctx.moveTo(cx, cy - r);
  ctx.quadraticCurveTo(cx + r * 0.18, cy - r * 0.18, cx + r, cy);
  ctx.quadraticCurveTo(cx + r * 0.18, cy + r * 0.18, cx, cy + r);
  ctx.quadraticCurveTo(cx - r * 0.18, cy + r * 0.18, cx - r, cy);
  ctx.quadraticCurveTo(cx - r * 0.18, cy - r * 0.18, cx, cy - r);
  ctx.closePath();
  fillInked(ctx, '#ffe08a', Math.max(2.5, r * 0.16));
  dot(ctx, cx, cy, Math.max(1.4, r * 0.16), '#ffffff');
}

const PAINTERS = {
  moon,
  sun,
  leaf,
  hat,
  sock,
  eyes,
  star,
  twinkle,
  flower,
  apple,
  berry,
  wave,
  ball,
  palette,
  sparkle,
  scales,
  digits,
  ear,
  book,
};

export function hasIconPicture(name) {
  return Object.prototype.hasOwnProperty.call(PAINTERS, name);
}

/**
 * Paint one icon into a 128 px box at (cx, cy). Unknown names paint a star, so
 * a data mistake can never leave a child with an empty pad.
 */
export function paintIcon(ctx, name, size = 148, cx = 128, cy = 134) {
  ctx.save();
  const k = size / 128;
  ctx.translate(cx, cy);
  ctx.scale(k, k);
  ctx.translate(-64, -64);
  const painter = PAINTERS[name];
  if (painter) painter(ctx);
  else starShape(ctx, 64, 60, 42, '#ffd45e');
  ctx.restore();
}
