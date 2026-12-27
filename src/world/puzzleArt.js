/**
 * The art for world-embedded puzzles: standing stones that carry a word, a
 * number or a friend's face, and the thing in the world they change — a bramble
 * curtain, a sunken crossing, a sleeping rune path.
 *
 * Everything here is authored geometry from the same families as the islands
 * (flat-shaded stone, moss, vines, paper-lantern light) so a puzzle reads as part
 * of the place, never as a UI element parked in it.
 */

import * as THREE from 'three';
import { glyphTexture, makeSprite } from './textures.js';
import { traceGuide, tracePointAt } from '../game/trace.js';
import { SUNDIAL_GATE_SIDE, SUNDIAL_MARKS, SUNDIAL_POCKET } from '../game/sundial.js';
import { mergeStatic } from './staticMerge.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
import { mulberry32, lerp, smoothstep } from '../engine/utils.js';
import { reshuffledSlots } from '../game/choiceShuffle.js';

const _tmpVec = new THREE.Vector3();

const STATE_COLORS = {
  sleep: 0xb9a6d8,
  active: 0xffc94b,
  correct: 0x8dffd0,
  wrong: 0xff8fa3,
  dim: 0x8f97b8,
};

function mat(color, { rough = 0.9, emissive = 0x000000, emissiveIntensity = 1 } = {}) {
  return new THREE.MeshStandardMaterial({
    color,
    roughness: rough,
    metalness: 0.02,
    flatShading: true,
    emissive,
    emissiveIntensity,
  });
}

/**
 * One standing stone with a face a child can read from a few metres. It turns to
 * face the player like a friendly signpost, but it is planted in the ground with
 * a mossy foot and a ring of chipped stones.
 */
function buildChoiceStone(choice, accent, simple = false) {
  const group = new THREE.Group();
  const stoneMat = mat(0x8a86a8);
  const mossMat = mat(0x5f9c74, { rough: 0.98 });

  if (simple) {
    // B-18: the story stones are a low rune pedestal, not a full standing sign.
    // The face is still exactly the same size and height, so aiming and reading
    // are unchanged, but four stones cost four draws instead of eleven each.
    const base = new THREE.Mesh(new THREE.CylinderGeometry(0.62, 0.76, 1.0, 7), stoneMat);
    base.position.y = 0.5;
    group.add(base);
    const rim = new THREE.Mesh(new THREE.TorusGeometry(0.54, 0.07, 6, 20), mat(0x8dffd0, { rough: 0.4 }));
    rim.rotation.x = Math.PI / 2;
    rim.position.set(0, 1.02, 0.18);
    group.add(rim);
  } else {
    const foot = new THREE.Mesh(new THREE.CylinderGeometry(0.62, 0.78, 0.24, 7), stoneMat);
    foot.position.y = 0.12;
    group.add(foot);
    const chipMat = mat(0x77739a);
    for (let i = 0; i < 4; i++) {
      const a = (i / 4) * Math.PI * 2 + 0.5;
      const chip = new THREE.Mesh(new THREE.DodecahedronGeometry(0.16 + (i % 2) * 0.05, 0), chipMat);
      chip.position.set(Math.cos(a) * 0.7, 0.14, Math.sin(a) * 0.7);
      chip.scale.set(1, 0.7, 1);
      chip.rotation.y = a;
      group.add(chip);
    }

    const slab = new THREE.Mesh(new THREE.CylinderGeometry(0.42, 0.56, 1.9, 5), stoneMat);
    slab.position.y = 1.16;
    slab.rotation.y = 0.32;
    group.add(slab);
    const cap = new THREE.Mesh(new THREE.DodecahedronGeometry(0.46, 0), mossMat);
    cap.position.y = 2.1;
    cap.scale.set(1, 0.5, 1);
    group.add(cap);

    // A pale stone frame holds a slate inset: the same carved-sign language as
    // the learning boards, and enough contrast for a cream word at distance.
    const frame = new THREE.Mesh(new THREE.BoxGeometry(2.02, 2.02, 0.2), mat(0xb6b0cc, { rough: 0.8 }));
    frame.position.set(0, 1.32, 0.42);
    group.add(frame);
    const plaque = new THREE.Mesh(new THREE.BoxGeometry(1.68, 1.68, 0.12), mat(0x2f3a5e, { rough: 0.55 }));
    plaque.position.set(0, 1.32, 0.55);
    group.add(plaque);
    const trim = new THREE.Mesh(new THREE.TorusGeometry(0.9, 0.035, 6, 26), mat(0x8dffd0, { rough: 0.4 }));
    trim.position.set(0, 1.32, 0.62);
    group.add(trim);
  }
  const faceMat = new THREE.MeshBasicMaterial({
    map: glyphTexture(choice.glyph),
    transparent: true,
    depthWrite: false,
  });
  const face = new THREE.Mesh(new THREE.PlaneGeometry(1.6, 1.6), faceMat);
  face.position.set(0, 1.32, 0.63);
  face.renderOrder = 3;
  group.add(face);

  const glow = makeSprite(STATE_COLORS.sleep, 2.6, 0.06);
  glow.position.set(0, 1.35, 0.4);
  group.add(glow);

  const stone = {
    id: choice.id,
    choice,
    group,
    state: 'sleep',
    face,
    faceMat,
    glow,
    shake: 0,
    pop: 0,
    accent,
    slotPosition: null,
    moveFrom: null,
    moveTime: 1,
    moveTo(position) {
      this.moveFrom = this.group.position.clone();
      this.slotPosition.copy(position);
      this.baseY = position.y;
      this.moveTime = 0;
    },
    setState(next) {
      if (this.state === next) return;
      this.state = next;
      if (next === 'wrong') this.shake = 1;
      if (next === 'correct') this.pop = 1;
      const color = STATE_COLORS[next] ?? STATE_COLORS.sleep;
      this.glow.material.color.setHex(color);
      this.faceMat.opacity = next === 'dim' ? 0.16 : next === 'sleep' ? 0.62 : 1;
    },
    /** B-18: the story tree changes the four letter/word/number faces each
     *  page, while the four stones stay in the same places in the world. */
    setGlyph(glyph) {
      if (!glyph) return;
      const old = this.faceMat.map;
      this.faceMat.map = glyphTexture(glyph);
      this.faceMat.needsUpdate = true;
      old?.dispose();
    },
    worldPoint(out = new THREE.Vector3()) {
      this.group.updateWorldMatrix(true, false);
      const point = this.group.getWorldPosition(out);
      return point.setY(point.y + 1.35);
    },
    update(dt, time, camera, calm) {
      const g = this.group;
      if (this.moveTime < 1 && this.moveFrom) {
        this.moveTime = Math.min(1, this.moveTime + dt / 0.7);
        const t = smoothstep(0, 1, this.moveTime);
        g.position.x = lerp(this.moveFrom.x, this.slotPosition.x, t);
        g.position.z = lerp(this.moveFrom.z, this.slotPosition.z, t);
        g.position.y = lerp(this.moveFrom.y, this.baseY, t) + (calm ? 0 : Math.sin(t * Math.PI) * 0.22);
      } else if (this.slotPosition) {
        g.position.set(this.slotPosition.x, this.baseY, this.slotPosition.z);
      }
      if (camera) {
        // g.position is island-local; the camera is in world space. Use the
        // true world position or the stone faces the wrong way.
        const world = g.getWorldPosition(_tmpVec);
        g.rotation.y = Math.atan2(camera.position.x - world.x, camera.position.z - world.z);
      }
      // A waking stone leans toward the player and breathes; a dim one lies low.
      const awake = this.state === 'active' || this.state === 'correct';
      const targetScale = this.state === 'dim' ? 0.9 : this.state === 'sleep' ? 0.97 : 1;
      const bob = awake && !calm ? Math.sin(time * 1.6 + g.position.x) * 0.035 : 0;
      this.pop = Math.max(0, this.pop - dt * 2);
      g.scale.setScalar(targetScale + this.pop * 0.06);
      g.position.y += bob;
      if (this.shake > 0) {
        this.shake = Math.max(0, this.shake - dt * 1.8);
        g.rotation.z = Math.sin(time * 40) * this.shake * 0.06;
      } else {
        g.rotation.z = 0;
      }
      const pulse = 0.5 + 0.5 * Math.sin(time * 2.4 + g.position.z);
      this.glow.material.opacity = this.state === 'active' ? 0.16 + pulse * 0.14
        : this.state === 'correct' ? 0.5 + pulse * 0.1
          : this.state === 'dim' ? 0.02 : 0.05;
    },
  };
  stone.baseY = group.position.y;
  stone.setState('sleep');
  return stone;
}

/** A short bramble curtain that can curl away when its word is read. */
function buildBramble(width = 4.6, height = 3.8, accent = 0x8dffd0) {
  const group = new THREE.Group();
  const rng = mulberry32(3611);
  const vineMat = mat(0x5b4a6e, { rough: 0.92 });
  const vines = [];
  for (let i = 0; i < 8; i++) {
    const t = (i / 7) * 2 - 1;
    const h = height - 0.3 + rng() * 0.5;
    const vine = new THREE.Mesh(new THREE.CylinderGeometry(0.055, 0.085, h, 5), vineMat);
    vine.position.set(t * (width / 2 - 0.1), h / 2, 0.1);
    vine.userData.h = h;
    vine.rotation.z = t * 0.16 + (rng() - 0.5) * 0.08;
    group.add(vine);
    vines.push(vine);
  }
  const leaves = [];
  for (let i = 0; i < 34; i++) {
    const leaf = new THREE.Mesh(
      new THREE.IcosahedronGeometry(0.14 + rng() * 0.13, 0),
      mat(i % 5 === 0 ? 0x7f6396 : 0x4f7f74, { rough: 0.95 })
    );
    leaf.position.set((rng() * 2 - 1) * (width / 2 - 0.1), 0.4 + rng() * (height - 1), (rng() - 0.5) * 0.5);
    leaf.rotation.set(rng() * 3, rng() * 3, rng() * 3);
    leaf.scale.set(1.25, 0.4, 0.9);
    group.add(leaf);
    leaves.push(leaf);
  }
  const buds = [];
  for (const side of [-1, 1]) {
    const bud = new THREE.Mesh(
      new THREE.SphereGeometry(0.16, 10, 8),
      mat(accent, { emissive: accent, emissiveIntensity: 0.5, rough: 0.5 })
    );
    bud.scale.set(1, 1.35, 1);
    bud.position.set(side * (width / 2 - 0.5), height * 0.62 + rng() * 0.3, 0.25);
    group.add(bud);
    buds.push(bud);
  }
  return { group, vines, leaves, buds };
}

function buildBrambleThicket(width, height, accent, rng) {
  const group = new THREE.Group();
  for (let i = 0; i < 7; i++) {
    const t = (i / 6) * 2 - 1;
    const mound = new THREE.Mesh(
      new THREE.DodecahedronGeometry(0.9 + rng() * 0.5, 0),
      mat(i % 3 === 0 ? 0x4f7f74 : 0x5b6f8e)
    );
    mound.position.set(t * width * 0.45, 0.55 + rng() * 0.6, (rng() - 0.5) * 1.1);
    mound.scale.set(1.2, 1.1 + rng() * 0.7, 1);
    group.add(mound);
  }
  for (let i = 0; i < 10; i++) {
    const leaf = new THREE.Mesh(
      new THREE.IcosahedronGeometry(0.2 + rng() * 0.16, 0),
      mat(i % 4 === 0 ? 0x7f6396 : 0x4f7f74)
    );
    leaf.position.set((rng() - 0.5) * width, 0.9 + rng() * (height - 1), (rng() - 0.5) * 0.9);
    leaf.scale.set(1.3, 0.4, 0.9);
    leaf.rotation.set(rng() * 2, rng() * 3, rng() * 2);
    group.add(leaf);
  }
  const bud = new THREE.Mesh(new THREE.SphereGeometry(0.16, 8, 6), mat(accent, { emissive: accent, emissiveIntensity: 0.6 }));
  bud.position.set(width * 0.18, height * 0.7, 0.5);
  group.add(bud);
  return group;
}

/** A ring of hedge or moonflower that makes a pocket a real place, not a backdrop. */
function buildPocketRing(island, def, style, accent, rng) {
  const group = new THREE.Group();
  const pocket = def.pocket;
  if (!pocket) return group;
  const cy = island.heightAtLocal(pocket.x, pocket.z);
  const gateAngle = Math.atan2(def.at.x - pocket.x, def.at.z - pocket.z);
  const segments = style === 'moon' ? 16 : 18;
  for (let i = 0; i < segments; i++) {
    const a = (i / segments) * Math.PI * 2;
    let delta = Math.abs(((a - gateAngle + Math.PI * 3) % (Math.PI * 2)) - Math.PI);
    if (delta < 0.34) continue;
    const r = pocket.r + 0.4;
    const x = pocket.x + Math.sin(a) * r;
    const z = pocket.z + Math.cos(a) * r;
    const y = island.heightAtLocal(x, z);
    if (style === 'cove') {
      const coral = new THREE.Group();
      const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.16, 0.26, 1.4, 6), mat(0xffb3c9, { rough: 0.7 }));
      stem.position.y = 0.7;
      coral.add(stem);
      for (let b = 0; b < 3; b++) {
        const arm = new THREE.Mesh(new THREE.CylinderGeometry(0.09, 0.13, 0.9, 5), mat(b % 2 ? 0xff9ec4 : 0xffd0c0, { rough: 0.7 }));
        arm.position.set((b - 1) * 0.35, 1.35 + b * 0.12, 0);
        arm.rotation.z = (b - 1) * 0.45;
        coral.add(arm);
        const tip = new THREE.Mesh(new THREE.IcosahedronGeometry(0.14, 0), mat(0x9ffff0, { emissive: 0x5fe0c0, emissiveIntensity: 0.45 }));
        tip.position.set((b - 1) * 0.55, 1.8 + b * 0.12, 0);
        coral.add(tip);
      }
      // 616: the rock sat on the coral stem and cut it in 6 roof crossings. It
      // now rests at the stem's foot on the outward side (local +z, radial),
      // clear of the stem and of the neighbouring corals' arms.
      const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(0.7, 0), mat(0x8bbfc4));
      rock.position.set(0, 0.3, 1.0);
      rock.scale.set(1, 0.55, 1);
      coral.add(rock);
      coral.position.set(x, y, z);
      coral.rotation.y = a;
      group.add(coral);
    } else if (style === 'moon') {
      const bush = new THREE.Group();
      const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.06, 0.09, 1.9, 5), mat(0x4c6b86));
      stem.position.y = 0.95;
      bush.add(stem);
      const bloom = new THREE.Mesh(
        new THREE.IcosahedronGeometry(0.42, 0),
        mat(0xffe3f1, { emissive: 0xffb7d6, emissiveIntensity: 0.5, rough: 0.6 })
      );
      bloom.position.y = 1.95;
      bloom.scale.set(1.2, 0.75, 1.2);
      bush.add(bloom);
      const leaf = new THREE.Mesh(new THREE.IcosahedronGeometry(0.3, 0), mat(0x6bb89a));
      leaf.position.set(0.3, 1.1, 0.05);
      leaf.scale.set(1.2, 0.3, 0.7);
      bush.add(leaf);
      bush.position.set(x, y, z);
      group.add(bush);
    } else {
      const mound = buildBrambleThicket(3.1, 2.2, accent, rng);
      mound.position.set(x, y, z);
      mound.rotation.y = a;
      group.add(mound);
    }
  }
  // The inside: a soft floor, a seat or moonwell, and flowers that only exist
  // once a child can walk in.
  const floor = new THREE.Mesh(
    new THREE.CircleGeometry(pocket.r - 0.6, 28),
    new THREE.MeshStandardMaterial({ color: style === 'moon' ? 0x6fa89a : 0x7fbf79, roughness: 0.95 })
  );
  floor.rotation.x = -Math.PI / 2;
  floor.position.set(pocket.x, cy + 0.06, pocket.z);
  group.add(floor);
  const centre = new THREE.Group();
  centre.position.set(pocket.x + Math.sin(gateAngle) * 1.2, cy, pocket.z + Math.cos(gateAngle) * 1.2);
  if (style === 'cove') {
    const pool = new THREE.Mesh(
      new THREE.CircleGeometry(pocket.r * 0.62, 30),
      new THREE.MeshStandardMaterial({ color: 0x63d6e8, roughness: 0.12, metalness: 0.08, transparent: true, opacity: 0.88 })
    );
    pool.rotation.x = -Math.PI / 2;
    pool.position.y = 0.26;
    centre.add(pool);
    for (let i = 0; i < 4; i++) {
      const a = (i / 4) * Math.PI * 2 + 0.5;
      const pearl = new THREE.Mesh(new THREE.SphereGeometry(0.12, 8, 6), mat(0xfff1c8, { emissive: 0xffd166, emissiveIntensity: 0.7 }));
      pearl.position.set(Math.cos(a) * pocket.r * 0.4, 0.38, Math.sin(a) * pocket.r * 0.4);
      centre.add(pearl);
    }
  } else if (style === 'moon') {
    const well = new THREE.Mesh(new THREE.CylinderGeometry(1.1, 1.2, 0.4, 12), mat(0x8b87aa));
    well.position.y = 0.2;
    centre.add(well);
    const water = new THREE.Mesh(
      new THREE.CircleGeometry(1.02, 26),
      new THREE.MeshStandardMaterial({ color: 0xbfe6ff, roughness: 0.1, metalness: 0.1, transparent: true, opacity: 0.85 })
    );
    water.rotation.x = -Math.PI / 2;
    water.position.y = 0.43;
    centre.add(water);
    const moon = new THREE.Mesh(new THREE.IcosahedronGeometry(0.24, 1), mat(0xfff1c8, { emissive: 0xffd166, emissiveIntensity: 1.1 }));
    moon.position.y = 1.1;
    moon.scale.set(1, 1, 0.55);
    centre.add(moon);
    const light = makeSprite(0xffe6b0, 3.6, 0.34);
    light.position.y = 1.1;
    centre.add(light);
  } else {
    const seat = new THREE.Mesh(new THREE.BoxGeometry(2.1, 0.3, 0.7), mat(0x8b87aa));
    seat.position.y = 0.55;
    centre.add(seat);
    for (const side of [-1, 1]) {
      const leg = new THREE.Mesh(new THREE.CylinderGeometry(0.16, 0.2, 0.55, 5), mat(0x77739a));
      leg.position.set(side * 0.8, 0.27, 0);
      centre.add(leg);
    }
    const marker = new THREE.Mesh(new THREE.DodecahedronGeometry(0.5, 0), mat(0x9a96b8));
    marker.position.set(0, 0.35, -1.1);
    marker.scale.set(1, 0.7, 1);
    centre.add(marker);
  }
  group.add(centre);
  for (let i = 0; i < 12; i++) {
    const a = (i / 12) * Math.PI * 2 + 0.4;
    const rr = pocket.r * 0.55;
    const x = pocket.x + Math.cos(a) * rr;
    const z = pocket.z + Math.sin(a) * rr;
    const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.02, 0.03, 0.5, 4), mat(0x4f9a6a));
    stem.position.set(x, island.heightAtLocal(x, z) + 0.25, z);
    group.add(stem);
    const bloom = new THREE.Mesh(
      new THREE.IcosahedronGeometry(0.11, 0),
      mat(style === 'moon' ? 0xd8c7ff : 0xffd8a8, { emissive: style === 'moon' ? 0x8f6cf0 : 0xffb86b, emissiveIntensity: 0.55 })
    );
    bloom.position.set(x, island.heightAtLocal(x, z) + 0.52, z);
    group.add(bloom);
  }
  return group;
}

/** A curtain of pale moth wings for the hollow's moonword. */
function buildMothCurtain(width, height) {
  const group = new THREE.Group();
  const rng = mulberry32(9021);
  const wings = [];
  // A shimmering veil behind the wings, so the curtain reads as a curtain and
  // its lifting is unmistakable from the path.
  const veil = new THREE.Mesh(
    new THREE.PlaneGeometry(width * 0.92, height * 0.82),
    new THREE.MeshBasicMaterial({ color: 0xffe6b0, transparent: true, opacity: 0.13, side: THREE.DoubleSide, depthWrite: false })
  );
  veil.position.set(0, height * 0.45, 0.05);
  veil.renderOrder = 2;
  group.add(veil);
  for (let i = 0; i < 34; i++) {
    const wing = new THREE.Mesh(
      new THREE.IcosahedronGeometry(0.24 + rng() * 0.18, 0),
      mat(i % 3 === 0 ? 0xfff1d0 : 0xd8c7ff, { emissive: 0xffd9a0, emissiveIntensity: 0.45, rough: 0.7 })
    );
    wing.position.set((rng() * 2 - 1) * (width / 2 - 0.25), 0.5 + rng() * (height - 1), (rng() - 0.5) * 0.5);
    wing.scale.set(1.7, 0.34, 0.9);
    wing.rotation.set(rng() * 2, rng() * 3, rng() * 2);
    group.add(wing);
    wings.push(wing);
  }
  const glow = makeSprite(0xffe6b0, 3.2, 0.16);
  glow.position.set(0, height * 0.55, 0.5);
  group.add(glow);
  return { group, wings };
}

function buildVeilGate(island, def, accent) {
  const root = new THREE.Group();
  const moon = def.veil === 'moths';
  const stoneMat = mat(moon ? 0x9d96c8 : 0x8b87aa);
  const cluster = new THREE.Group();
  cluster.position.set(def.at.x, island.heightAtLocal(def.at.x, def.at.z), def.at.z);
  // Face the way a child arrives, so the curtain reads across the path.
  cluster.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(cluster);

  for (const side of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.42, 0.58, 4.3, 6), stoneMat);
    post.position.set(side * 2.5, 2.15, 0);
    post.rotation.z = side * 0.05;
    cluster.add(post);
    const foot = new THREE.Mesh(new THREE.DodecahedronGeometry(0.6, 0), mat(moon ? 0x8780b4 : 0x77739a));
    foot.position.set(side * 2.5, 0.2, 0);
    foot.scale.set(1.1, 0.5, 1.1);
    cluster.add(foot);
    const moss = new THREE.SphereGeometry(0.3, 8, 6);
    const tuft = new THREE.Mesh(moss, mat(moon ? 0x5f7f9c : 0x5f9c74));
    tuft.position.set(side * 2.5, 0.55, 0.35);
    tuft.scale.set(1.2, 0.4, 1);
    cluster.add(tuft);
  }
  const lintel = new THREE.Mesh(new THREE.CylinderGeometry(0.34, 0.34, 5.9, 6), stoneMat);
  lintel.position.y = 4.35;
  lintel.rotation.z = Math.PI / 2;
  cluster.add(lintel);
  const capstone = new THREE.Mesh(new THREE.DodecahedronGeometry(0.55, 0), mat(moon ? 0xb6b0d8 : 0x9a96b8));
  // 616: the capstone sat with its base 0.32 m inside the lintel top, and the
  // stage dressing then stands a stone slab on the capstone's footprint that
  // crossed the lintel and posts in a roof row. The capstone was raised to
  // y 5.03 so the slab cleared them; 617 measured the gap it left: 7.7 cm
  // above the lintel top (lintel top 5.040, capstone base 5.117 world, Grove
  // and Hollow both). It is now seated: lower by 7.2 cm (5.03 -> 4.958), so
  // the base sits 5 mm above the lintel top and still touches nothing.
  capstone.position.y = 4.958;
  capstone.scale.set(1.8, 0.6, 1);
  cluster.add(capstone);

  const curtain = moon ? buildMothCurtain(4.6, 3.7) : buildBramble(4.7, 3.7, accent);
  const curtainGroup = curtain.group;
  curtainGroup.position.y = 0.05;
  cluster.add(curtainGroup);

  const glint = makeSprite(moon ? 0xffe6b0 : accent, 3.4, 0.1);
  glint.position.set(0, 2.2, 0.6);
  cluster.add(glint);
  mergeStatic(cluster, { keep: [curtainGroup], tag: 'gate-stone-static' });

  // The place the gate was hiding: a real pocket with its own floor, flowers and
  // a seat or moonwell. A hedge/moonflower ring surrounds it, so the curtain is
  // the only way in.
  const rng = mulberry32(moon ? 7127 : 3612);
  const pocket = buildPocketRing(island, def, moon ? 'moon' : 'bramble', accent, rng);
  mergeStatic(pocket, { tag: 'pocket-static' });
  root.add(pocket);

  let retract = 0;
  let target = 0;
  const blockPlayer = (pos) => {
    if (solved || !def.pocket) return null;
    const ox = island.zone.origin.x + def.pocket.x;
    const oz = island.zone.origin.z + def.pocket.z;
    const dx = pos.x - ox;
    const dz = pos.z - oz;
    const d = Math.hypot(dx, dz);
    const r = def.pocket.r - 0.5;
    if (d >= r) return null;
    // Dead centre has no outward direction; push toward the gate instead.
    if (d < 0.01) {
      const gx = def.at.x - def.pocket.x;
      const gz = def.at.z - def.pocket.z;
      const gl = Math.hypot(gx, gz) || 1;
      return { x: ox + (gx / gl) * r, z: oz + (gz / gl) * r };
    }
    const scale = r / d;
    return { x: ox + dx * scale, z: oz + dz * scale };
  };
  let solved = false;

  return {
    group: root,
    glint,
    blockPlayer,
    open(animate) {
      solved = true;
      target = 1;
      if (!animate) retract = 1;
      if (retract >= 1) curtainGroup.visible = false;
    },
    update(dt, time, calm) {
      if (retract !== target) {
        retract = Math.min(target, retract + dt * 0.85);
        curtainGroup.visible = retract < 1;
        const ease = retract * retract;
        curtainGroup.scale.set(1 + ease * 0.1, Math.max(0.02, 1 - ease), 1);
        curtainGroup.position.y = 0.05 - ease * 0.5;
        if (!moon) for (const bud of curtain.buds) bud.material.emissiveIntensity = 0.5 + ease * 1.2;
      }
      const pulse = calm ? 0.5 : 0.5 + 0.5 * Math.sin(time * 1.5);
      glint.material.opacity = target > 0 ? 0.1 + pulse * 0.05 : 0.06 + pulse * 0.06;
      glint.material.color.setHex(target > 0 ? (moon ? 0xffe6b0 : 0x8dffd0) : accent);
      const size = target > 0 ? 5.2 : 3.4;
      glint.scale.set(size, size * 0.8, 1);
    },
  };
}

function buildCountCrossing(island, def, accent, palette) {
  const root = new THREE.Group();
  const base = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  // A brook: one soft disc with a pale shallow ring, so it reads as water at a
  // glance and never as a hole in the world.
  const water = new THREE.Mesh(new THREE.CircleGeometry(5.1, 40), new THREE.MeshStandardMaterial({
    color: 0x4aa9d8,
    roughness: 0.16,
    metalness: 0.12,
    transparent: true,
    opacity: 0.82,
  }));
  water.rotation.x = -Math.PI / 2;
  water.position.y = 0.34;
  base.add(water);
  const shallow = new THREE.Mesh(new THREE.RingGeometry(3.4, 5.05, 40), new THREE.MeshBasicMaterial({
    color: 0xffffff, transparent: true, opacity: 0.14, side: THREE.DoubleSide, depthWrite: false,
  }));
  shallow.rotation.x = -Math.PI / 2;
  shallow.position.y = 0.37;
  base.add(shallow);

  const rng = mulberry32(4721);
  for (let i = 0; i < 12; i++) {
    const a = (i / 12) * Math.PI * 2 + rng() * 0.2;
    const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(0.28 + rng() * 0.2, 0), mat(i % 2 ? 0x7d88a8 : 0x8d96b4));
    rock.position.set(Math.cos(a) * 5.05, 0.38, Math.sin(a) * 5.05);
    rock.scale.set(1, 0.55, 1);
    rock.rotation.y = a;
    base.add(rock);
  }

  // Six lily flowers: the countable group. Big and spaced enough to count with a
  // finger, and they bob very gently.
  const lilies = [];
  const spots = [
    [-2.1, 1.2], [-0.6, 2.1], [1.3, 2.0], [2.4, 0.9], [1.1, -0.9], [-1.1, -1.4],
  ];
  for (let i = 0; i < spots.length; i++) {
    const lily = new THREE.Group();
    const pad = new THREE.Mesh(new THREE.CylinderGeometry(0.4, 0.42, 0.05, 9), mat(0x5aa87a, { rough: 0.8 }));
    lily.add(pad);
    for (let p = 0; p < 5; p++) {
      const a = (p / 5) * Math.PI * 2;
      const petal = new THREE.Mesh(new THREE.IcosahedronGeometry(0.12, 0), mat(0xffe3f1, { emissive: 0xffb7d6, emissiveIntensity: 0.35, rough: 0.6 }));
      petal.position.set(Math.cos(a) * 0.18, 0.09, Math.sin(a) * 0.18);
      petal.scale.set(1, 0.5, 0.7);
      lily.add(petal);
    }
    const heart = new THREE.Mesh(new THREE.SphereGeometry(0.07, 8, 6), mat(0xffd166, { emissive: 0xffb86b, emissiveIntensity: 0.9 }));
    heart.position.y = 0.12;
    lily.add(heart);
    lily.position.set(spots[i][0], 0.41, spots[i][1]);
    base.add(lily);
    lilies.push(lily);
  }

  // The crossing itself: five stones asleep below the waterline.
  const stones = [];
  for (let i = 0; i < 5; i++) {
    const stone = new THREE.Mesh(new THREE.CylinderGeometry(0.55, 0.68, 0.26, 7), mat(i % 2 ? 0x9aa2bd : 0x8b93b0));
    const z = -2.4 + i * 1.35;
    stone.position.set(0.2 - i * 0.06, -1.35, z);
    stone.userData.restY = -1.35;
    stone.userData.riseY = 0.5 + (i % 2) * 0.05;
    stone.rotation.y = 0.4 * i;
    base.add(stone);
    stones.push(stone);
  }

  // A lookout on the far bank: a small lantern post and two reeds.
  const post = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.1, 2.2, 5), mat(0x6b5a4a));
  post.position.set(-1.6, 1.1, 3.4);
  base.add(post);
  const lantern = new THREE.Mesh(new THREE.SphereGeometry(0.22, 10, 8), mat(0xffe6b0, { emissive: 0xffc56b, emissiveIntensity: 0.9, rough: 0.4 }));
  lantern.scale.y = 1.35;
  lantern.position.set(-1.6, 2.3, 3.4);
  base.add(lantern);

  let risen = 0;
  let target = 0;
  return {
    group: root,
    water,
    // Counting progress: each number the child zaps raises one more stone.
    applyStep(count) {
      target = Math.max(0, Math.min(stones.length, count)) / stones.length;
    },
    // Risen stones are solid ground; the water around them is not.
    surfaceAt(wx, wz) {
      const dx = wx - (island.zone.origin.x + def.at.x);
      const dz = wz - (island.zone.origin.z + def.at.z);
      const cos = Math.cos(base.rotation.y);
      const sin = Math.sin(base.rotation.y);
      const lx = dx * cos - dz * sin;
      const lz = dx * sin + dz * cos;
      for (const stone of stones) {
        if (stone.position.y < 0.2) continue;
        if (Math.hypot(lx - stone.position.x, lz - stone.position.z) <= 0.95) {
          return gy + stone.position.y + 0.13;
        }
      }
      return null;
    },
    open(animate) {
      target = 1;
      if (!animate) risen = 1;
    },
    update(dt, time, calm) {
      if (risen !== target) risen = Math.min(target, risen + dt * 0.75);
      stones.forEach((stone, i) => {
        const local = Math.max(0, Math.min(1, risen * 1.6 - i * 0.12));
        const ease = local * local * (3 - 2 * local);
        stone.position.y = stone.userData.restY + (stone.userData.riseY - stone.userData.restY) * ease;
      });
      lilies.forEach((lily, i) => {
        lily.position.y = 0.41 + (calm ? 0 : Math.sin(time * 1.1 + i * 1.3) * 0.03);
      });
    },
  };
}

/**
 * The Hollow Word Tree — the second blending station. The Sound Arch stands
 * back and lifts a shelf; this old tree is a door. Each sound the child zaps in
 * order lights one pane of bark-glass and paints its letter, and when the word
 * is whole the door swings inward and the hollow fills with warm light. The
 * reward is a place the child can walk into, not a ledge overhead.
 */
// 617: one crown clump as a rosette of 12 pointed leaf blades (two rings:
// seven drooping, five lifted) merged into one mesh. Every blade stays inside
// `radius` of the clump centre, the same sphere the 616 icosahedron filled, so
// the clump clears the trunk and its neighbours exactly as before.
// 619: the octahedron blades read as star-shaped spikes. Each blade is now a
// broad, soft rounded leaf (icosahedron, aspect near 1.3:1) so neighbours
// overlap into one clump; an inner ring of five smaller lifted leaves and a
// centre bud close the middle. Still one mesh per clump, still inside the
// same `radius` sphere (outer reach 0.98 radius). 13 leaves x 20 tris = 260
// tris per clump, 1,300 for the five clumps (617: 480).
function leafClumpGeometry(radius) {
  const leaves = [];
  const layers = [
    { n: 7, tilt: 0.52, a: 0.26, w: 0.52, t: 0.10, len: 0.78, turn: 0 },
    { n: 5, tilt: -0.38, a: 0.10, w: 0.40, t: 0.09, len: 0.62, turn: 0.45 },
  ];
  for (const layer of layers) {
    for (let k = 0; k < layer.n; k += 1) {
      const phi = (k / layer.n) * Math.PI * 2 + layer.turn;
      const leaf = new THREE.IcosahedronGeometry(1, 0);
      leaf.scale(layer.w * radius, layer.t * radius, layer.len * radius);
      leaf.rotateX(layer.tilt);
      leaf.rotateY(phi);
      const d = new THREE.Vector3(0, 0, 1)
        .applyEuler(new THREE.Euler(layer.tilt, phi, 0, 'YXZ'))
        .multiplyScalar(layer.a * radius);
      leaf.translate(d.x, d.y, d.z);
      leaves.push(leaf);
    }
  }
  const bud = new THREE.IcosahedronGeometry(1, 0);
  bud.scale(0.34 * radius, 0.26 * radius, 0.30 * radius);
  leaves.push(bud);
  return mergeGeometries(leaves, false);
}

function buildHollowWordTree(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const bark = mat(0x6b5741, { rough: 0.95 });
  const barkDark = mat(0x4f3f2e, { rough: 1 });

  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(2.15, 2.6, 6.4, 10), bark);
  trunk.position.y = 3.2;
  base.add(trunk);

  // Roots, so the tree belongs to the world instead of sitting on it.
  for (let i = 0; i < 6; i += 1) {
    const a = (i / 6) * Math.PI * 2 + 0.3;
    const rootStem = new THREE.Mesh(new THREE.CylinderGeometry(0.16, 0.34, 1.5, 5), barkDark);
    rootStem.position.set(Math.cos(a) * 2.1, 0.45, Math.sin(a) * 2.1);
    rootStem.rotation.z = Math.cos(a) * 0.5;
    rootStem.rotation.x = -Math.sin(a) * 0.5;
    base.add(rootStem);
  }

  // The hollow and its door, on the face turned toward the arrival path.
  const hollow = new THREE.Mesh(
    new THREE.CircleGeometry(1.45, 20),
    new THREE.MeshBasicMaterial({ color: 0x2a1d12 }),
  );
  hollow.position.set(0, 1.95, 2.02);
  hollow.visible = false;
  base.add(hollow);

  const doorPivot = new THREE.Group();
  doorPivot.position.set(-1.5, 1.95, 2.1);
  base.add(doorPivot);
  const door = new THREE.Mesh(new THREE.BoxGeometry(3.0, 3.0, 0.16), mat(0x7a6349, { rough: 0.9 }));
  door.position.set(1.5, 0, 0);
  doorPivot.add(door);
  const ring = new THREE.Mesh(
    new THREE.TorusGeometry(0.16, 0.05, 6, 12),
    mat(0xc9a86a, { emissive: 0xc9a86a, emissiveIntensity: 0.2 }),
  );
  ring.position.set(2.6, 0, 0.12);
  doorPivot.add(ring);

  // Three bark-glass panes above the door: the word, one sound at a time.
  const panes = [];
  for (let i = 0; i < 3; i += 1) {
    const frame = new THREE.Mesh(new THREE.TorusGeometry(0.44, 0.08, 6, 14), barkDark);
    // 616: the pane frames sat at z 1.94 inside the trunk side (radius 2.29
    // there) and cut it in 3 roof rows. They now stand just in front of the
    // trunk surface (z 2.32, ring front 2.40), with the glyph faces at 2.44.
    frame.position.set((i - 1) * 1.05, 4.35, 2.32);
    base.add(frame);
    const glyph = def.choices.find((choice) => choice.id === def.sequence[i]);
    const face = new THREE.Mesh(
      new THREE.CircleGeometry(0.38, 16),
      new THREE.MeshBasicMaterial(
        glyph
          ? { map: glyphTexture(glyph.glyph), transparent: true, depthWrite: false }
          : { color: 0xfff0c0 },
      ),
    );
    face.position.set((i - 1) * 1.05, 4.35, 2.44);
    face.visible = false;
    base.add(face);
    panes.push(face);
  }

  // The warmth inside, and fireflies that only exist once it opens.
  const glow = new THREE.Sprite(
    new THREE.SpriteMaterial({ color: 0xffc978, transparent: true, opacity: 0, depthWrite: false }),
  );
  glow.scale.set(3.4, 3.4, 1);
  glow.position.set(0, 2.0, 1.7);
  base.add(glow);
  const motes = [];
  for (let i = 0; i < 8; i += 1) {
    const mote = new THREE.Sprite(
      new THREE.SpriteMaterial({ color: 0xffe3a3, transparent: true, opacity: 0, depthWrite: false }),
    );
    mote.scale.set(0.22, 0.22, 1);
    mote.position.set(Math.sin(i * 2.1) * 1.1, 1.2 + (i % 4) * 0.5, 1.4 + Math.cos(i * 1.4) * 0.4);
    mote.userData.baseY = mote.position.y;
    base.add(mote);
    motes.push(mote);
  }

  // A crown of leaf clumps, taller than the trunk so it reads as a tree.
  // 616: the five clumps (radius 1.35..1.65) sat at 1.15 from the axis on the
  // trunk top (radius 2.15), so they cut each other and the trunk in 62 roof
  // rows. They now stand above the trunk top, the big ones 2.4 from the axis
  // and the small ones 2.95, each clear of the trunk and of its neighbours.
  // 617: bare icosahedrons in a muted sage green read as dark brown rock
  // lumps in the warm Hollow light. Each clump is now a rosette of pointed
  // leaf blades (12 blades, one mesh) inside the same radius, in a brighter
  // green with a little emissive so the warm light does not turn it brown.
  // 621: one mid bright green for the whole crown (was two shades, big clumps
  // 0x4fae3e and small 0x69c94d). The bridging clumps below overlap their
  // neighbours, so all ten clumps share one material and one static batch:
  // the 621 scan showed a new roof-crossing row between the two old colour
  // batches when the ring overlapped them. Emissive stays 0x1e5a16 at 0.36.
  // 625: the main clumps grow (big 1.65 -> 1.78, small 1.35 -> 1.47) so the
  // big and small clumps meet (centres 3.18 m apart, radii sum 3.25 m; before
  // 3.00 m and a V notch at every join).
  const crownMat = mat(0x5cc041, { rough: 0.85, emissive: 0x1e5a16, emissiveIntensity: 0.36 });
  for (let i = 0; i < 5; i += 1) {
    const a = (i / 5) * Math.PI * 2;
    const big = i % 2 === 1;
    const clump = new THREE.Mesh(leafClumpGeometry(big ? 1.78 : 1.47), crownMat);
    const ring = big ? 2.4 : 2.95;
    clump.position.set(Math.cos(a) * ring, 8.1 + (i % 3) * 0.2 + (big ? 0 : 0.05), Math.sin(a) * ring);
    base.add(clump);
  }
  // 621: the five clumps read as five separate clumps with gaps between them.
  // Five bridging clumps at the angles between them (i + 0.5 of 5) sit at
  // radius 2.2 m and height 8.18 m, so each one overlaps the two clumps beside
  // it (centre 1.43 m from a big clump, radius 1.5 + 1.65 m) and the crown
  // reads as one mass. Same leaf rosette (13 leaves x 20 tris = 260 tris each,
  // 1,300 for the ring; crown 2,600 tris, growth +1,300 this pass), same two
  // greens and slight emissive, same low-poly icosahedron facets.
  // 625: the bridges grow 1.5 -> 1.65 to keep overlapping the bigger mains.
  for (let i = 0; i < 5; i += 1) {
    const a = ((i + 0.5) / 5) * Math.PI * 2;
    const bridge = new THREE.Mesh(leafClumpGeometry(1.65), crownMat);
    bridge.position.set(Math.cos(a) * 2.2, 8.18 + (i % 2 ? 0.06 : 0.0), Math.sin(a) * 2.2);
    base.add(bridge);
  }
  // 625: the close-up showed one thin sky slit through the ring just above the
  // trunk top, where the empty centre of the crown showed sky. One central
  // filler clump (radius 1.75 at y 8.25, 260 tris) closes it; y 8.25 keeps
  // the projected top of the crown just inside the 7.5 m frame (top row 14
  // before, row 1 at y 8.35). Same crownMat and one static batch: no new
  // roof-crossing node pair. A filler bigger than 1.3 is deliberate: a mesh
  // under 1.0 m tall and 1.6..9.0 m wide is picked up by StageDressing as a
  // round floor plate and replaced by a stone slab.
  const filler = new THREE.Mesh(leafClumpGeometry(1.75), crownMat);
  filler.position.set(0, 8.25, 0);
  base.add(filler);

  let opened = false;
  let doorSwing = 0;
  let lit = 0;
  return {
    group: root,
    applyStep(step) {
      lit = Math.max(lit, step);
      for (let i = 0; i < panes.length; i += 1) panes[i].visible = i < lit;
    },
    open() {
      opened = true;
      hollow.visible = true;
      this.applyStep(panes.length);
    },
    update(dt, time, camera, calm) {
      const want = opened ? -1.75 : 0;
      if (Math.abs(doorSwing - want) > 0.001) {
        doorSwing += Math.sign(want - doorSwing) * Math.min(Math.abs(want - doorSwing), dt * 1.6);
        doorPivot.rotation.y = doorSwing;
      }
      const target = opened ? 0.85 : 0;
      glow.material.opacity += (target - glow.material.opacity) * Math.min(1, dt * 2);
      const pulse = calm ? 0.6 : 0.6 + 0.4 * Math.sin(time * 1.6);
      glow.scale.setScalar(3.4 + pulse * 0.25);
      for (const [i, mote] of motes.entries()) {
        mote.material.opacity = opened ? 0.55 + 0.35 * Math.sin(time * 1.3 + i) : 0;
        mote.position.y = mote.userData.baseY + (calm || !opened ? 0 : Math.sin(time * 0.8 + i) * 0.2);
      }
    },
  };
}

/**
 * The Twin Spouts — the falls' skip-counting station. The Counting Steps raise
 * flat stones out of a brook; this is a cliff ladder. Five spouts climb a rock
 * face, each fed by two springs. Every second number the child zaps opens one
 * spout; when ten is reached the streams join, the flume fills with light and a
 * little lantern boat sails down into the glowing pool.
 */
function buildSkipSpouts(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const stone = mat(0x8d949c, { rough: 0.95 });
  const stoneDark = mat(0x6d747c, { rough: 1 });

  // A cliff of five shelves, each higher and further right than the last.
  const jets = [];
  const bowls = [];
  for (let i = 0; i < 5; i += 1) {
    const x = (i - 2) * 1.35;
    const y = 1.0 + i * 1.05;
    const shelf = new THREE.Mesh(new THREE.BoxGeometry(1.65, 0.55, 1.5), i % 2 ? stone : stoneDark);
    shelf.position.set(x, y - 0.32, 0.1);
    base.add(shelf);
    const bowl = new THREE.Mesh(
      new THREE.CylinderGeometry(0.42, 0.3, 0.28, 8),
      new THREE.MeshStandardMaterial({
        color: 0xcfeaf6, transparent: true, opacity: 0.55,
        emissive: accent, emissiveIntensity: 0,
      }),
    );
    bowl.position.set(x, y, 0.15);
    base.add(bowl);
    bowls.push(bowl);
    const jet = new THREE.Mesh(
      new THREE.CylinderGeometry(0.07, 0.1, 0.95, 6),
      new THREE.MeshBasicMaterial({ color: 0x9edcff, transparent: true, opacity: 0.9 }),
    );
    jet.position.set(x, y + 0.6, 0.35);
    jet.visible = false;
    base.add(jet);
    jets.push(jet);
  }

  // The flume under the cliff, and the pool it empties into.
  const flume = new THREE.Mesh(new THREE.BoxGeometry(7.2, 0.18, 0.8), mat(0x7a5a3d, { rough: 0.9 }));
  flume.position.set(0.2, 0.62, 0.6);
  base.add(flume);
  const pool = new THREE.Mesh(
    new THREE.CircleGeometry(1.6, 22),
    new THREE.MeshBasicMaterial({ color: 0x7fd0e8 }),
  );
  pool.rotation.x = -Math.PI / 2;
  pool.position.set(4.6, 0.66, 0.9);
  base.add(pool);
  const poolGlow = new THREE.Sprite(
    new THREE.SpriteMaterial({ color: 0x9fe8ff, transparent: true, opacity: 0, depthWrite: false }),
  );
  poolGlow.scale.set(3.6, 3.6, 1);
  poolGlow.position.set(4.6, 0.9, 0.9);
  base.add(poolGlow);

  // A leaf boat that waits at the top of the flume until the count is whole.
  const boat = new THREE.Group();
  const hull = new THREE.Mesh(new THREE.ConeGeometry(0.34, 0.16, 7), mat(0x7fa85a, { rough: 0.8 }));
  hull.rotation.x = Math.PI;
  boat.add(hull);
  const lantern = new THREE.Sprite(
    new THREE.SpriteMaterial({ color: 0xffd27a, transparent: true, opacity: 0.2, depthWrite: false }),
  );
  lantern.scale.set(0.4, 0.4, 1);
  lantern.position.y = 0.22;
  boat.add(lantern);
  boat.position.set(-3.4, 0.78, 0.6);
  base.add(boat);

  let opened = false;
  let lit = 0;
  let sail = 0;
  return {
    group: root,
    applyStep(step) {
      lit = Math.max(lit, step);
      for (let i = 0; i < jets.length; i += 1) {
        jets[i].visible = i < lit;
        bowls[i].material.emissiveIntensity = i < lit ? 0.9 : 0;
      }
    },
    open() {
      opened = true;
      this.applyStep(jets.length);
    },
    update(dt, time, camera, calm) {
      if (opened) sail = Math.min(1, sail + dt * 0.16);
      boat.position.x = -3.4 + sail * 7.6;
      boat.position.y = 0.78 + (calm ? 0 : Math.sin(time * 2.1) * 0.04);
      boat.rotation.z = calm ? 0 : Math.sin(time * 1.7) * 0.06;
      lantern.material.opacity = opened ? 0.8 : 0.2;
      poolGlow.material.opacity = opened ? 0.5 + 0.25 * Math.sin(time * 1.4 + 1) : 0;
      for (let i = 0; i < jets.length; i += 1) {
        if (jets[i].visible && !calm) jets[i].scale.y = 0.94 + Math.sin(time * 3 + i) * 0.06;
      }
    },
  };
}

/**
 * The Crate Ferry — the falls' group-of-five station. Every right number loads
 * one group of five crates onto a raft, and the raft edges further across the
 * water with each group. At fifteen the far bank lanterns light and the ferry
 * is fully laden: freight carried across, not a number changing colour.
 */
function buildCrateFerry(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const wood = mat(0x8a6844, { rough: 0.9 });
  const woodDark = mat(0x6d5134, { rough: 1 });
  const crate = mat(0xb98b52, { rough: 0.85 });

  // The dock: planks in front of the child, two mooring posts.
  for (let i = 0; i < 4; i += 1) {
    const plank = new THREE.Mesh(new THREE.BoxGeometry(5.6, 0.16, 0.62), i % 2 ? wood : woodDark);
    plank.position.set(0, 0.22, 1.1 - i * 0.66);
    base.add(plank);
  }
  for (const side of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.13, 0.17, 2.2, 6), woodDark);
    post.position.set(side * 2.6, 1.1, 1.2);
    base.add(post);
  }

  // The crane that loads five crates at a time.
  const crane = new THREE.Group();
  crane.position.set(0, 1.7, 2.2);
  base.add(crane);
  const mast = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.16, 3.4, 6), wood);
  mast.position.y = 1.2;
  crane.add(mast);
  const arm = new THREE.Mesh(new THREE.BoxGeometry(3.0, 0.16, 0.16), wood);
  arm.position.set(1.3, 2.7, 0);
  crane.add(arm);
  const rope = new THREE.Mesh(new THREE.CylinderGeometry(0.03, 0.03, 1.1, 4), mat(0xd8cba8));
  rope.position.set(2.6, 2.15, 0);
  crane.add(rope);
  const hook = new THREE.Mesh(new THREE.TorusGeometry(0.12, 0.04, 5, 10), mat(0xc9a86a));
  hook.position.set(2.6, 1.6, 0);
  crane.add(hook);

  // Water, and the raft that carries one stack per group earned.
  const water = new THREE.Mesh(new THREE.PlaneGeometry(7.2, 8.0), new THREE.MeshBasicMaterial({ color: 0x7fb7c9 }));
  water.rotation.x = -Math.PI / 2;
  water.position.set(0, 0.06, -3.4);
  base.add(water);

  const raft = new THREE.Group();
  raft.position.set(0, 0.12, -0.6);
  base.add(raft);
  const deck = new THREE.Mesh(new THREE.BoxGeometry(2.6, 0.18, 1.4), wood);
  raft.add(deck);
  const stacks = [];
  for (let i = 0; i < 3; i += 1) {
    const stack = new THREE.Group();
    stack.position.set((i - 1) * 0.78, 0.12, 0);
    for (let c = 0; c < 5; c += 1) {
      const box = new THREE.Mesh(new THREE.BoxGeometry(0.3, 0.24, 0.3), crate);
      box.position.set(((c % 2) - 0.5) * 0.16, 0.12 + Math.floor(c / 2) * 0.24, 0);
      box.rotation.y = (c % 3) * 0.12;
      stack.add(box);
    }
    stack.visible = false;
    raft.add(stack);
    stacks.push(stack);
  }

  // The far bank, with lanterns that only light when the ferry is fully laden.
  const farBank = new THREE.Mesh(new THREE.BoxGeometry(6.4, 0.5, 1.6), woodDark);
  farBank.position.set(0, 0.25, -7.2);
  base.add(farBank);
  const lanterns = [];
  for (let i = 0; i < 3; i += 1) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.05, 0.07, 1.1, 5), woodDark);
    post.position.set((i - 1) * 1.6, 1.05, -7.2);
    base.add(post);
    const lamp = new THREE.Sprite(
      new THREE.SpriteMaterial({ color: 0xffd27a, transparent: true, opacity: 0.15, depthWrite: false }),
    );
    lamp.scale.set(0.34, 0.34, 1);
    lamp.position.set((i - 1) * 1.6, 1.7, -7.2);
    base.add(lamp);
    lanterns.push(lamp);
  }

  let lit = 0;
  let opened = false;
  return {
    group: root,
    applyStep(step) {
      lit = Math.max(lit, step);
      for (let i = 0; i < stacks.length; i += 1) stacks[i].visible = i < lit;
    },
    open() {
      opened = true;
      this.applyStep(stacks.length);
    },
    update(dt, time, camera, calm) {
      // The raft edges out with each group; it only reaches the far bank at 15.
      const wantZ = -0.6 - lit * 2.2;
      raft.position.z += (wantZ - raft.position.z) * Math.min(1, dt * 1.4);
      raft.position.y = 0.12 + (calm ? 0 : Math.sin(time * 1.6) * 0.03);
      raft.rotation.z = calm ? 0 : Math.sin(time * 1.3 + 1) * 0.02;
      arm.rotation.z = calm ? 0 : Math.sin(time * 0.9) * 0.02;
      for (const [i, lamp] of lanterns.entries()) {
        lamp.material.opacity = opened ? 0.75 + 0.25 * Math.sin(time * 1.5 + i) : 0.15;
      }
    },
  };
}

/**
 * The Broken Span — B-17's measure bridge. Two gaps interrupt a ravine
 * crossing; each gap carries a row of glowing steps. The loose planks carry
 * the same painted steps, and only the matching length seats into the bridge.
 * The first plank stays put while the remaining plank stones re-arm for the
 * far gap, so the child measures twice. A wrong plank never removes progress.
 */
function buildMeasureBridge(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const oc = island.zone.origin;
  const cos = Math.cos(base.rotation.y);
  const sin = Math.sin(base.rotation.y);
  const toLocal = (wx, wz) => {
    const dx = wx - (oc.x + def.at.x);
    const dz = wz - (oc.z + def.at.z);
    return { lx: dx * cos - dz * sin, lz: dx * sin + dz * cos };
  };
  const toWorld = (lx, lz) => ({
    x: oc.x + def.at.x + lx * cos + lz * sin,
    z: oc.z + def.at.z - lx * sin + lz * cos,
  });

  const wood = mat(0x9d6a3f, { rough: 0.9 });
  const woodDark = mat(0x6f4a2d, { rough: 1 });
  const stone = mat(0x8b87aa);
  const stoneDark = mat(0x6f6a94);
  const glowing = mat(0xffe7b0, { emissive: accent, emissiveIntensity: 0.8, rough: 0.35 });

  const staticGroup = new THREE.Group();
  base.add(staticGroup);

  // The ravine is a dark drop under the crossing. It is scenery, not a second
  // terrain: the bridge itself is the only floor that rises above it.
  const ravine = new THREE.Mesh(
    new THREE.PlaneGeometry(4.2, 11.0),
    new THREE.MeshBasicMaterial({ color: 0x1d1830 }),
  );
  ravine.rotation.x = -Math.PI / 2;
  // Above the island's ground, so the drop is visible instead of buried in
  // the purple turf. The stone banks sit higher still and frame the opening.
  ravine.position.set(0, 0.09, -2.6);
  staticGroup.add(ravine);
  // Chipped side stones break the flat dark rectangle into a rocky ravine.
  for (const side of [-1, 1]) {
    for (let i = 0; i < 5; i += 1) {
      const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(0.26 + (i % 2) * 0.1, 0), stoneDark);
      rock.position.set(side * (2.15 + (i % 2) * 0.12), 0.22, 2.4 - i * 2.2);
      rock.scale.set(1.25, 0.7, 1);
      rock.rotation.y = i * 1.3 + side;
      staticGroup.add(rock);
    }
    // A low broken rim catches the eye and keeps the drop from reading as a
    // painted black rectangle on the grass.
    for (let i = 0; i < 6; i += 1) {
      // 464: the taller rims' bottoms sat on the bank bottoms at 0.00 mm
      // (3,536.72 cm2). The taller rim starts 5 mm above the bank base with
      // its top at the same height.
      const rim = new THREE.Mesh(new THREE.BoxGeometry(0.34, 0.4 + (i % 2) * 0.115, 1.25), stoneDark);
      rim.position.set(side * 2.28, 0.26 + (i % 2) * 0.0025, 2.15 - i * 1.65);
      rim.rotation.y = (i % 2 ? 0.09 : -0.07) * side;
      staticGroup.add(rim);
    }
  }

  // Splintered stubs at the broken edges. They make the word "broken" visible
  // before a child can count a single step.
  const stubs = [
    [0, 1.55, 0.9, -0.08], [-1.1, 1.5, 1.0, 0.15],
    [0.1, -1.45, 0.95, 0.07], [1.0, -1.5, 0.8, -0.14],
    [-0.25, -5.85, 1.0, -0.06], [0.95, -5.9, 0.85, 0.12],
  ];
  for (const [x, z, length, tilt] of stubs) {
    const stub = new THREE.Mesh(new THREE.BoxGeometry(1.2, 0.12, length), woodDark);
    stub.position.set(x, 0.57, z);
    stub.rotation.x = tilt;
    stub.rotation.y = tilt * 1.8;
    staticGroup.add(stub);
  }

  // Three stone landings: the near bank, the middle pier and the far bank.
  // The near bank reaches the first span's lip. A half-step seam here used to
  // let a child fall between the bank and a finished plank; overlap is cheap.
  const nearBank = new THREE.Mesh(new THREE.BoxGeometry(4.4, 0.62, 2.5), stone);
  nearBank.position.set(0, 0.31, 2.25);
  staticGroup.add(nearBank);
  const midPier = new THREE.Mesh(new THREE.BoxGeometry(4.0, 0.6, 1.4), stoneDark);
  midPier.position.set(0, 0.3, -2.2);
  staticGroup.add(midPier);
  const farBank = new THREE.Mesh(new THREE.BoxGeometry(4.6, 0.62, 2.4), stone);
  farBank.position.set(0, 0.31, -7.1);
  staticGroup.add(farBank);

  // Cut-stone lips make the two broken edges read from a distance.
  for (const z of [1.5, -1.5, -2.9, -5.9]) {
    const lip = new THREE.Mesh(new THREE.BoxGeometry(4.3, 0.16, 0.2), woodDark);
    lip.position.set(0, 0.55, z);
    staticGroup.add(lip);
  }

  // A low guard rail on each side, with a deliberate break over both gaps.
  for (const side of [-1, 1]) {
    for (const z of [2.9, 0.0, -3.9, -6.8]) {
      if (z === 0.0 || z === -3.9) continue; // the broken spans have no rail yet
      const post = new THREE.Mesh(new THREE.CylinderGeometry(0.075, 0.11, 1.15, 5), woodDark);
      post.position.set(side * 2.05, 1.2, z);
      staticGroup.add(post);
    }
    const rail = new THREE.Mesh(new THREE.BoxGeometry(0.08, 0.08, 1.9), wood);
    rail.position.set(side * 2.05, 1.68, 2.45);
    staticGroup.add(rail);
    const farRail = new THREE.Mesh(new THREE.BoxGeometry(0.08, 0.08, 2.2), wood);
    farRail.position.set(side * 2.05, 1.68, -7.0);
    staticGroup.add(farRail);
  }

  // The five-step far side has a little lookout: two lanterns and a crystal.
  const lanterns = [];
  for (const side of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.1, 2.0, 5), woodDark);
    post.position.set(side * 2.45, 1.65, -8.0);
    staticGroup.add(post);
    const lamp = new THREE.Sprite(
      new THREE.SpriteMaterial({ color: 0xffd27a, transparent: true, opacity: 0.08, depthWrite: false }),
    );
    lamp.scale.set(0.55, 0.55, 1);
    lamp.position.set(side * 2.45, 2.75, -8.0);
    base.add(lamp);
    lanterns.push(lamp);
  }
  const lookout = new THREE.Mesh(
    new THREE.IcosahedronGeometry(0.44, 0),
    mat(0xfff1c8, { emissive: 0xffd166, emissiveIntensity: 0.9, rough: 0.25 }),
  );
  // Off the centre line: a child walks straight off the far plank and must not
  // find a crystal in their face at the end of the crossing.
  lookout.position.set(1.75, 1.55, -7.7);
  lookout.scale.setScalar(0.72);
  base.add(lookout);

  // The two loose bridge spans. They are invisible until the matching plank
  // is chosen; their studs repeat the gap's count on the bridge itself.
  const gaps = def.gapSteps ?? [3, 5];
  const spanCentres = [-0.25, -4.4];
  const spanDepths = [2.5, 3.0];
  const spans = [];
  for (let i = 0; i < gaps.length; i += 1) {
    const span = new THREE.Group();
    span.position.set(0, 0.7, spanCentres[i]);
    const deck = new THREE.Mesh(new THREE.BoxGeometry(3.9, 0.14, spanDepths[i]), wood);
    span.add(deck);
    for (const side of [-1, 1]) {
      const edge = new THREE.Mesh(new THREE.BoxGeometry(0.11, 0.1, spanDepths[i]), woodDark);
      edge.position.set(side * 1.94, 0.09, 0);
      span.add(edge);
    }
    for (let s = 0; s < gaps[i]; s += 1) {
      const stud = new THREE.Mesh(new THREE.CylinderGeometry(0.11, 0.13, 0.045, 6), glowing);
      stud.position.set(0, 0.09, (s - (gaps[i] - 1) / 2) * 0.42);
      span.add(stud);
    }
    span.visible = false;
    span.userData.grow = 1;
    base.add(span);
    spans.push(span);
  }

  // The glowing steps in each gap are the measuring picture: three on the
  // near span, five on the far one. They are hidden as soon as a plank covers
  // them, so a solved span never shows a second, contradictory length.
  const gapMarkers = [];
  const allMarkers = [];
  for (let i = 0; i < gaps.length; i += 1) {
    const marks = [];
    for (let s = 0; s < gaps[i]; s += 1) {
      // Glowing rungs across the dark gap. A row along the view axis would be
      // hidden by perspective; a rung across the width is countable at a glance
      // from the bank, and three rungs clearly differ from five.
      // Each rung owns its glow so the demonstration can pulse one at a time.
      const marker = new THREE.Mesh(new THREE.BoxGeometry(3.25, 0.07, 0.24), glowing.clone());
      marker.position.set(0, 0.3, spanCentres[i] + (s - (gaps[i] - 1) / 2) * 0.62);
      base.add(marker);
      marks.push(marker);
      allMarkers.push(marker);
    }
    gapMarkers.push(marks);
  }

  mergeStatic(staticGroup, { tag: 'measure-bridge-static' });

  let progress = 0;
  let solved = false;
  return {
    group: root,
    applyStep(count) {
      progress = Math.max(0, Math.min(gaps.length, count));
      spans.forEach((span, i) => {
        span.visible = i < progress;
        if (span.visible) span.userData.grow = 0;
      });
      gapMarkers.forEach((marks, i) => {
        for (const marker of marks) marker.visible = i >= progress;
      });
      if (progress >= gaps.length) solved = true;
    },
    open(animate) {
      this.applyStep(gaps.length);
      if (!animate) spans.forEach((span) => { span.scale.z = 1; });
    },
    pulseGap(index) {
      const marker = allMarkers[index];
      if (marker && marker.visible) {
        marker.scale.set(1.15, 1, 1);
        marker.material.emissiveIntensity = 2.4;
      }
    },
    blockPlayer(pos) {
      if (solved) return null;
      const { lx, lz } = toLocal(pos.x, pos.z);
      if (Math.abs(lx) > 2.2) return null;
      // The first gap stops a child at the near lip; after the first plank,
      // the second gap stops them on the middle pier. They can always walk
      // back to the loose planks without losing the span already built.
      const edge = progress === 0 ? 1.0 : -2.9;
      if (lz < edge && lz > edge - 2.8) {
        const p = toWorld(0, edge + 0.04);
        return { x: p.x, z: p.z };
      }
      return null;
    },
    surfaceAt(wx, wz) {
      const { lx, lz } = toLocal(wx, wz);
      if (Math.abs(lx) > 2.2) return null;
      if (lz <= 3.5 && lz >= 1.0) return gy + 0.64; // near bank meets the span
      if (lz <= -1.5 && lz >= -2.9) return gy + 0.62; // middle pier
      if (lz <= -5.9 && lz >= -8.3) return gy + 0.64; // far bank
      if (progress >= 1 && lz < 1.0 && lz > -1.5) return gy + 0.8;
      if (progress >= 2 && lz < -2.9 && lz > -5.9) return gy + 0.8;
      return null;
    },
    update(dt, time, camera, calm) {
      spans.forEach((span, i) => {
        if (!span.visible) return;
        span.userData.grow = Math.min(1, span.userData.grow + dt * 2.4);
        const g = span.userData.grow;
        // A small settle and a firm stop, not a floating platform.
        span.scale.z = 0.35 + g * 0.65;
        span.position.y = 0.7 + (1 - g) * 0.35;
        if (i === 0 && progress === 1 && !calm) span.position.y += Math.sin(time * 1.8) * 0.008;
      });
      for (const [i, marker] of allMarkers.entries()) {
        if (!marker.visible) continue;
        marker.scale.x += (1 - marker.scale.x) * Math.min(1, dt * 7);
        marker.scale.z = 1;
        marker.material.emissiveIntensity += (0.8 - marker.material.emissiveIntensity) * Math.min(1, dt * 4);
        if (!calm) marker.position.y = 0.3 + Math.sin(time * 2.2 + i) * 0.012;
      }
      const pulse = calm ? 0.5 : 0.5 + 0.5 * Math.sin(time * 1.5);
      lookout.rotation.y += calm ? 0 : dt * 0.35;
      for (const [i, lamp] of lanterns.entries()) {
        lamp.material.opacity = progress >= gaps.length ? 0.62 + pulse * 0.2 : 0.08 + i * 0.01;
      }
    },
  };
}

function buildRunePath(island, def, accent) {
  const root = new THREE.Group();
  const base = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const away = new THREE.Vector3(-def.at.x, 0, -def.at.z).normalize();
  const runes = [];
  for (let i = 0; i < 6; i++) {
    const d = 1.6 + i * 1.1;
    const slab = new THREE.Mesh(new THREE.CylinderGeometry(0.52, 0.6, 0.12, 8), mat(0x7d88a8, { rough: 0.8 }));
    slab.position.set(away.x * d * 0.5 + Math.sin(i) * 0.5, 0.07, away.z * d * 0.5 + Math.cos(i * 0.7) * 0.5);
    base.add(slab);
    const glyphMat = new THREE.MeshBasicMaterial({ color: 0x7a6d9a, transparent: true, opacity: 0.5, depthWrite: false });
    const glyph = new THREE.Mesh(new THREE.TorusGeometry(0.2, 0.05, 6, 18), glyphMat);
    glyph.rotation.x = -Math.PI / 2;
    glyph.position.copy(slab.position);
    glyph.position.y = 0.14;
    base.add(glyph);
    const glow = makeSprite(accent, 1.4, 0.04);
    glow.position.copy(glyph.position);
    glow.position.y += 0.15;
    base.add(glow);
    runes.push({ slab, glyph, glyphMat, glow });
  }

  // Two low stones at the mouth, and a sleeping arch of light between them.
  for (const side of [-1, 1]) {
    const stone = new THREE.Mesh(new THREE.DodecahedronGeometry(0.42, 0), mat(0x8b87aa));
    stone.position.set(side * 1.35, 0.3, -0.3);
    stone.scale.set(1, 1.3, 0.8);
    base.add(stone);
  }
  const veil = makeSprite(accent, 2.4, 0.0);
  veil.position.set(0, 1.2, -0.3);
  base.add(veil);

  let wake = 0;
  let target = 0;
  return {
    group: root,
    open(animate) {
      target = 1;
      if (!animate) wake = 1;
    },
    update(dt, time, calm) {
      if (wake !== target) wake = Math.min(target, wake + dt * 0.55);
      runes.forEach((rune, i) => {
        const lit = Math.max(0, Math.min(1, wake * 1.15 - i * 0.12));
        const pulse = calm ? 0.6 : 0.6 + 0.4 * Math.sin(time * 2 + i);
        rune.glyphMat.color.setHex(lit > 0.5 ? 0x8dffd0 : 0x7a6d9a);
        rune.glyphMat.opacity = 0.45 + lit * 0.55;
        rune.glow.material.opacity = lit * (0.12 + pulse * 0.14);
      });
      veil.material.opacity = Math.max(0, (1 - wake) * 0.05);
    },
  };
}

/**
 * Build one puzzle in its island. Returns the object the game talks to: the
 * stones to aim at, the mechanism to open, and a frame update.
 */
/** A small framed glyph tile, used by the pattern board and its sockets. */
function buildGlyphTile(glyph, size = 0.76, accent = 0x8dffd0) {
  const group = new THREE.Group();
  const back = new THREE.Mesh(new THREE.BoxGeometry(size, size, 0.13), mat(0x2f3a5e, { rough: 0.6 }));
  group.add(back);
  const edge = new THREE.Mesh(new THREE.TorusGeometry(size * 0.53, 0.022, 5, 4), mat(accent, { rough: 0.5 }));
  edge.rotation.z = Math.PI / 4;
  edge.position.z = 0.07;
  group.add(edge);
  const face = new THREE.Mesh(
    new THREE.PlaneGeometry(size * 0.94, size * 0.94),
    new THREE.MeshBasicMaterial({ map: glyphTexture(glyph), transparent: true, depthWrite: false })
  );
  face.position.z = 0.08;
  face.renderOrder = 3;
  group.add(face);
  return { group, face, edge };
}

/**
 * The Humming Lift: a pattern carved over an arch, three sockets and a stone
 * deck. Each correct shape in the sequence lights a socket and a lamp; when the
 * row is finished the deck becomes a lift and carries a standing child up to a
 * shelf that cannot be reached any other way.
 */
function buildPatternLift(island, def, accent) {
  const root = new THREE.Group();
  const away = new THREE.Vector3(def.at.x - def.faceTo.x, 0, def.at.z - def.faceTo.z).normalize();
  const side = new THREE.Vector3(away.z, 0, -away.x);
  const origin = island.zone.origin;
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  root.add(base);

  // A fixed plinth under the floating deck, so the lift has a home.
  const plinth = new THREE.Mesh(new THREE.CylinderGeometry(2.45, 2.65, 0.5, 10), mat(0x8b87aa));
  plinth.position.y = 0.25;
  base.add(plinth);
  const inlay = new THREE.Mesh(
    new THREE.RingGeometry(1.15, 1.85, 24),
    new THREE.MeshBasicMaterial({ color: accent, transparent: true, opacity: 0.18, side: THREE.DoubleSide, depthWrite: false })
  );
  inlay.rotation.x = -Math.PI / 2;
  inlay.position.y = 0.52;
  base.add(inlay);
  for (let i = 0; i < 8; i++) {
    const a = (i / 8) * Math.PI * 2;
    const chip = new THREE.Mesh(new THREE.DodecahedronGeometry(0.18, 0), mat(0x77739a));
    chip.position.set(Math.cos(a) * 2.5, 0.22, Math.sin(a) * 2.5);
    chip.scale.set(1, 0.6, 1);
    base.add(chip);
  }

  // The deck: a rune-lit disc that rises with the child standing on it.
  const DECK_REST = 0.18;
  const DECK_TOP = 5.55;
  const deck = new THREE.Group();
  deck.position.y = DECK_REST;
  base.add(deck);
  const deckDisc = new THREE.Mesh(new THREE.CylinderGeometry(2.0, 1.85, 0.3, 12), mat(0x9a96b8));
  deckDisc.position.y = 0.15;
  deck.add(deckDisc);
  const deckRing = new THREE.Mesh(new THREE.TorusGeometry(1.9, 0.055, 6, 30), mat(accent, { emissive: accent, emissiveIntensity: 0.5 }));
  deckRing.rotation.x = Math.PI / 2;
  deckRing.position.y = 0.31;
  deck.add(deckRing);
  const deckLamps = [];
  for (let i = 0; i < 3; i++) {
    const a = (i / 3) * Math.PI * 2 + 0.6;
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.05, 0.07, 1.05, 5), mat(0x7d78a0));
    post.position.set(Math.cos(a) * 1.55, 0.82, Math.sin(a) * 1.55);
    deck.add(post);
    const gem = new THREE.Mesh(new THREE.IcosahedronGeometry(0.17, 0), mat(0x6f6a94, { emissive: accent, emissiveIntensity: 0 }));
    gem.position.set(Math.cos(a) * 1.55, 1.4, Math.sin(a) * 1.55);
    deck.add(gem);
    deckLamps.push(gem);
  }

  // The arch behind the deck carries the pattern, facing the arrival path.
  const arch = new THREE.Group();
  arch.position.copy(away.clone().multiplyScalar(3.4));
  arch.rotation.y = Math.atan2(-away.x, -away.z);
  base.add(arch);
  const archStone = mat(0x8b87aa);
  for (const s of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.26, 0.36, 4.6, 6), archStone);
    post.position.set(s * 2.7, 2.3, 0);
    arch.add(post);
    const cap = new THREE.Mesh(new THREE.DodecahedronGeometry(0.36, 0), mat(0x9a96b8));
    // 498: the cap's top face reached above the lintel beam top face and cut
    // through it. The cap now stops 12 mm below the beam top.
    // 616: the cap's base sat 0.14 m below the post top (post top 4.6, cap base
    // 4.458), so the post tip cut the cap in a roof row. The cap now rests 5 mm
    // above the post top; the lintel and curl moved up with it.
    cap.position.set(s * 2.7, 4.807, 0);
    cap.scale.set(1.2, 0.6, 1);
    arch.add(cap);
  }
  // 498: the lintel ran through the two post caps (cap top y 4.832, lintel
  // spanned 4.351..4.749). The lintel now rests on the cap tops and the curl
  // stands on the lintel top (5.231).
  // 616: lintel y 5.213 (bottom 5.014), 5 mm above the raised cap top (5.009).
  const lintel = new THREE.Mesh(new THREE.CylinderGeometry(0.23, 0.23, 6.0, 6), archStone);
  lintel.position.y = 5.213;
  lintel.rotation.z = Math.PI / 2;
  arch.add(lintel);
  const curl = new THREE.Mesh(new THREE.TorusGeometry(0.7, 0.1, 6, 16, Math.PI), mat(0xb6b0cc));
  curl.position.set(0, 5.516, 0);
  arch.add(curl);
  // Raised band holding the row, like a carved sign on the arch.
  const band = new THREE.Mesh(new THREE.BoxGeometry(4.8, 1.16, 0.16), mat(0x6f6a94));
  band.position.y = 3.3;
  arch.add(band);
  const row = def.pattern ?? [];
  const rowTiles = [];
  for (let i = 0; i < row.length; i++) {
    const tile = buildGlyphTile(row[i], 0.74, accent);
    // 616: tile back plate is 0.13 deep; at z 0.1 its back (0.035) sat inside the
    // band (front face 0.08), so its walls and roofs crossed the band faces. The
    // tile now clears the band front by 5 mm.
    tile.group.position.set((i - (row.length - 1) / 2) * 0.86, 3.62, 0.15);
    // 616: the gold ring sat 17 mm inside the tile's back plate (plate front
    // 0.065, ring at 0.07 with 0.022 tube), so the ring crossed its own plate.
    // It now clears the plate front by 5 mm; the glyph face moves with it.
    tile.edge.position.z = 0.092;
    tile.face.position.z = 0.115;
    arch.add(tile.group);
    rowTiles.push(tile);
  }
  // The three sockets underneath: empty until each step is earned.
  const sockets = [];
  const sequence = def.sequence ?? [];
  for (let i = 0; i < sequence.length; i++) {
    const glyph = def.choices.find((c) => c.id === sequence[i])?.glyph ?? { kind: 'icon', text: '⭐' };
    const tile = buildGlyphTile(glyph, 0.68, accent);
    tile.group.position.set((i - (sequence.length - 1) / 2) * 0.9, 2.5, 0.15);
    tile.face.visible = false;
    tile.edge.visible = false;
    tile.edge.position.z = 0.092;
    tile.face.position.z = 0.115;
    arch.add(tile.group);
    sockets.push(tile);
  }
  const archGlow = makeSprite(accent, 3.6, 0.08);
  archGlow.position.set(0, 3.1, 0.5);
  arch.add(archGlow);

  // The sky shelf: floating stone with a shrine, a crystal and drifting motes.
  const shelfLocal = { x: away.x * 8.2, z: away.z * 8.2 };
  const shelf = new THREE.Group();
  shelf.position.set(shelfLocal.x, 0, shelfLocal.z);
  base.add(shelf);
  const shelfTop = gy + 5.85;
  const shelfDisc = new THREE.Mesh(new THREE.CylinderGeometry(3.4, 3.0, 0.7, 12), mat(0x9a96b8));
  shelfDisc.position.y = 5.5;
  shelf.add(shelfDisc);
  // 498: the cone reached 5 cm into the shelf disc, so its top rim crossed
  // the stage slab base face in a 16 m ring. The cone base sits at y 5.12
  // (3.46 - 3.32 / 2): 30 mm below the shelf disc bottom at 5.15 (5.5 - 0.7 / 2).
  const shelfUnder = new THREE.Mesh(new THREE.ConeGeometry(2.7, 3.32, 9), mat(0x7d78a0));
  shelfUnder.position.y = 3.46;
  shelfUnder.rotation.x = Math.PI;
  shelf.add(shelfUnder);
  for (let i = 0; i < 9; i++) {
    const a = (i / 9) * Math.PI * 2;
    const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(0.42, 0), mat(i % 2 ? 0x77739a : 0x8b87aa));
    // 498: the rim rocks sat with their centres on the shelf disc top and
    // crossed the stage slab (it stands 4 mm above the disc top) in a ring of
    // 30 crossings. They now rest on the slab top: bottom vertex 1 mm above it.
    rock.position.set(Math.cos(a) * 3.25, 5.85 + 0.004 + 0.001 + 0.2354, Math.sin(a) * 3.25);
    rock.scale.set(1, 0.6, 1);
    shelf.add(rock);
  }
  const shrine = new THREE.Group();
  shrine.position.set(0, 6.2, 0);
  shelf.add(shrine);
  for (const s of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.11, 0.15, 1.5, 5), mat(0xb6b0cc));
    post.position.set(s * 0.7, 0.75, 0);
    shrine.add(post);
  }
  const shrineTop = new THREE.Mesh(new THREE.TorusGeometry(0.72, 0.07, 5, 14, Math.PI), mat(0xd8c7ff));
  shrineTop.position.y = 1.5;
  shrine.add(shrineTop);
  const crystal = new THREE.Mesh(
    new THREE.IcosahedronGeometry(0.42, 0),
    mat(0xfff1c8, { emissive: 0xffd166, emissiveIntensity: 1.0, rough: 0.2 })
  );
  crystal.position.y = 1.0;
  shrine.add(crystal);
  const crystalLight = makeSprite(0xffe6b0, 1.7, 0.22);
  crystalLight.position.y = 1.0;
  shrine.add(crystalLight);
  const motes = [];
  for (let i = 0; i < 7; i++) {
    const mote = makeSprite(0x9ad8ff, 0.55, 0.5);
    const a = (i / 7) * Math.PI * 2;
    mote.position.set(Math.cos(a) * (1.5 + (i % 3) * 0.5), 6.5 + (i % 4) * 0.35, Math.sin(a) * 1.6);
    mote.userData.baseY = mote.position.y;
    shelf.add(mote);
    motes.push(mote);
  }

  // A narrow bridge from the raised deck to the shelf.
  // 616: the bridge and its rail ran 0.28 m into the shelf slab's side (the
  // stage dressing stone slab that stands on the shelf disc), so the bridge
  // underside crossed the slab side in 4 roof crossings. The bridge now stops
  // 5 mm short of the slab side at bridge height (walk reach is unchanged: it
  // is the fixed surfaceAt band, not this mesh).
  const BRIDGE_LEN = 3.31;
  const bridge = new THREE.Mesh(new THREE.BoxGeometry(BRIDGE_LEN, 0.14, 1.5), mat(0xa8a2c4));
  const bridgeGroup = new THREE.Group();
  bridgeGroup.position.set(away.x * 3.305, 5.78, away.z * 3.305);
  bridgeGroup.rotation.y = Math.atan2(-away.z, away.x);
  bridgeGroup.add(bridge);
  const bridgeRail = new THREE.Mesh(new THREE.BoxGeometry(BRIDGE_LEN, 0.07, 0.07), mat(accent, { emissive: accent, emissiveIntensity: 0.4 }));
  bridgeRail.position.set(0, 0.12, 0.68);
  bridgeGroup.add(bridgeRail);
  base.add(bridgeGroup);

  let functional = false;
  let playerY = -Infinity;
  let playerX = 0;
  let playerZ = 0;
  const surfaceAt = (wx, wz) => {
    const lx = wx - (origin.x + def.at.x);
    const lz = wz - (origin.z + def.at.z);
    const deckTop = gy + deck.position.y + 0.3;
    // Only a child who is on (or stepping onto) the deck gets its floor; nobody
    // walking underneath a raised deck is quietly teleported upward.
    if (Math.hypot(lx, lz) <= 2.05) {
      if (deck.position.y < 1.0 || Math.abs(playerY - deckTop) < 1.5) return deckTop;
    }
    if (playerY < gy + 4.2) return null;
    const sx = lx - away.x * 8.2;
    const sz = lz - away.z * 8.2;
    if (Math.hypot(sx, sz) <= 3.35) return shelfTop;
    const along = lx * away.x + lz * away.z;
    const lat = lx * side.x + lz * side.z;
    if (along > 1.55 && along < 5.25 && Math.abs(lat) < 0.85) return shelfTop;
    return null;
  };

  return {
    group: root,
    deck,
    applyStep(count) {
      for (let i = 0; i < sockets.length; i++) {
        sockets[i].face.visible = i < count;
        sockets[i].edge.visible = i < count;
      }
      for (let i = 0; i < deckLamps.length; i++) {
        deckLamps[i].material.emissiveIntensity = i < count ? 1.1 : 0;
      }
    },
    open(animate) {
      functional = true;
      this.applyStep(sequence.length);
    },
    surfaceAt,
    update(dt, time, camera, calm, player) {
      if (player) {
        playerX = player.x;
        playerZ = player.z;
        playerY = player.y;
      }
      const lx = playerX - (origin.x + def.at.x);
      const lz = playerZ - (origin.z + def.at.z);
      const deckTop = gy + deck.position.y + 0.3;
      const onDeck = Math.hypot(lx, lz) < 2.0 && Math.abs(playerY - deckTop) < 1.5;
      const want = functional && onDeck ? DECK_TOP : DECK_REST;
      if (deck.position.y < want) deck.position.y = Math.min(want, deck.position.y + dt * 1.15);
      else if (deck.position.y > want) deck.position.y = Math.max(want, deck.position.y - dt * 1.25);
      const pulse = calm ? 0.5 : 0.5 + 0.5 * Math.sin(time * 1.4);
      archGlow.material.opacity = functional ? 0.16 + pulse * 0.08 : 0.05;
      deckRing.material.emissiveIntensity = functional ? 0.7 + pulse * 0.4 : 0.35;
      for (const [i, mote] of motes.entries()) {
        mote.position.y = mote.userData.baseY + (calm ? 0 : Math.sin(time * 0.9 + i) * 0.18);
      }
      crystal.rotation.y += calm ? 0 : dt * 0.35;
    },
  };
}

/**
 * The Great Shell: two valves around a tidepool nook, three pebbles on one rock
 * and two on another. A child reads the two groups, adds them and zaps the
 * total; the shells creak open.
 */
function buildShellGate(island, def, accent, palette) {
  const root = new THREE.Group();
  const origin = island.zone.origin;
  const cluster = new THREE.Group();
  cluster.position.set(def.at.x, island.heightAtLocal(def.at.x, def.at.z), def.at.z);
  cluster.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(cluster);

  // Coral doorposts and a driftwood lintel.
  for (const side of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.5, 4.2, 6), mat(0xffb3c9, { rough: 0.7 }));
    post.position.set(side * 2.7, 2.1, 0);
    post.rotation.z = side * 0.06;
    cluster.add(post);
    // 616: the three coral arms crossed the post and each other, and when moved
    // clear they read as loose splinters floating beside the post. Removed.
    const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(0.7, 0), mat(0x8bbfc4));
    rock.position.set(side * 2.7, 0.25, 0.2);
    rock.scale.set(1.2, 0.6, 1.2);
    cluster.add(rock);
  }
  // 616: the lintel bottom (3.99) sat 0.21 m below the post tops (4.20), so the
  // driftwood beam cut both coral posts in 12 roof crossings. The lintel (and the
  // four shells hung on its face) moved up 0.24 m; 617 measured that leave:
  // post tops 4.2118, lintel bottom 4.2302 -> an 18 mm sky gap. The lintel and
  // shells are now lowered 13.4 mm (lintel y 4.4766): bottom 4.2168, 5 mm
  // above the post tops (4.2118), still nothing crossed.
  const lintel = new THREE.Mesh(new THREE.CylinderGeometry(0.26, 0.3, 6.1, 6), mat(0xc9a87c));
  lintel.position.y = 4.4766;
  lintel.rotation.z = Math.PI / 2;
  cluster.add(lintel);
  for (let i = 0; i < 4; i++) {
    const shell = new THREE.Mesh(new THREE.ConeGeometry(0.16, 0.5, 6), mat(0xffe3f1, { rough: 0.5 }));
    shell.position.set((i - 1.5) * 0.9, 4.2266 - Math.abs(i - 1.5) * 0.08, 0.2);
    shell.rotation.x = Math.PI;
    cluster.add(shell);
  }

  // Two valves, hinged at the posts, meeting at the pearl.
  const valves = [];
  for (const side of [-1, 1]) {
    const pivot = new THREE.Group();
    pivot.position.set(side * 2.35, 0, 0);
    cluster.add(pivot);
    // 616: the valve reached to the post axis and cut the post in 2 roof
    // crossings. It now sits 0.4 m further inward. 617 measured the clearance:
    // the valve's outer edge (x 2.300) is 1.5 cm short of the post's inner
    // face (x 2.315) - a near-touch, not a wide gap; no crossing.
    const valve = new THREE.Mesh(new THREE.SphereGeometry(1, 18, 14), mat(0xffd0e0, { rough: 0.45 }));
    valve.scale.set(1.55, 2.0, 0.55);
    valve.position.set(-side * 1.6, 1.55, 0);
    pivot.add(valve);
    // 616: the ridges sat in the valve skin and crossed it. They now lie on
    // the valve front (z 0.62, in front of the skin at z 0.55).
    // 617: the half-arcs reached 0.8..1.5 m toward the seam, so the two valves'
    // arcs crossed each other in the middle. Each arc is now compressed along
    // its bulge (scale 0.72/(R+0.05)) so its outer edge stops at x 0.03 from
    // the seam: every arc stays on its own valve and no two cross.
    // 619: the arc ends were open pipe ends at z 0.62, 3..20 cm in front of the
    // valve skin, so they read as standing in front of the valve. The arc's
    // front-view shape is unchanged; only the last ~0.69 rad at each end now
    // bends back in z (smoothstep) and ends at the valve mid-plane, inside the
    // ellipsoid, so the visible ridge reads as growing out of the shell.
    // 621: the mid-bulge inner surface (z 0.57) still stood 7.8-8.2 cm off the
    // valve skin (0.488-0.493 at the three apexes: R 0.8/1.15/1.5 give
    // dx -0.678/-0.690/-0.697, dy -0.2/0/+0.2). The whole arc moves in by
    // 0.08 m: centre plane z 0.62 -> 0.54 and the end bend 0.62 -> 0.54 m, so
    // the inner surface at the apex sits at z 0.49 on the skin and the ends
    // still reach z 0 (mid-plane). Front read (x/y), seam gap and the 140
    // triangles per arc are unchanged.
    for (let r = 0; r < 3; r++) {
      const R = 0.8 + r * 0.35;
      const ridgeGeo = new THREE.TorusGeometry(R, 0.05, 5, 14, Math.PI);
      const pos = ridgeGeo.attributes.position;
      for (let vi = 0; vi < pos.count; vi++) {
        const u = Math.atan2(pos.getY(vi), pos.getX(vi));
        const e = Math.min(u, Math.PI - u);
        const s = Math.min(1, Math.max(0, (0.69 - e) / 0.69));
        const sm = s * s * (3 - 2 * s);
        pos.setZ(vi, pos.getZ(vi) - 0.54 * sm);
      }
      pos.needsUpdate = true;
      ridgeGeo.computeVertexNormals();
      const ridge = new THREE.Mesh(ridgeGeo, mat(0xffb7d0, { rough: 0.5 }));
      ridge.position.set(-side * 1.6, 1.35 + r * 0.2, 0.54);
      ridge.rotation.z = side * Math.PI / 2;
      ridge.scale.y = 0.72 / (R + 0.05);
      pivot.add(ridge);
    }
    valves.push({ pivot, side });
  }
  const pearl = new THREE.Mesh(
    new THREE.SphereGeometry(0.24, 12, 10),
    mat(0xfff1c8, { emissive: 0xffd166, emissiveIntensity: 0.7, rough: 0.2 })
  );
  pearl.position.set(0, 1.95, 0.16);
  cluster.add(pearl);

  const glint = makeSprite(accent, 3.2, 0.08);
  glint.position.set(0, 2.1, 0.5);
  cluster.add(glint);

  // The two countable pebble rocks, in front and to one side.
  const pebbleGroups = [];
  // Two low plinths in the foreground, one per group, so both counts are in
  // view from the place a child naturally stands. The pebbles sit at eye level
  // for a five-year-old, above the grass and never behind a standing stone.
  const spots = [
    { x: -3.9, z: 5.0, count: def.pebbles?.[0] ?? 3, round: true },
    { x: 3.9, z: 5.0, count: def.pebbles?.[1] ?? 2, round: false },
  ];
  for (const spot of spots) {
    const rock = new THREE.Group();
    // 616: the stem ran up into the pebble rock and crossed the rock's bottom
    // face in 6 roof crossings. The stem was shortened (round rock 0.95 -> 0.60,
    // flat rock 0.75). 617 measured it: the round stem top (0.600) is 2.0 cm
    // above the rock's lowest vertex (0.580); the flat stem top (0.750) is
    // 3.0 cm above its lowest vertex (0.720). The stem tip still sits under the
    // rock's centre face and the rim hangs below it, so it reads seated; no
    // crossing.
    const stemH = spot.round ? 0.6 : 0.75;
    const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.32, 0.46, stemH, 6), mat(0x8bbfc4));
    stem.position.y = stemH * 0.5;
    rock.add(stem);
    const slab = new THREE.Mesh(new THREE.DodecahedronGeometry(0.75, 0), mat(0x9aa8b8));
    slab.scale.set(spot.round ? 1.2 : 1.35, spot.round ? 0.6 : 0.4, 1.05);
    slab.position.y = 1.0;
    rock.add(slab);
    for (let i = 0; i < spot.count; i++) {
      const a = (i / spot.count) * Math.PI * 2 + 0.4;
      const pebble = new THREE.Mesh(
        new THREE.SphereGeometry(0.19, 10, 8),
        mat(i % 2 ? 0xfff1c8 : 0xffd9a0, { rough: 0.6, emissive: 0xffd166, emissiveIntensity: 0.12 })
      );
      pebble.position.set(Math.cos(a) * 0.5, 1.36, Math.sin(a) * 0.4);
      pebble.scale.set(1, 0.85, 1);
      rock.add(pebble);
    }
    rock.position.set(spot.x, 0, spot.z);
    cluster.add(rock);
    pebbleGroups.push(rock);
  }

  // The tidepool nook the shell was hiding.
  const pocket = buildPocketRing(island, def, 'cove', accent, mulberry32(8812));
  root.add(pocket);

  let openAmount = 0;
  let target = 0;
  let solved = false;
  const blockPlayer = (pos) => {
    if (solved || !def.pocket) return null;
    const ox = origin.x + def.pocket.x;
    const oz = origin.z + def.pocket.z;
    const dx = pos.x - ox;
    const dz = pos.z - oz;
    const d = Math.hypot(dx, dz);
    const r = def.pocket.r - 0.4;
    if (d >= r) return null;
    if (d < 0.01) {
      const gx = def.at.x - def.pocket.x;
      const gz = def.at.z - def.pocket.z;
      const gl = Math.hypot(gx, gz) || 1;
      return { x: ox + (gx / gl) * r, z: oz + (gz / gl) * r };
    }
    const scale = r / d;
    return { x: ox + dx * scale, z: oz + dz * scale };
  };

  return {
    group: root,
    glint,
    blockPlayer,
    open(animate) {
      solved = true;
      target = 1;
      if (!animate) {
        openAmount = 1;
        for (const v of valves) v.pivot.rotation.y = v.side * 1.15;
      }
    },
    update(dt, time, calm, player) {
      if (openAmount !== target) {
        openAmount = Math.min(target, openAmount + dt * 0.8);
        const ease = openAmount * openAmount * (3 - 2 * openAmount);
        for (const v of valves) v.pivot.rotation.y = v.side * 1.15 * ease;
      }
      const pulse = calm ? 0.5 : 0.5 + 0.5 * Math.sin(time * 1.4);
      glint.material.opacity = target > 0 ? 0.1 + pulse * 0.05 : 0.06 + pulse * 0.05;
      glint.scale.set(target > 0 ? 4.6 : 3.2, target > 0 ? 3.6 : 2.6, 1);
      pearl.rotation.y += calm ? 0 : dt * 0.4;
    },
  };
}

/**
 * The Whispering Tide Pool — the third blending station. The arch and the tree
 * both answer slowly; this one is alive. Three shell sockets sit on a cairn,
 * the water sleeps low in a stone basin, and each sound the child zaps lifts
 * the water and lights one shell. When the word is whole the pool brims over,
 * a small fish rises out of it and swims a slow circle, and drops fall back
 * into the basin. The reward is the pool itself: a thing that is awake.
 */
function buildTidePool(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const rimStone = mat(0x9fc7bd, { rough: 0.9 });
  const rimDark = mat(0x6d9a92, { rough: 1 });
  const shellStone = mat(0xfff0da, { rough: 0.7 });

  // The basin first, so everything else sits in it.
  const basin = new THREE.Mesh(new THREE.CylinderGeometry(4.35, 4.1, 0.9, 22), rimDark);
  basin.position.y = 0.12;
  base.add(basin);

  const waterMat = new THREE.MeshStandardMaterial({
    color: 0x6fe0d2,
    emissive: 0x2a8d84,
    emissiveIntensity: 0.22,
    roughness: 0.3,
    metalness: 0.05,
    transparent: true,
    opacity: 0.86,
  });
  const water = new THREE.Mesh(new THREE.CircleGeometry(3.95, 30), waterMat);
  water.rotation.x = -Math.PI / 2;
  water.position.y = 0.12;
  base.add(water);

  for (let i = 0; i < 12; i += 1) {
    const a = (i / 12) * Math.PI * 2;
    const rock = new THREE.Mesh(
      new THREE.DodecahedronGeometry(0.78 + (i % 3) * 0.12, 0),
      i % 2 ? rimStone : rimDark,
    );
    rock.position.set(Math.cos(a) * (4.35 + (i % 2) * 0.18), 0.34, Math.sin(a) * 4.15);
    rock.rotation.set(i * 0.6, a, i * 0.35);
    rock.scale.set(1, 0.6, 1);
    base.add(rock);
  }

  // The cairn and its three shells: the word, one sound at a time.
  const cairn = new THREE.Mesh(new THREE.CylinderGeometry(1.55, 1.95, 2.4, 8), rimStone);
  cairn.position.set(0, 1.2, -5.4);
  base.add(cairn);
  const shells = [];
  for (let i = 0; i < 3; i += 1) {
    const holder = new THREE.Group();
    holder.position.set((i - 1) * 1.5, 2.8, -5.2);
    base.add(holder);
    const shell = new THREE.Mesh(
      new THREE.SphereGeometry(0.5, 12, 8, 0, Math.PI * 2, 0, Math.PI / 2),
      shellStone,
    );
    shell.rotation.x = Math.PI / 2.1;
    holder.add(shell);
    const glyph = def.choices.find((choice) => choice.id === def.sequence[i]);
    const face = new THREE.Mesh(
      new THREE.CircleGeometry(0.3, 16),
      new THREE.MeshBasicMaterial(
        glyph
          ? { map: glyphTexture(glyph.glyph), transparent: true, depthWrite: false }
          : { color: 0xfff0c0 },
      ),
    );
    face.position.z = 0.33;
    face.visible = false;
    holder.add(face);
    shells.push({ holder, face });
  }

  // The fish, dormant until the pool wakes.
  const fish = new THREE.Group();
  const body = new THREE.Mesh(
    new THREE.ConeGeometry(0.34, 1.1, 8),
    mat(0xffa94d, { rough: 0.6, emissive: 0xff7a1f, emissiveIntensity: 0.08 }),
  );
  body.rotation.z = Math.PI / 2;
  fish.add(body);
  const tail = new THREE.Mesh(new THREE.ConeGeometry(0.26, 0.42, 4), mat(0xff8f2e, { rough: 0.6 }));
  tail.rotation.z = -Math.PI / 2.1;
  tail.position.x = -0.62;
  fish.add(tail);
  const eye = new THREE.Mesh(new THREE.SphereGeometry(0.07, 6, 6), mat(0x1e2a2a));
  eye.position.set(0.36, 0.1, 0.2);
  fish.add(eye);
  fish.visible = false;
  base.add(fish);

  // Droplets that only fall once there is something to splash about.
  const drops = [];
  for (let i = 0; i < 7; i += 1) {
    const drop = new THREE.Sprite(
      new THREE.SpriteMaterial({ color: 0xd8fff8, transparent: true, opacity: 0, depthWrite: false }),
    );
    drop.scale.set(0.3, 0.3, 1);
    drop.position.set(0, 0.4, 0);
    base.add(drop);
    drops.push(drop);
  }

  const waterRest = 0.12;
  const waterFull = 0.46;
  let opened = false;
  let lit = 0;
  let swell = 0;

  return {
    group: root,
    applyStep(step) {
      lit = Math.max(lit, step);
      for (let i = 0; i < shells.length; i += 1) shells[i].face.visible = i < lit;
      swell = Math.max(swell, (lit / shells.length) * 0.55);
    },
    open(animate) {
      opened = true;
      this.applyStep(shells.length);
      if (!animate) swell = 1;
      fish.visible = true;
    },
    update(dt, time, camera, calm) {
      const target = opened ? 1 : swell;
      swell += (target - swell) * Math.min(1, dt * 1.8);
      water.position.y = waterRest + (waterFull - waterRest) * swell
        + (calm ? 0 : Math.sin(time * 1.4) * 0.02);
      water.scale.setScalar(1 + swell * 0.02);
      if (opened) {
        const a = calm ? 0.9 : time * 0.9;
        fish.position.set(
          Math.cos(a) * 2.3,
          water.position.y + 0.34 + (calm ? 0 : Math.sin(time * 1.6) * 0.12),
          Math.sin(a) * 1.9,
        );
        fish.rotation.y = -a + Math.PI / 2;
      }
      for (const [i, drop] of drops.entries()) {
        if (!opened) {
          drop.material.opacity = 0;
          continue;
        }
        const t = (time * 0.55 + i * 0.14) % 1;
        drop.position.set(
          Math.sin(i * 2.3) * (1.2 + t * 1.6),
          0.4 + t * 2.4,
          Math.cos(i * 1.7) * (1.0 + t * 1.4),
        );
        drop.material.opacity = (1 - t) * 0.7;
      }
      for (let i = 0; i < shells.length; i += 1) {
        shells[i].holder.position.y = 2.8 + (i < lit ? 0.06 : 0)
          + (calm ? 0 : Math.sin(time * 1.8 + i) * 0.02);
      }
    },
  };
}

/**
 * The Counting Cairn — the falls' choose-the-next-number gate. A stack of worn
 * plinths with five step-slabs waiting beside it, one for each number the child
 * earns. Every right answer lifts a slab into a spiral stair and paints its
 * numeral on top; at twenty the cairn's lantern lights and the stair is whole,
 * so the reward is a place to climb rather than a number changing colour.
 */
function buildNumberCairn(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const stone = mat(0x9aa3a0, { rough: 0.95 });
  const stoneWarm = mat(0xb7b09a, { rough: 0.9 });

  // Four worn plinths, each smaller than the last: a cairn that is already a
  // little mountain before the child adds to it.
  // 611: each plinth used to start 15 mm inside the top of the one below, so
  // every pair cut each other in a ring of crossings (84 crossings, 15.21 m
  // in the roof scan of the Falls stage art). Each plinth now sits 20 mm
  // clear of the one under it; the stack top stays at 2.21 (cap 2.23).
  for (let i = 0; i < 4; i += 1) {
    const r = 2.35 - i * 0.38;
    const slab = new THREE.Mesh(
      new THREE.CylinderGeometry(r, r + 0.16, 0.58 - i * 0.03, 9),
      i % 2 ? stoneWarm : stone,
    );
    slab.position.y = [0.30, 0.885, 1.44, 1.965][i];
    slab.rotation.y = i * 0.5;
    base.add(slab);
  }
  const capY = 0.3 + 3 * 0.55 + 0.28;

  // Five step-slabs in a spiral, one per round. They wait low and dark beside
  // the cairn and climb into a stair as the numbers are earned.
  const steps = [];
  const baseYaw = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  for (let i = 0; i < 5; i += 1) {
    // A half-turn on the open south-east side: clear of the six answer stones
    // (they ring the cairn at 6.5) and tucked against the plinth skirt (2.51 at
    // its widest). A full ring hid three of the five steps behind the stack.
    const a = Math.PI * (-0.42 + (i / 4) * 0.84);
    const reach = 3.15 - i * 0.05;
    const lx = Math.cos(a) * reach;
    const lz = Math.sin(a) * reach;
    // Each step is a solid block standing on the ground under its own spot: the
    // shelf slopes, so a flat fan buried its uphill steps. A block reads as a
    // step a child can climb; a floating disc read as a porthole in the grass.
    const wx = lx * Math.cos(baseYaw) + lz * Math.sin(baseYaw);
    const wz = -lx * Math.sin(baseYaw) + lz * Math.cos(baseYaw);
    const ground = island.heightAtLocal(def.at.x + wx, def.at.z + wz) - gy;
    const topY = 0.62 + i * 0.46;
    const blockH = Math.max(0.3, topY - ground);
    const holder = new THREE.Group();
    holder.position.set(lx, ground, lz);
    holder.rotation.y = -a + Math.PI / 2;
    base.add(holder);

    // 611: the rim and slab used to sink into the block top (they cut the
    // block top face and each other). They now rest on it: block top at
    // blockH - 0.08, rim 5 mm above it (0.06 thick), slab 5 mm above the
    // rim (0.12 thick). The slab top stays at blockH + 0.11 as before.
    const bodyH = blockH - 0.08;
    const body = new THREE.Mesh(new THREE.CylinderGeometry(0.92, 1.02, bodyH, 7), stoneWarm);
    body.position.y = bodyH / 2;
    holder.add(body);

    // A dark ink rim separates the step from the teal grass however close the
    // child stands; the warm sandstone top reads as a step before it is earned.
    const rimMat = mat(0x45504a, { rough: 1 });
    const rim = new THREE.Mesh(new THREE.CylinderGeometry(0.96, 0.96, 0.06, 7), rimMat);
    rim.position.y = bodyH + 0.035;
    holder.add(rim);
    const slabMat = mat(0xdcc79a, { rough: 0.85 });
    const slab = new THREE.Mesh(new THREE.CylinderGeometry(0.86, 0.9, 0.12, 7), slabMat);
    slab.position.y = bodyH + 0.13;
    holder.add(slab);

    const glyph = def.choices.find((choice) => choice.id === def.sequence[i]);
    const face = new THREE.Mesh(
      new THREE.CircleGeometry(0.4, 16),
      new THREE.MeshBasicMaterial(
        glyph
          ? { map: glyphTexture(glyph.glyph), transparent: true, depthWrite: false }
          : { color: 0xf2e2b8 },
      ),
    );
    face.rotation.x = -Math.PI / 2;
    face.position.y = bodyH + 0.192;
    face.visible = false;
    holder.add(face);

    steps.push({ holder, slabMat, rimMat, face, restY: holder.position.y });
  }

  // The capstone and its lantern: quiet until the count is whole.
  const cap = new THREE.Mesh(
    new THREE.OctahedronGeometry(0.34, 0),
    mat(0xffe6b0, { rough: 0.5, emissive: accent, emissiveIntensity: 0.05 }),
  );
  cap.position.y = capY + 0.5;
  base.add(cap);
  const lantern = new THREE.Sprite(
    new THREE.SpriteMaterial({ color: 0xffd98a, transparent: true, opacity: 0.18, depthWrite: false }),
  );
  lantern.scale.set(1.5, 1.5, 1);
  lantern.position.y = capY + 0.95;
  base.add(lantern);

  const fireflies = [];
  for (let i = 0; i < 6; i += 1) {
    const fly = new THREE.Sprite(
      new THREE.SpriteMaterial({ color: 0xfff0b8, transparent: true, opacity: 0, depthWrite: false }),
    );
    fly.scale.set(0.26, 0.26, 1);
    base.add(fly);
    fireflies.push(fly);
  }

  let opened = false;
  let lit = 0;
  let rise = 0;

  return {
    group: root,
    applyStep(step) {
      lit = Math.max(lit, step);
      for (let i = 0; i < steps.length; i += 1) {
        const on = i < lit;
        steps[i].face.visible = on;
        steps[i].slabMat.color.set(on ? 0xffe9bd : 0xdcc79a);
        steps[i].slabMat.emissive.set(on ? accent : 0x000000);
        steps[i].slabMat.emissiveIntensity = on ? 0.5 : 0;
        steps[i].rimMat.emissive.set(on ? accent : 0x000000);
        steps[i].rimMat.emissiveIntensity = on ? 0.18 : 0;
      }
    },
    open(animate) {
      opened = true;
      this.applyStep(steps.length);
      if (!animate) rise = 1;
    },
    update(dt, time, camera, calm) {
      const target = opened ? 1 : 0;
      rise += (target - rise) * Math.min(1, dt * 2.2);
      for (let i = 0; i < steps.length; i += 1) {
        const s = steps[i];
        // A step is a block of stone, not a floating disc: it stays put and
        // only settles on its ground when it is earned.
        const lift = i < lit ? 0.12 * (0.45 + rise * 0.55) : 0;
        s.holder.position.y = s.restY + lift;
      }
      cap.position.y = capY + 0.5 + (opened && !calm ? Math.sin(time * 1.7) * 0.08 : 0);
      lantern.material.opacity = opened
        ? 0.55 + 0.2 * (calm ? 0.5 : Math.sin(time * 1.9))
        : 0.18;
      for (const [i, fly] of fireflies.entries()) {
        if (!opened) {
          fly.material.opacity = 0;
          continue;
        }
        const a = time * 0.7 + i * 1.05;
        fly.position.set(
          Math.cos(a) * (1.6 + i * 0.12),
          capY - 0.2 + Math.sin(time * 1.3 + i) * 0.5,
          Math.sin(a) * (1.5 + i * 0.1),
        );
        fly.material.opacity = 0.5 + 0.35 * Math.sin(time * 2 + i);
      }
    },
  };
}

/**
 * B-14: the live writing face of the Sky Writer. The guide is drawn on a
 * canvas pinned to the standing stone, so the letter, the start star and the
 * direction arrows always face the child. The same canvas paints the
traced ink, the silent demonstration and the pen tip.
 *
 * It is deliberately a 2D surface on a 3D slate: a child traces what they see,
 * while the stone turns to face them. No answer pad, no reading prompt.
 */
function buildTraceSheet(stone, accent = 0xffb3d9) {
  const SIZE = 512;
  const canvas = document.createElement('canvas');
  canvas.width = SIZE;
  canvas.height = SIZE;
  const ctx = canvas.getContext('2d');
  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.needsUpdate = true;
  const plane = new THREE.Mesh(
    new THREE.PlaneGeometry(1.6, 1.6),
    new THREE.MeshBasicMaterial({ map: texture, transparent: true, depthWrite: false }),
  );
  plane.position.set(0, 1.32, 0.655);
  plane.renderOrder = 4;
  // The standing stone's own glyph face is hidden: this overlay is the slate.
  stone.face.visible = false;
  stone.group.add(plane);

  let guide = traceGuide(0);
  let state = null;
  let demo = null;
  let pen = null;
  let solved = false;
  let wrongFlash = 0;

  const px = (point) => ({ x: SIZE / 2 + point.x * 300, y: SIZE / 2 - point.y * 300 });

  function path(points) {
    if (!points.length) return;
    ctx.beginPath();
    const first = px(points[0]);
    ctx.moveTo(first.x, first.y);
    for (let i = 1; i < points.length; i += 1) {
      const p = px(points[i]);
      ctx.lineTo(p.x, p.y);
    }
  }

  function star(x, y, radius, color) {
    ctx.save();
    ctx.translate(x, y);
    ctx.beginPath();
    for (let i = 0; i < 10; i += 1) {
      const r = i % 2 === 0 ? radius : radius * 0.44;
      const a = -Math.PI / 2 + (i / 10) * Math.PI * 2;
      const sx = Math.cos(a) * r;
      const sy = Math.sin(a) * r;
      if (i === 0) ctx.moveTo(sx, sy);
      else ctx.lineTo(sx, sy);
    }
    ctx.closePath();
    ctx.fillStyle = color;
    ctx.shadowColor = color;
    ctx.shadowBlur = radius * 1.6;
    ctx.fill();
    ctx.restore();
  }

  function arrow(stroke) {
    if (!stroke?.points?.length) return;
    const a = px(stroke.points[stroke.points.length - 2] ?? stroke.points[0]);
    const b = px(stroke.points[stroke.points.length - 1]);
    const angle = Math.atan2(b.y - a.y, b.x - a.x);
    const tip = { x: b.x + Math.cos(angle) * 23, y: b.y + Math.sin(angle) * 23 };
    ctx.save();
    ctx.translate(tip.x, tip.y);
    ctx.rotate(angle);
    ctx.beginPath();
    ctx.moveTo(13, 0);
    ctx.lineTo(-10, -11);
    ctx.lineTo(-5, 0);
    ctx.lineTo(-10, 11);
    ctx.closePath();
    ctx.fillStyle = 'rgba(255, 243, 176, 0.9)';
    ctx.shadowColor = 'rgba(255, 214, 120, 0.9)';
    ctx.shadowBlur = 12;
    ctx.fill();
    ctx.restore();
  }

  function partial(stroke, amount) {
    const points = [];
    const steps = 22;
    const total = Math.max(0, Math.min(1, amount));
    for (let i = 0; i <= steps; i += 1) {
      points.push(tracePointAt(guide.id, stroke.index, total * (i / steps) * stroke.total));
    }
    return points;
  }

  function render() {
    ctx.clearRect(0, 0, SIZE, SIZE);
    // With no live state (after the demonstration, or after a walk-away), the
    // first unearned stroke is still the active one: its glowing star is the
    // only instruction a pre-reader needs when they come back to the slate.
    const activeStroke = demo
      ? demo.stroke
      : state && !state.done ? state.strokeIndex : solved ? -1 : 0;
    const completed = demo ? demo.stroke : state ? state.strokeIndex : 0;

    for (const stroke of guide.strokes) {
      const isActive = stroke.index === activeStroke;
      const isDone = solved || stroke.index < completed || (state?.done && !demo);
      const points = stroke.points.map(px);
      ctx.save();
      ctx.lineCap = 'round';
      ctx.lineJoin = 'round';
      ctx.setLineDash(isActive || !isDone ? [12, 12] : []);
      ctx.lineWidth = isActive ? 11 : 8;
      ctx.strokeStyle = isActive
        ? 'rgba(255, 246, 205, 0.94)'
        : isDone
          ? 'rgba(255, 210, 120, 0.78)'
          : 'rgba(255, 240, 220, 0.46)';
      path(stroke.points);
      ctx.stroke();
      ctx.restore();

      if (isActive) {
        const start = points[0];
        star(start.x, start.y, 20, 'rgba(255, 218, 110, 0.98)');
        arrow(stroke);
        ctx.save();
        ctx.font = '700 20px system-ui, sans-serif';
        ctx.fillStyle = 'rgba(255, 250, 225, 0.9)';
        ctx.textAlign = 'center';
        ctx.fillText(String(stroke.index + 1), start.x, start.y - 31);
        ctx.restore();
      }
    }

    // Completed strokes stay bright: the world remembers the part already
    // written, even while the next stroke is waiting.
    for (const stroke of guide.strokes.slice(0, Math.max(0, completed))) {
      const points = stroke.points.map(px);
      ctx.save();
      ctx.lineCap = 'round';
      ctx.lineJoin = 'round';
      ctx.lineWidth = 20;
      ctx.strokeStyle = 'rgba(255, 231, 151, 0.92)';
      ctx.shadowColor = 'rgba(255, 211, 92, 0.9)';
      ctx.shadowBlur = 14;
      path(stroke.points);
      ctx.stroke();
      ctx.restore();
    }

    // Live ink, or the demonstration's travelling stroke.
    const live = demo
      ? { stroke: guide.strokes[demo.stroke], amount: demo.progress }
      : state && !state.done && state.strokeIndex < guide.strokes.length
        ? { stroke: guide.strokes[state.strokeIndex], amount: state.progress / guide.strokes[state.strokeIndex].total }
        : null;
    if (live?.stroke) {
      const points = partial(live.stroke, live.amount).map(px);
      if (points.length > 1) {
        ctx.save();
        ctx.lineCap = 'round';
        ctx.lineJoin = 'round';
        ctx.lineWidth = 22;
        ctx.strokeStyle = demo ? 'rgba(255, 218, 110, 0.98)' : 'rgba(170, 255, 232, 0.98)';
        ctx.shadowColor = demo ? 'rgba(255, 206, 80, 0.95)' : 'rgba(112, 255, 214, 0.95)';
        ctx.shadowBlur = 16;
        path(points);
        ctx.stroke();
        const tip = points[points.length - 1];
        ctx.beginPath();
        ctx.arc(tip.x, tip.y, 10, 0, Math.PI * 2);
        ctx.fillStyle = demo ? '#ffe39a' : '#b9ffe9';
        ctx.fill();
        ctx.restore();
      }
    }

    if (pen && !demo) {
      const p = px(pen);
      ctx.save();
      ctx.beginPath();
      ctx.arc(p.x, p.y, 7, 0, Math.PI * 2);
      ctx.fillStyle = 'rgba(255, 255, 240, 0.9)';
      ctx.shadowColor = 'rgba(124, 255, 226, 0.9)';
      ctx.shadowBlur = 18;
      ctx.fill();
      ctx.restore();
    }

    if (wrongFlash > 0) {
      ctx.save();
      ctx.strokeStyle = `rgba(255, 132, 150, ${0.35 + wrongFlash * 0.4})`;
      ctx.lineWidth = 9;
      ctx.strokeRect(6, 6, SIZE - 12, SIZE - 12);
      ctx.restore();
    }
    texture.needsUpdate = true;
  }

  const api = {
    plane,
    setLetter(index = 0) {
      guide = traceGuide(index);
      state = null;
      demo = null;
      pen = null;
      solved = false;
      render();
    },
    setState(next) {
      state = next;
      render();
    },
    setDemo(stroke = 0, progress = 0) {
      demo = { stroke, progress: Math.max(0, Math.min(1, progress)) };
      render();
    },
    clearDemo() {
      demo = null;
      render();
    },
    setPen(point, visible = true) {
      pen = visible ? point : null;
      render();
    },
    flashWrong() {
      wrongFlash = 1;
      plane.material.color.setHex(0xffb3c0);
      render();
      setTimeout(() => {
        wrongFlash = 0;
        plane.material.color.setHex(0xffffff);
        render();
      }, 340);
    },
    setSolved() {
      solved = true;
      state = null;
      demo = null;
      render();
    },
    accent,
  };
  render();
  return api;
}

/**
 * The Sky Writer's setting (`sky-writer`): a low sky shelf, a star arch with two letter
 * medallions, and a little telescope shelf behind it. The slate itself is the
 * standing stone; this mechanism is the place that lights up as each letter is
 * written and opens into an aurora when both are whole.
 */
function buildTraceWriter(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const stone = mat(0x8b87aa);
  const stoneDark = mat(0x6f6a94);
  const cream = mat(0xffe8b0, { rough: 0.55, emissive: accent, emissiveIntensity: 0.12 });

  // The shelf under the writing stone: a low paved ring, not a raised platform
  // that would bury the stone's foot or block the approach.
  const deck = new THREE.Mesh(new THREE.CylinderGeometry(3.7, 3.95, 0.14, 14), stoneDark);
  deck.position.y = 0.07;
  base.add(deck);
  const deckRing = new THREE.Mesh(
    new THREE.TorusGeometry(2.55, 0.055, 6, 32),
    mat(accent, { emissive: accent, emissiveIntensity: 0.25, rough: 0.5 }),
  );
  deckRing.rotation.x = Math.PI / 2;
  deckRing.position.y = 0.16;
  base.add(deckRing);
  for (let i = 0; i < 10; i += 1) {
    const a = (i / 10) * Math.PI * 2;
    const chip = new THREE.Mesh(new THREE.DodecahedronGeometry(0.16, 0), mat(i % 2 ? 0x77739a : 0x9a96b8));
    chip.position.set(Math.cos(a) * 3.75, 0.12, Math.sin(a) * 3.75);
    chip.scale.set(1, 0.5, 1);
    base.add(chip);
  }

  // A star arch behind the slate, with one medallion for each capital.
  const arch = new THREE.Group();
  arch.position.set(0, 0, -2.75);
  base.add(arch);
  const halo = new THREE.Mesh(
    new THREE.TorusGeometry(2.55, 0.1, 7, 36),
    mat(0xb6b0cc, { rough: 0.65, emissive: accent, emissiveIntensity: 0.08 }),
  );
  halo.position.y = 3.55;
  arch.add(halo);
  for (const side of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.19, 0.28, 3.4, 7), stone);
    post.position.set(side * 2.55, 1.7, 0);
    arch.add(post);
    const foot = new THREE.Mesh(new THREE.DodecahedronGeometry(0.36, 0), stoneDark);
    foot.position.set(side * 2.55, 0.3, 0);
    foot.scale.set(1.2, 0.55, 1);
    arch.add(foot);
  }
  const medallions = [];
  for (let i = 0; i < 2; i += 1) {
    const holder = new THREE.Group();
    holder.position.set((i - 0.5) * 1.55, 3.55, 0.18);
    arch.add(holder);
    const disc = new THREE.Mesh(new THREE.CircleGeometry(0.56, 22), stoneDark);
    holder.add(disc);
    const trim = new THREE.Mesh(
      new THREE.TorusGeometry(0.6, 0.045, 6, 22),
      mat(accent, { rough: 0.5, emissive: accent, emissiveIntensity: 0.3 }),
    );
    holder.add(trim);
    const faceMat = new THREE.MeshBasicMaterial({
      map: glyphTexture({ kind: 'letter', text: def.rounds?.[i]?.id ?? 'L' }),
      transparent: true,
      depthWrite: false,
      opacity: 0.25,
    });
    const face = new THREE.Mesh(new THREE.PlaneGeometry(0.9, 0.9), faceMat);
    face.position.z = 0.03;
    face.renderOrder = 3;
    holder.add(face);
    const glow = makeSprite(accent, 1.7, 0.05);
    glow.position.z = 0.02;
    holder.add(glow);
    medallions.push({ holder, face, faceMat, glow, trim });
  }

  // A tiny telescope shelf floats behind the arch: the place the written
  // letters are meant to be read from. It is scenery, not a platform to climb.
  const lookout = new THREE.Group();
  lookout.position.set(0, 5.5, -5.2);
  arch.add(lookout);
  const lookDisc = new THREE.Mesh(new THREE.CylinderGeometry(2.3, 2.05, 0.5, 12), stone);
  lookout.add(lookDisc);
  const lookUnder = new THREE.Mesh(new THREE.ConeGeometry(1.75, 2.4, 9), stoneDark);
  lookUnder.position.y = -1.35;
  lookUnder.rotation.x = Math.PI;
  lookout.add(lookUnder);
  const scope = new THREE.Group();
  scope.position.set(0.35, 1.15, 0);
  scope.rotation.z = -0.28;
  lookout.add(scope);
  const tube = new THREE.Mesh(new THREE.CylinderGeometry(0.2, 0.3, 1.9, 8), mat(0xc9a86a, { rough: 0.55 }));
  tube.rotation.z = Math.PI / 2;
  scope.add(tube);
  const lens = new THREE.Mesh(
    new THREE.CircleGeometry(0.24, 12),
    new THREE.MeshBasicMaterial({ color: 0x9fe8ff }),
  );
  lens.position.x = 0.95;
  lens.rotation.y = Math.PI / 2;
  scope.add(lens);
  const stand = new THREE.Mesh(new THREE.CylinderGeometry(0.07, 0.12, 1.05, 5), stoneDark);
  stand.position.set(0.15, 0.58, 0);
  lookout.add(stand);

  // Aurora ribbons that only wake when both letters are written.
  const aurora = [];
  for (let i = 0; i < 5; i += 1) {
    const ribbon = makeSprite(i % 2 ? 0x9ad8ff : 0xffb3d9, 6.5, 0);
    ribbon.position.set((i - 2) * 2.4, 5.8 + (i % 3) * 0.5, -4.2);
    ribbon.scale.set(6.5, 1.2 + i * 0.24, 1);
    arch.add(ribbon);
    aurora.push(ribbon);
  }
  const starDust = [];
  for (let i = 0; i < 9; i += 1) {
    const mote = makeSprite(0xffe6b0, 0.4, 0);
    mote.position.set(Math.cos(i * 2.1) * 2.4, 4.2 + (i % 4) * 0.55, 0.5);
    mote.userData.base = mote.position.clone();
    arch.add(mote);
    starDust.push(mote);
  }

  let lit = 0;
  let round = 0;
  let solved = false;
  return {
    group: root,
    applyStep(count) {
      lit = Math.max(lit, Math.max(0, Math.min(2, Math.trunc(Number(count) || 0))));
      for (let i = 0; i < medallions.length; i += 1) {
        const m = medallions[i];
        m.faceMat.opacity = i < lit ? 1 : i === round ? 0.6 : 0.22;
        m.trim.material.emissiveIntensity = i < lit ? 1.1 : i === round ? 0.35 : 0.1;
        m.glow.material.opacity = i < lit ? 0.4 : i === round ? 0.16 : 0.03;
      }
    },
    setRound(index) {
      round = Math.max(0, Math.min(1, Math.trunc(Number(index) || 0)));
      this.applyStep(lit);
    },
    open() {
      solved = true;
      lit = 2;
      this.applyStep(2);
    },
    update(dt, time, camera, calm) {
      const pulse = calm ? 0.6 : 0.5 + 0.5 * Math.sin(time * 1.7);
      for (const [i, m] of medallions.entries()) {
        if (i < lit) m.glow.material.opacity = 0.35 + pulse * 0.2;
        m.face.rotation.z = calm ? 0 : Math.sin(time * 0.8 + i) * 0.03;
      }
      for (const [i, ribbon] of aurora.entries()) {
        ribbon.material.opacity = solved ? 0.08 + 0.1 * (0.5 + 0.5 * Math.sin(time * 0.9 + i)) : 0;
        ribbon.position.x = (i - 2) * 2.4 + (calm ? 0 : Math.sin(time * 0.35 + i) * 0.5);
      }
      for (const [i, mote] of starDust.entries()) {
        if (!solved) {
          mote.material.opacity = 0;
          continue;
        }
        const t = (time * 0.22 + i * 0.13) % 1;
        mote.position.copy(mote.userData.base);
        mote.position.y += t * 2.2;
        mote.material.opacity = (1 - t) * 0.5;
      }
      deckRing.material.emissiveIntensity = solved ? 0.7 : 0.22 + (calm ? 0 : pulse * 0.12);
      lens.material.color.setHex(solved ? 0xfff2b0 : 0x9fe8ff);
    },
  };
}

/**
 * B-13: the Clapping Glade. A low wooden bandstand under a vine arch, a row of
 * carved beat tiles and three drum stones in front of it. The first rhythm has
 * three beats, the second four; a completed glade lights its lanterns and opens
 * every flower around the stage. The child copies a pattern, not a word.
 */
function buildRhythmGlade(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const wood = mat(0x9d6a3f, { rough: 0.9 });
  const woodDark = mat(0x6f4a2d, { rough: 1 });
  const woodLight = mat(0xc98b52, { rough: 0.85 });
  const stone = mat(0x8b87aa);
  const stoneDark = mat(0x6f6a94);
  const glowMat = mat(0xffe7b0, { emissive: accent, emissiveIntensity: 0.8, rough: 0.35 });
  const staticGroup = new THREE.Group();
  base.add(staticGroup);

  // The bandstand is a shallow wooden disc, low enough to walk onto. Its
  // surface is returned below so the player's feet stay on the boards.
  const stageTop = 0.16;
  const stage = new THREE.Mesh(new THREE.CylinderGeometry(4.7, 4.9, 0.3, 24), wood);
  stage.position.y = stageTop - 0.15;
  staticGroup.add(stage);
  const stageRim = new THREE.Mesh(new THREE.TorusGeometry(4.72, 0.1, 6, 32), woodDark);
  stageRim.rotation.x = Math.PI / 2;
  stageRim.position.y = stageTop;
  staticGroup.add(stageRim);
  const stageInlay = new THREE.Mesh(
    new THREE.RingGeometry(2.7, 3.25, 30),
    new THREE.MeshBasicMaterial({ color: accent, transparent: true, opacity: 0.16, side: THREE.DoubleSide, depthWrite: false }),
  );
  stageInlay.rotation.x = -Math.PI / 2;
  stageInlay.position.y = stageTop + 0.012;
  base.add(stageInlay);

  // Seats around the back, so the place reads as a little amphitheatre rather
  // than a plinth. They are scenery; the stage stays clear for walking.
  for (let i = 0; i < 7; i += 1) {
    const a = Math.PI * 1.12 + (i / 6) * Math.PI * 0.76;
    const x = Math.cos(a) * 6.2;
    const z = Math.sin(a) * 6.2;
    const seat = new THREE.Mesh(new THREE.BoxGeometry(1.25, 0.45, 0.85), i % 2 ? stone : stoneDark);
    seat.position.set(x, 0.3, z);
    seat.rotation.y = -a + Math.PI / 2;
    staticGroup.add(seat);
    const leg = new THREE.Mesh(new THREE.BoxGeometry(1.0, 0.35, 0.6), woodDark);
    leg.position.set(x, 0.1, z + 0.2);
    leg.rotation.y = seat.rotation.y;
    staticGroup.add(leg);
  }

  // The vine arch and carved beat ribbon behind the drums. The rows are built
  // once per rhythm and toggled, so switching rounds never needs a new texture.
  const arch = new THREE.Group();
  arch.position.set(0, 0, -4.2);
  base.add(arch);
  for (const side of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.22, 0.3, 5.2, 7), woodDark);
    post.position.set(side * 3.7, 2.6, 0);
    staticGroup.add(post);
    const curl = new THREE.Mesh(new THREE.TorusGeometry(0.42, 0.12, 6, 14, Math.PI * 1.4), woodLight);
    curl.position.set(side * 3.35, 4.95, 0);
    curl.rotation.set(0.2, side * 0.3, side * 0.5);
    staticGroup.add(curl);
  }
  const lintel = new THREE.Mesh(new THREE.CylinderGeometry(0.2, 0.2, 7.8, 7), wood);
  lintel.rotation.z = Math.PI / 2;
  // 616: the lintel (y 5.15, radius 0.2) cut the post tops (5.2) at both ends.
  // It was raised to y 5.405; 617 measured it: hexagon-to-heptagon geometry
  // gives bottom 5.210, 1.0 cm above the post tops (5.2), not 5 mm.
  lintel.position.y = 5.405;
  staticGroup.add(lintel);
  const banner = new THREE.Mesh(new THREE.BoxGeometry(6.8, 0.16, 0.18), woodLight);
  banner.position.y = 3.65;
  staticGroup.add(banner);
  // Two soft lanterns hanging from the arch, dark until the glade wakes.
  const archLanterns = [];
  for (const side of [-1, 1]) {
    const string = new THREE.Mesh(new THREE.CylinderGeometry(0.025, 0.025, 0.55, 4), woodDark);
    string.position.set(side * 2.5, 4.8, 0.1);
    staticGroup.add(string);
    const lamp = makeSprite(0xffd27a, 0.75, 0.06);
    lamp.position.set(side * 2.5, 4.45, 0.1);
    base.add(lamp);
    archLanterns.push(lamp);
  }

  const beatRows = [];
  for (const [roundIndex, round] of (def.rounds ?? []).entries()) {
    const row = new THREE.Group();
    row.position.set(0, 0, 0);
    const beats = [];
    const width = round.beats.length;
    for (let i = 0; i < width; i += 1) {
      const choice = def.choices.find((c) => c.id === round.beats[i]);
      const tile = buildGlyphTile(choice?.glyph ?? { kind: 'beat', beat: round.beats[i] }, 0.68, accent);
      // 616: the edge ring (z 0.07, tube 0.022) sat inside the tile back plate
      // (front 0.065) and the glyph face (0.08) sat in the ring. Same fix as
      // the Humming Lift tiles: ring at 0.092, face at 0.115.
      tile.edge.position.z = 0.092;
      tile.face.position.z = 0.115;
      tile.group.position.set((i - (width - 1) / 2) * 0.92, 2.6, 0.12);
      row.add(tile.group);
      const halo = makeSprite(accent, 1.15, 0.04);
      halo.position.set((i - (width - 1) / 2) * 0.92, 2.6, 0.22);
      row.add(halo);
      beats.push({ tile, halo, pulse: 0 });
    }
    row.visible = roundIndex === 0;
    arch.add(row);
    beatRows.push({ row, beats });
  }

  // Flowers around the rim. Each is a handful of painted petals that open when
  // both rhythms are copied; they are the visible "the glade is awake" cue.
  const flowers = [];
  const flowerSpots = [
    [-5.4, 0.3], [5.4, 0.3], [-4.9, -3.2], [4.9, -3.2], [-2.4, -5.6], [2.4, -5.6],
  ];
  for (const [x, z] of flowerSpots) {
    const flower = new THREE.Group();
    flower.position.set(x, 0, z);
    const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.04, 0.06, 0.75, 4), mat(0x5f9c74));
    stem.position.y = 0.38;
    flower.add(stem);
    const head = new THREE.Group();
    head.position.y = 0.8;
    for (let p = 0; p < 5; p += 1) {
      const a = (p / 5) * Math.PI * 2;
      const petal = new THREE.Mesh(new THREE.SphereGeometry(0.17, 8, 6), mat(0xffb4d8, { rough: 0.7 }));
      petal.scale.set(1.5, 0.5, 0.9);
      petal.position.set(Math.cos(a) * 0.2, 0, Math.sin(a) * 0.2);
      petal.rotation.y = -a;
      head.add(petal);
    }
    const heart = new THREE.Mesh(new THREE.IcosahedronGeometry(0.12, 0), mat(0xffe08a, { emissive: 0xffc46b, emissiveIntensity: 0.4 }));
    head.add(heart);
    // Six flowers times five petals is thirty draw calls for scenery that only
    // opens and sways as one head. Merge the petals inside each head so the
    // animation still scales/turns the whole bloom, and the glade adds three
    // calls per flower instead of seven.
    mergeStatic(head, { tag: 'rhythm-flower-head' });
    head.scale.setScalar(0.18);
    flower.add(head);
    base.add(flower);
    flowers.push({ group: flower, head });
  }

  // A few floating petals keep the stage alive after the solve.
  const motes = [];
  for (let i = 0; i < 7; i += 1) {
    const mote = makeSprite(i % 2 ? 0xffb4d8 : 0xffe08a, 0.34, 0);
    mote.position.set((i - 3) * 1.1, 1.2 + (i % 3) * 0.4, 0.4);
    mote.userData.baseY = mote.position.y;
    base.add(mote);
    motes.push(mote);
  }

  mergeStatic(staticGroup, { tag: 'rhythm-glade-static' });

  let roundIndex = 0;
  let lit = 0;
  let bloom = 0;
  let solved = false;
  return {
    group: root,
    setRound(index) {
      roundIndex = Math.max(0, Math.min(beatRows.length - 1, index));
      lit = 0;
      for (const [i, row] of beatRows.entries()) row.row.visible = i === roundIndex;
      for (const beat of beatRows[roundIndex]?.beats ?? []) {
        beat.halo.material.opacity = 0.035;
        beat.tile.edge.visible = false;
      }
    },
    applyStep(count) {
      lit = Math.max(0, Math.min(beatRows[roundIndex]?.beats.length ?? 0, Number(count) || 0));
      for (const [i, beat] of (beatRows[roundIndex]?.beats ?? []).entries()) {
        beat.halo.material.opacity = i < lit ? 0.5 : 0.035;
        beat.tile.edge.visible = i < lit;
      }
    },
    pulseBeat(index) {
      const beat = beatRows[roundIndex]?.beats[index];
      if (!beat) return;
      beat.pulse = 1;
      beat.halo.material.opacity = 0.85;
    },
    open(animate) {
      solved = true;
      if (!animate) bloom = 1;
      for (const row of beatRows) for (const beat of row.beats) beat.halo.material.opacity = 0.65;
    },
    surfaceAt(wx, wz) {
      const origin = island.zone.origin;
      const dx = wx - (origin.x + def.at.x);
      const dz = wz - (origin.z + def.at.z);
      const cos = Math.cos(base.rotation.y);
      const sin = Math.sin(base.rotation.y);
      const lx = dx * cos - dz * sin;
      const lz = dx * sin + dz * cos;
      if (lx * lx + lz * lz <= 4.5 * 4.5) return gy + stageTop + 0.01;
      return null;
    },
    update(dt, time, camera, calm) {
      const target = solved ? 1 : 0;
      bloom += (target - bloom) * Math.min(1, dt * 2.3);
      for (const [i, flower] of flowers.entries()) {
        const open = Math.max(0, Math.min(1, bloom * 1.25 - i * 0.04));
        flower.head.scale.setScalar(0.18 + open * 0.82);
        flower.head.rotation.y = calm ? 0 : Math.sin(time * 1.1 + i) * 0.16;
        flower.group.rotation.z = calm ? 0 : Math.sin(time * 0.85 + i * 1.7) * 0.035 * open;
      }
      for (const [i, row] of beatRows.entries()) {
        for (const [beatIndex, beat] of row.beats.entries()) {
          beat.pulse = Math.max(0, beat.pulse - dt * 2.4);
          if (beat.pulse > 0) beat.halo.material.opacity = Math.max(0.4, beat.pulse);
          else if (i === roundIndex) beat.halo.material.opacity = beatIndex < lit ? 0.5 : 0.035;
          const s = 1 + beat.pulse * 0.12;
          beat.tile.group.scale.setScalar(s);
          if (i === roundIndex) beat.tile.edge.visible = beatIndex < lit || beat.pulse > 0;
        }
      }
      for (const [i, lamp] of archLanterns.entries()) {
        lamp.material.opacity = solved ? 0.34 + 0.12 * (calm ? 0.5 : Math.sin(time * 1.8 + i)) : 0.06;
      }
      for (const [i, mote] of motes.entries()) {
        if (!solved) {
          mote.material.opacity = 0;
          continue;
        }
        const t = (time * 0.35 + i * 0.14) % 1;
        mote.position.y = 0.8 + t * 3.0;
        mote.material.opacity = (1 - t) * 0.55;
        mote.position.x = (i - 3) * 1.1 + Math.sin(time * 0.8 + i) * 0.35;
      }
      stageInlay.material.opacity = 0.12 + (solved ? 0.22 : 0.08) * (calm ? 0.6 : 0.6 + 0.4 * Math.sin(time * 1.6));
    },
  };
}

/**
 * B-18: the Storykeeper's Tree. A broad storybook stands under a lantern tree;
 * each page changes the carved page and lights one of nine lanterns. The four
 * answer stones keep their places, so the child learns where the choices are
 * even though the letters, words and numbers on them change.
 */
function buildSundial(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const staticGroup = new THREE.Group();
  base.add(staticGroup);
  // The terrace lives beside the dial so the sun gate is visible from the
  // landing path instead of being hidden directly behind the face.
  const terraceStatic = new THREE.Group();
  terraceStatic.position.set(SUNDIAL_GATE_SIDE, 0, 0);
  base.add(terraceStatic);
  const stone = mat(0x8b87aa);
  const stoneDark = mat(0x6b668a);
  const stoneWarm = mat(0xb3a486, { rough: 0.82 });
  const gold = mat(0xffd27a, { rough: 0.42, emissive: 0xffb84a, emissiveIntensity: 0.2 });
  const cream = mat(0xfff0c7, { rough: 0.55, emissive: 0xffd27a, emissiveIntensity: 0.08 });
  const leaf = mat(0x6ec36c, { rough: 0.95 });
  const leafAlt = mat(0x8fe08a, { rough: 0.95 });

  // A low paved ring, not a platform the child has to climb. The dial itself
  // stands at eye height, and the path arrives from the landing meadow.
  const deck = new THREE.Mesh(new THREE.CylinderGeometry(4.55, 4.8, 0.13, 18), stoneDark);
  deck.position.y = 0.065;
  staticGroup.add(deck);
  const deckRing = new THREE.Mesh(
    new THREE.TorusGeometry(3.82, 0.055, 6, 36),
    mat(0xffd27a, { rough: 0.45, emissive: 0xffb84a, emissiveIntensity: 0.28 }),
  );
  deckRing.rotation.x = Math.PI / 2;
  deckRing.position.y = 0.15;
  staticGroup.add(deckRing);
  for (let i = 0; i < 12; i += 1) {
    const a = (i / 12) * Math.PI * 2;
    const chip = new THREE.Mesh(new THREE.DodecahedronGeometry(0.16, 0), mat(i % 2 ? 0x77739a : 0xa39ec0));
    chip.position.set(Math.cos(a) * 4.62, 0.11, Math.sin(a) * 4.62);
    chip.scale.set(1, 0.45, 1);
    staticGroup.add(chip);
  }

  // The plinth and the big carved dial. The face is dark slate so the golden
  // shadow reads from the approach, and the three sun medallions sit on a
  // shallow arc: low left, high centre, low right.
  const plinth = new THREE.Mesh(new THREE.CylinderGeometry(0.58, 0.92, 1.4, 7), stone);
  plinth.position.set(0, 1.0, 0);
  staticGroup.add(plinth);
  const plinthFoot = new THREE.Mesh(new THREE.DodecahedronGeometry(0.92, 0), stoneDark);
  plinthFoot.position.set(0, 0.34, 0);
  plinthFoot.scale.set(1.35, 0.55, 1.1);
  staticGroup.add(plinthFoot);
  const plinthCollar = new THREE.Mesh(new THREE.TorusGeometry(0.62, 0.09, 6, 20), gold);
  plinthCollar.rotation.x = Math.PI / 2;
  plinthCollar.position.set(0, 1.62, 0);
  staticGroup.add(plinthCollar);

  const dial = new THREE.Group();
  dial.position.set(0, 3.18, 0.26);
  base.add(dial);
  const face = new THREE.Mesh(new THREE.CircleGeometry(2.02, 36), mat(0x303b5d, { rough: 0.62 }));
  face.position.z = 0.01;
  dial.add(face);
  const faceRim = new THREE.Mesh(new THREE.TorusGeometry(2.08, 0.11, 7, 40), stoneWarm);
  faceRim.position.z = 0.04;
  dial.add(faceRim);
  const faceInner = new THREE.Mesh(new THREE.TorusGeometry(1.88, 0.035, 6, 36), gold);
  faceInner.position.z = 0.07;
  dial.add(faceInner);

  const marks = [];
  for (const [index, mark] of SUNDIAL_MARKS.entries()) {
    const holder = new THREE.Group();
    holder.position.set(Math.sin(mark.angle) * 1.46, Math.cos(mark.angle) * 1.46, 0.20);
    dial.add(holder);
    const plate = new THREE.Mesh(new THREE.CircleGeometry(0.42, 22), mat(0x596482, { rough: 0.8 }));
    holder.add(plate);
    const iconMat = new THREE.MeshBasicMaterial({
      map: glyphTexture({ kind: 'picture', picture: 'sun' }),
      transparent: true,
      depthWrite: false,
    });
    const icon = new THREE.Mesh(new THREE.PlaneGeometry(0.72, 0.72), iconMat);
    icon.position.z = 0.035;
    holder.add(icon);
    const ring = new THREE.Mesh(new THREE.TorusGeometry(0.43, 0.035, 6, 24), mat(mark.colour, { rough: 0.3, emissive: mark.colour, emissiveIntensity: 0.35 }));
    // The ring dims for the two suns that are not being asked for. Standard
    // material opacity only reads when the material is transparent.
    ring.material.transparent = true;
    ring.position.z = 0.055;
    holder.add(ring);
    // Sunrise and sunset sit on a painted horizon; midday has a crown of light.
    if (mark.id !== 'midday') {
      const horizon = new THREE.Mesh(new THREE.BoxGeometry(0.78, 0.045, 0.045), mat(0x303b5d));
      horizon.position.set(0, -0.30, 0.08);
      holder.add(horizon);
    }
    const glow = makeSprite(mark.colour, 1.2, 0.12);
    glow.position.z = 0.08;
    holder.add(glow);
    marks.push({ index, holder, iconMat, ring, glow, mark });
  }

  const shadowPivot = new THREE.Group();
  shadowPivot.position.set(0, 3.18, 0.42);
  base.add(shadowPivot);
  const shadowMat = new THREE.MeshBasicMaterial({
    color: 0x2a2440,
    transparent: true,
    opacity: 0.78,
    depthWrite: false,
    side: THREE.DoubleSide,
  });
  const shadow = new THREE.Mesh(new THREE.PlaneGeometry(0.24, 1.45), shadowMat);
  shadow.geometry.translate(0, 0.725, 0);
  shadowPivot.add(shadow);
  const shadowEdge = new THREE.Mesh(new THREE.PlaneGeometry(0.035, 1.45), mat(0xffd27a, { rough: 0.4, emissive: 0xffb84a, emissiveIntensity: 0.6 }));
  shadowEdge.geometry.translate(0, 0.725, 0.006);
  shadowPivot.add(shadowEdge);
  const shadowTip = new THREE.Mesh(new THREE.SphereGeometry(0.13, 10, 8), gold);
  shadowTip.position.y = 1.26;
  shadowPivot.add(shadowTip);

  // The golden grab handle is the aim target. It is deliberately large: a
  // child points at the centre of the dial, holds, and sweeps the shadow.
  const handle = new THREE.Mesh(new THREE.TorusGeometry(0.34, 0.055, 7, 24), gold);
  handle.position.set(0, 3.18, 0.57);
  base.add(handle);
  const handleCore = new THREE.Mesh(new THREE.SphereGeometry(0.11, 10, 8), cream);
  handleCore.position.set(0, 3.18, 0.58);
  base.add(handleCore);
  const handleGlow = makeSprite(0xffd27a, 1.1, 0.16);
  handleGlow.position.set(0, 3.18, 0.62);
  base.add(handleGlow);

  // The sun above the dial is the landmark seen from the landing path.
  const sunGroup = new THREE.Group();
  sunGroup.position.set(0, 5.55, -0.2);
  base.add(sunGroup);
  const sunCore = new THREE.Mesh(
    new THREE.SphereGeometry(0.50, 16, 12),
    mat(0xffdf7a, { rough: 0.3, emissive: 0xffb84a, emissiveIntensity: 1.1 }),
  );
  sunGroup.add(sunCore);
  const sunHalo = makeSprite(0xffd27a, 3.2, 0.08);
  sunGroup.add(sunHalo);
  for (let i = 0; i < 10; i += 1) {
    const a = (i / 10) * Math.PI * 2;
    const ray = new THREE.Mesh(new THREE.ConeGeometry(0.07, 0.42, 4), gold);
    ray.position.set(Math.cos(a) * 0.82, Math.sin(a) * 0.82, 0);
    ray.rotation.z = -a - Math.PI / 2;
    sunGroup.add(ray);
  }

  // The physical sun gate and the terrace behind it. The hedge wraps the
  // terrace, so a child can see the discovery through the gate but cannot walk
  // around it until the three suns are found.
  const gateZ = -3.15;
  const gate = new THREE.Group();
  gate.position.set(SUNDIAL_GATE_SIDE, 0, gateZ);
  base.add(gate);
  for (const side of [-1, 1]) {
    const post = new THREE.Mesh(new THREE.CylinderGeometry(0.3, 0.42, 4.25, 7), stone);
    post.position.set(side * 2.5, 2.12, gateZ);
    terraceStatic.add(post);
    const finial = new THREE.Mesh(new THREE.DodecahedronGeometry(0.34, 0), gold);
    finial.position.set(side * 2.5, 4.3, gateZ);
    terraceStatic.add(finial);
  }
  const lintel = new THREE.Mesh(new THREE.BoxGeometry(5.6, 0.32, 0.46), stoneWarm);
  lintel.position.set(0, 4.05, gateZ);
  terraceStatic.add(lintel);
  const lintelSun = new THREE.Mesh(new THREE.CircleGeometry(0.3, 18), gold);
  lintelSun.position.set(0, 4.08, gateZ + 0.26);
  terraceStatic.add(lintelSun);
  const gateVeil = new THREE.Mesh(
    new THREE.PlaneGeometry(4.55, 3.6),
    new THREE.MeshBasicMaterial({ color: 0xffd27a, transparent: true, opacity: 0.22, side: THREE.DoubleSide, depthWrite: false }),
  );
  gateVeil.position.set(0, 1.9, 0.02);
  gate.add(gateVeil);
  const gateDoors = [];
  for (const side of [-1, 1]) {
    const pivot = new THREE.Group();
    pivot.position.set(side * 2.05, 0, 0);
    gate.add(pivot);
    const panel = new THREE.Mesh(new THREE.BoxGeometry(2.0, 3.55, 0.16), mat(0x6b5372, { rough: 0.78 }));
    panel.position.set(-side * 1.0, 1.82, 0);
    pivot.add(panel);
    const seam = new THREE.Mesh(new THREE.BoxGeometry(0.06, 3.2, 0.04), gold);
    seam.position.set(-side * 0.98, 1.8, 0.1);
    pivot.add(seam);
    gateDoors.push({ pivot, side });
  }
  // The sunlit terrace is a low circular deck with a sunstone on a pedestal.
  const terraceZ = -7.0;
  const terrace = new THREE.Mesh(new THREE.CylinderGeometry(4.7, 4.95, 0.12, 22), stoneWarm);
  terrace.position.set(0, 0.06, terraceZ);
  terraceStatic.add(terrace);
  const terraceRing = new THREE.Mesh(new THREE.TorusGeometry(4.42, 0.055, 6, 36), gold);
  terraceRing.rotation.x = Math.PI / 2;
  terraceRing.position.set(0, 0.14, terraceZ);
  terraceStatic.add(terraceRing);
  for (let i = 0; i < 11; i += 1) {
    const a = (i / 11) * Math.PI * 2;
    const x = Math.cos(a) * 5.35;
    const z = terraceZ + Math.sin(a) * 5.35;
    if (z > -3.5) continue;
    const bush = new THREE.Mesh(new THREE.DodecahedronGeometry(0.58 + (i % 3) * 0.12, 0), i % 2 ? leaf : leafAlt);
    bush.position.set(x, 0.55, z);
    bush.scale.set(1.2, 0.9, 1.1);
    terraceStatic.add(bush);
  }
  for (let i = 0; i < 5; i += 1) {
    const x = (i - 2) * 1.05;
    const slab = new THREE.Mesh(new THREE.CylinderGeometry(0.48, 0.58, 0.08, 7), stoneDark);
    slab.position.set(x, 0.05, terraceZ + 2.85 + Math.abs(i - 2) * 0.18);
    slab.rotation.y = i * 0.4;
    terraceStatic.add(slab);
  }
  const sunstonePedestal = new THREE.Mesh(new THREE.CylinderGeometry(0.52, 0.7, 1.1, 7), stone);
  sunstonePedestal.position.set(0, 0.55, terraceZ - 1.25);
  terraceStatic.add(sunstonePedestal);
  const sunstone = new THREE.Mesh(
    new THREE.OctahedronGeometry(0.52, 0),
    mat(0xffd166, { rough: 0.18, emissive: 0xffb84a, emissiveIntensity: 0.85 }),
  );
  sunstone.position.set(SUNDIAL_GATE_SIDE, 1.55, terraceZ - 1.25);
  base.add(sunstone);
  const sunstoneGlow = makeSprite(0xffd27a, 2.4, 0.12);
  sunstoneGlow.position.copy(sunstone.position);
  base.add(sunstoneGlow);
  for (let i = 0; i < 8; i += 1) {
    const a = (i / 8) * Math.PI * 2 + 0.35;
    const x = Math.cos(a) * (2.7 + (i % 2) * 0.35);
    const z = terraceZ + Math.sin(a) * (2.7 + (i % 2) * 0.35);
    const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.035, 0.05, 0.8, 5), leaf);
    stem.position.set(x, 0.44, z);
    terraceStatic.add(stem);
    const bloom = new THREE.Mesh(new THREE.SphereGeometry(0.2, 10, 8), i % 2 ? gold : cream);
    bloom.scale.set(1, 0.7, 1);
    bloom.position.set(x, 0.9, z);
    terraceStatic.add(bloom);
  }
  mergeStatic(terraceStatic, { tag: 'sun-terrace-static' });

  // An invisible, generous face for the reticle. It is a plane at the dial's
  // front, so the same mouse, touch, keyboard and controller ray drives it.
  const hitPlane = new THREE.Mesh(
    new THREE.PlaneGeometry(4.5, 4.5),
    new THREE.MeshBasicMaterial({ transparent: true, opacity: 0, depthWrite: false, side: THREE.DoubleSide }),
  );
  hitPlane.position.set(0, 3.18, 0.58);
  base.add(hitPlane);

  mergeStatic(staticGroup, { tag: 'sun-clock-static' });

  let angle = SUNDIAL_MARKS[0].angle;
  let roundIndex = 0;
  let gateT = 0;
  let gateTarget = 0;
  let opened = false;
  let ready = false;
  const raycaster = new THREE.Raycaster();
  const _point = new THREE.Vector3();

  const applyGate = (t) => {
    gateDoors[0].pivot.rotation.y = -t * 1.35;
    gateDoors[1].pivot.rotation.y = t * 1.35;
    gateVeil.material.opacity = 0.22 * (1 - t);
    gateVeil.visible = t < 0.98;
    sunstoneGlow.material.opacity = 0.12 + t * 0.34;
    sunstone.scale.setScalar(0.82 + t * 0.18);
  };

  const mechanism = {
    group: root,
    setRound(index) {
      roundIndex = Math.max(0, Math.min(marks.length - 1, Number(index) || 0));
      for (const item of marks) {
        const active = item.index === roundIndex;
        item.iconMat.opacity = active ? 1 : 0.55;
        item.ring.material.opacity = active ? 0.95 : 0.42;
        item.glow.material.opacity = active ? 0.28 : 0.08;
      }
    },
    setShadow(next) {
      if (!Number.isFinite(Number(next))) return;
      angle = Math.max(-1.28, Math.min(1.28, Number(next)));
      shadowPivot.rotation.z = -angle;
      const near = Math.abs(angle - (marks[roundIndex]?.mark.angle ?? 0)) < 0.22;
      shadowMat.opacity = near ? 0.95 : 0.72;
      shadowEdge.material.emissiveIntensity = near ? 1.2 : 0.55;
      shadowTip.material.emissiveIntensity = near ? 1.2 : 0.45;
    },
    dialPoint(camera) {
      if (!camera) return null;
      raycaster.setFromCamera({ x: 0, y: 0 }, camera);
      const hit = raycaster.intersectObject(hitPlane, false)[0];
      if (!hit) return null;
      const local = hitPlane.worldToLocal(hit.point.clone());
      if (Math.hypot(local.x, local.y) > 2.2) return null;
      return { x: local.x / 1.95, y: local.y / 1.95 };
    },
    open(animate = true) {
      opened = true;
      gateTarget = 1;
      if (!animate) {
        gateT = 1;
        applyGate(1);
      }
    },
    blockPlayer(pos) {
      if (opened) return null;
      const cx = island.zone.origin.x + SUNDIAL_POCKET.x;
      const cz = island.zone.origin.z + SUNDIAL_POCKET.z;
      const dx = pos.x - cx;
      const dz = pos.z - cz;
      const d = Math.hypot(dx, dz);
      if (d >= SUNDIAL_POCKET.r) return null;
      const safe = SUNDIAL_POCKET.r + 0.15;
      return { x: cx + (dx / (d || 1)) * safe, z: cz + (dz / (d || 1)) * safe };
    },
    update(dt, time, camera, calm) {
      if (gateT !== gateTarget) {
        gateT = calm ? gateTarget : Math.min(gateTarget, gateT + dt / 1.15);
        applyGate(gateT);
      }
      handleGlow.material.opacity = ready ? 0.22 + Math.sin(time * 2.4) * 0.09 : 0.05;
      handle.scale.setScalar(ready ? 1.05 + Math.sin(time * 2.4) * 0.025 : 1);
      sunHalo.material.opacity = calm ? 0.15 : 0.15 + Math.sin(time * 1.2) * 0.035;
      sunGroup.rotation.z = calm ? 0 : Math.sin(time * 0.35) * 0.04;
      for (const item of marks) {
        const active = item.index === roundIndex;
        item.glow.material.opacity = active ? 0.24 + (calm ? 0 : Math.sin(time * 2.1 + item.index) * 0.06) : 0.06;
      }
      if (opened) {
        sunstone.rotation.y += dt * (calm ? 0 : 0.6);
        sunstoneGlow.material.opacity = 0.34 + (calm ? 0 : Math.sin(time * 1.4) * 0.08);
      }
    },
    _setReady(on) { ready = !!on; },
  };

  const dialHandle = {
    id: 'dial',
    group: base,
    state: 'sleep',
    setState(next) {
      this.state = next;
      if (next === 'active' || next === 'correct') mechanism._setReady(true);
      if (next === 'sleep') mechanism._setReady(false);
    },
    setGlyph() {},
    worldPoint(out = new THREE.Vector3()) {
      base.updateWorldMatrix(true, false);
      _point.set(0, 3.18, 0.58);
      base.localToWorld(_point);
      return out.copy(_point);
    },
    update() {},
  };

  mechanism.setRound(0);
  mechanism.setShadow(angle);
  return {
    group: root,
    handle: dialHandle,
    marks,
    update: mechanism.update,
    open: mechanism.open,
    blockPlayer: mechanism.blockPlayer,
    dialPoint: mechanism.dialPoint,
    setShadow: mechanism.setShadow,
    setRound: mechanism.setRound,
    setReady: mechanism._setReady,
    sunstonePoint(out = new THREE.Vector3()) {
      base.updateWorldMatrix(true, false);
      return sunstone.getWorldPosition(out);
    },
  };
}

function buildStoryTree(island, def, accent) {
  const root = new THREE.Group();
  const gy = island.heightAtLocal(def.at.x, def.at.z);
  const base = new THREE.Group();
  base.position.set(def.at.x, gy, def.at.z);
  base.rotation.y = Math.atan2(def.faceTo.x - def.at.x, def.faceTo.z - def.at.z);
  root.add(base);

  const staticGroup = new THREE.Group();
  base.add(staticGroup);
  const wood = mat(0x9a6a48, { rough: 0.9 });
  const woodDark = mat(0x6d4738, { rough: 0.95 });
  const stone = mat(0x8d87a8);
  const stoneDark = mat(0x6c6688);
  const leaf = mat(island.zone.palette.leaf, { rough: 0.92 });
  const leafAlt = mat(island.zone.palette.leafAlt, { rough: 0.95 });
  const lampTint = def.lampTint ?? null;

  // A low paved ring, not a platform: the child walks up to the book.
  const deck = new THREE.Mesh(new THREE.CylinderGeometry(4.9, 5.2, 0.13, 16), stoneDark);
  deck.position.y = 0.065;
  staticGroup.add(deck);
  const deckInlay = new THREE.Mesh(
    new THREE.TorusGeometry(3.55, 0.055, 6, 36),
    mat(accent, { rough: 0.5, emissive: accent, emissiveIntensity: 0.18 }),
  );
  deckInlay.rotation.x = Math.PI / 2;
  deckInlay.position.y = 0.15;
  staticGroup.add(deckInlay);
  for (let i = 0; i < 12; i += 1) {
    const a = (i / 12) * Math.PI * 2;
    const chip = new THREE.Mesh(new THREE.DodecahedronGeometry(0.16, 0), mat(i % 2 ? 0x77739a : 0xa39ec0));
    chip.position.set(Math.cos(a) * 4.85, 0.11, Math.sin(a) * 4.85);
    chip.scale.set(1, 0.45, 1);
    staticGroup.add(chip);
  }

  // The tree behind the book: a broad trunk and two friendly boughs.
  const trunk = new THREE.Mesh(new THREE.CylinderGeometry(0.72, 1.03, 5.8, 8), wood);
  trunk.position.set(0, 3.1, -3.1);
  trunk.rotation.z = -0.06;
  staticGroup.add(trunk);
  for (const [side, tilt] of [[-1, 0.55], [1, -0.45]]) {
    const branch = new THREE.Mesh(new THREE.CylinderGeometry(0.22, 0.42, 3.8, 7), wood);
    branch.position.set(side * 1.35, 5.0, -3.0);
    branch.rotation.z = tilt;
    staticGroup.add(branch);
  }
  // 616: the crown blobs sat on the trunk top and bough tips and cut them, the
  // lantern cords/caps/spheres and each other. They now form a canopy above
  // the boughs (z -3.95, behind the lanterns), each blob clear of the others.
  for (const [x, y, z, s] of [
    [-5.15, 7.2, -3.95, 0.9], [5.15, 7.15, -3.95, 0.95], [-2.8, 7.95, -3.95, 1.2],
    [2.8, 7.95, -3.95, 1.3], [0, 8.45, -3.95, 1.4],
  ]) {
    const crown = new THREE.Mesh(new THREE.DodecahedronGeometry(s, 0), leaf);
    crown.position.set(x, y, z);
    crown.scale.set(1, 0.72, 0.9);
    crown.rotation.y = x * 0.3;
    staticGroup.add(crown);
  }
  // 616: the four tufts sat on the old blobs; they now cap four canopy blobs.
  for (const [x, y, z] of [[-2.8, 9.15, -3.95], [2.8, 9.22, -3.95], [0, 9.79, -3.95], [5.15, 8.16, -3.95]]) {
    const tuft = new THREE.Mesh(new THREE.DodecahedronGeometry(0.55, 0), leafAlt);
    tuft.position.set(x, y, z);
    tuft.scale.set(1, 0.55, 0.8);
    staticGroup.add(tuft);
  }

  // Nine lanterns on the boughs. Each is a real light that wakes with a page.
  const lanternSpecs = [
    [-3.7, 4.9, -1.7], [-2.1, 5.7, -2.1], [-0.2, 6.0, -2.3], [1.7, 5.7, -2.1], [3.6, 4.9, -1.7],
    [-2.8, 3.9, 0.6], [-1.0, 4.2, 1.05], [1.0, 4.2, 1.05], [2.8, 3.9, 0.6],
  ];
  // The nine lanterns are one instanced shell mesh and one glow point cloud:
  // two draws for the whole bough instead of twenty-seven. Each instance still
  // wakes on its own page, so the sequence reads one page at a time.
  const lanterns = lanternSpecs.map(([x, y, z], i) => {
    const cord = new THREE.Mesh(new THREE.CylinderGeometry(0.022, 0.022, 1.15, 5), woodDark);
    cord.position.set(x, y + 0.58, z);
    staticGroup.add(cord);
    return { baseX: x, baseY: y, baseZ: z, tint: lampTint ?? (i % 2 ? 0xffe6b0 : accent) };
  });
  const lanternMesh = new THREE.InstancedMesh(
    new THREE.SphereGeometry(0.28, 8, 6),
    mat(0xffffff, { rough: 0.45, emissive: 0xffb85c, emissiveIntensity: 0.24 }),
    lanterns.length,
  );
  lanternMesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  base.add(lanternMesh);
  for (const lamp of lanterns) {
    // A dark cap above each paper globe: the shape that says "lantern" rather
    // than "floating rock". Nine caps merge into one draw with the cords.
    const cap = new THREE.Mesh(new THREE.CylinderGeometry(0.12, 0.14, 0.09, 6), woodDark);
    cap.position.set(lamp.baseX, lamp.baseY + 0.3, lamp.baseZ);
    staticGroup.add(cap);
    const glow = makeSprite(lamp.tint, 1.35, 0);
    glow.position.set(lamp.baseX, lamp.baseY, lamp.baseZ + 0.34);
    base.add(glow);
    lamp.glow = glow;
  }

  // The storybook: a standing open book on a low lectern, with one page the
  // tree repaints for every question. The page faces the approach.
  const lectern = new THREE.Mesh(new THREE.CylinderGeometry(0.42, 0.62, 1.15, 7), woodDark);
  lectern.position.set(0, 0.66, 0.7);
  staticGroup.add(lectern);
  const lecternTop = new THREE.Mesh(new THREE.BoxGeometry(2.7, 0.18, 1.4), wood);
  lecternTop.position.set(0, 1.23, 0.7);
  lecternTop.rotation.x = -0.08;
  staticGroup.add(lecternTop);
  const cover = new THREE.Mesh(new THREE.BoxGeometry(2.5, 0.14, 2.0), mat(def.coverColour ?? 0x5b4a8a, { rough: 0.8 }));
  cover.position.set(0, 1.45, 0.6);
  cover.rotation.x = -0.3;
  staticGroup.add(cover);
  const frame = new THREE.Mesh(new THREE.BoxGeometry(2.35, 2.0, 0.18), mat(0xb6b0cc, { rough: 0.75 }));
  frame.position.set(0, 2.45, 0.35);
  staticGroup.add(frame);
  const pageMat = new THREE.MeshBasicMaterial({
    map: glyphTexture(def.rounds?.[0]?.page ?? { kind: 'mystery' }),
    transparent: true,
    depthWrite: false,
  });
  const page = new THREE.Mesh(new THREE.PlaneGeometry(1.75, 1.75), pageMat);
  page.position.set(0, 2.45, 0.45);
  page.renderOrder = 3;
  base.add(page);
  const pageGlow = makeSprite(accent, 3.3, 0.06);
  pageGlow.position.set(0, 2.45, 0.3);
  base.add(pageGlow);
  const ribbon = new THREE.Mesh(new THREE.BoxGeometry(0.16, 0.72, 0.04), mat(def.ribbonColour ?? 0xff9ec4, { rough: 0.6 }));
  ribbon.position.set(0.78, 1.65, 0.55);
  ribbon.rotation.z = 0.2;
  staticGroup.add(ribbon);

  // The Library is a sister place, not a second copy of the first tree: a
  // small stack of borrowed books waits on the lectern, and the cover, ribbon
  // and lanterns use its own colours. They merge into the static tree draw.
  if (def.library) {
    [0x4a8a6a, 0xa85a5a, 0x4a6a9a].forEach((colour, i) => {
      const borrowed = new THREE.Mesh(
        new THREE.BoxGeometry(1.35, 0.16, 0.98),
        mat(colour, { rough: 0.82 }),
      );
      borrowed.position.set(2.05, 1.34 + i * 0.17, 0.64);
      borrowed.rotation.y = -0.22 + i * 0.06;
      staticGroup.add(borrowed);
    });
  }

  // Eight five-petal blossoms, one instanced head mesh. The stems are static and
  // merge with the rest of the tree; only the opening heads stay animated.
  const petals = [];
  for (let p = 0; p < 5; p += 1) {
    const pa = (p / 5) * Math.PI * 2;
    const petal = new THREE.SphereGeometry(0.19, 6, 5);
    petal.scale(1, 0.5, 1);
    petal.translate(Math.cos(pa) * 0.2, 0, Math.sin(pa) * 0.2);
    petals.push(petal);
  }
  const flowerGeo = mergeGeometries(petals, false) ?? new THREE.DodecahedronGeometry(0.27, 0);
  const flowerMat = mat(0xffffff, { rough: 0.7, emissive: accent, emissiveIntensity: 0.12 });
  const flowers = [];
  for (let i = 0; i < 8; i += 1) {
    const a = (i / 8) * Math.PI * 2;
    const x = Math.cos(a) * 4.2;
    const z = Math.sin(a) * 4.2;
    const stem = new THREE.Mesh(new THREE.CylinderGeometry(0.035, 0.05, 0.55, 5), leaf);
    stem.position.set(x, 0.48, z);
    staticGroup.add(stem);
    flowers.push({ x, z, tint: i % 2 ? 0xffe08a : 0xffb3d9 });
  }
  const flowerMesh = new THREE.InstancedMesh(flowerGeo, flowerMat, flowers.length);
  flowerMesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  flowers.forEach((flower, i) => {
    flowerMesh.setColorAt(i, new THREE.Color(flower.tint));
    flowerMesh.setMatrixAt(i, new THREE.Matrix4().makeScale(0.18, 0.18, 0.18));
  });
  flowerMesh.instanceColor.needsUpdate = true;
  base.add(flowerMesh);

  mergeStatic(staticGroup, { tag: 'story-tree-static' });

  let lit = 0;
  let round = 0;
  let solved = false;
  let bloom = 0;
  const paintPage = (index) => {
    const spec = def.rounds?.[index]?.page ?? { kind: 'mystery' };
    const old = pageMat.map;
    pageMat.map = glyphTexture(spec);
    pageMat.needsUpdate = true;
    old?.dispose();
  };
  const dummy = new THREE.Object3D();
  const tint = new THREE.Color();
  const lightLanterns = (count) => {
    lit = Math.max(0, Math.min(9, Math.trunc(Number(count) || 0)));
    for (const [i, lamp] of lanterns.entries()) {
      const on = i < lit;
      dummy.position.set(lamp.baseX, lamp.baseY, lamp.baseZ);
      dummy.rotation.set(0, 0, 0);
      const scale = on ? 1.12 : 1;
      dummy.scale.set(scale, scale * 1.18, scale);
      dummy.updateMatrix();
      lanternMesh.setMatrixAt(i, dummy.matrix);
      lanternMesh.setColorAt(i, tint.setHex(on ? lamp.tint : 0x5c516b));
      if (lamp.glow) {
        lamp.glow.material.color.setHex(lamp.tint);
        lamp.glow.material.opacity = on ? 0.38 : 0;
      }
    }
    lanternMesh.instanceMatrix.needsUpdate = true;
    if (lanternMesh.instanceColor) lanternMesh.instanceColor.needsUpdate = true;
    pageGlow.material.opacity = 0.05 + lit * 0.025;
  };
  lightLanterns(0);

  const ox = island.zone.origin.x + def.at.x;
  const oz = island.zone.origin.z + def.at.z;
  const blockPlayer = (pos) => {
    if (solved) return null;
    const dx = pos.x - ox;
    const dz = pos.z - oz;
    const d = Math.hypot(dx, dz);
    // The Library's lectern has a wide open book and a roof-high page frame.
    // Keep the child at the stone line so the camera never slides under the
    // cover and fills the screen with a green slab.
    const r = def.library ? 3.15 : 1.75;
    if (d >= r) return null;
    if (d < 0.01) return { x: ox, z: oz + r };
    return { x: ox + (dx / d) * r, z: oz + (dz / d) * r };
  };

  return {
    group: root,
    blockPlayer,
    applyStep(count) {
      // Nine lanterns, any number of pages: a nine-page tree lights one per
      // page, and the Library's twenty-seven pages light one every three, so
      // the bough still fills exactly once and never reaches page nine early.
      const total = Math.max(1, def.rounds?.length ?? 1);
      const answered = Math.max(0, Math.trunc(Number(count) || 0));
      lightLanterns(total <= 9 ? answered : Math.ceil((answered / total) * 9));
    },
    setRound(index) {
      const last = Math.max(0, (def.rounds?.length ?? 1) - 1);
      round = Math.max(0, Math.min(last, Math.trunc(Number(index) || 0)));
      paintPage(round);
    },
    open(animate) {
      solved = true;
      bloom = animate ? 0 : 1;
      lightLanterns(9);
      pageMat.color.setHex(0xffffff);
      // The last page becomes a star: the story is complete, not stuck on the
      // place-value question it was solved on.
      const old = pageMat.map;
      pageMat.map = glyphTexture({ kind: 'shape', shape: 'star', color: '#ffe6b0' });
      pageMat.needsUpdate = true;
      old?.dispose();
    },
    update(dt, time, camera, calm) {
      const target = solved ? 1 : Math.min(1, lit / 9);
      bloom += (target - bloom) * Math.min(1, dt * 2.2);
      for (const [i, flower] of flowers.entries()) {
        const open = Math.max(0, Math.min(1, bloom * 1.5 - i * 0.055));
        dummy.position.set(flower.x, 0.8 + (calm ? 0 : Math.sin(time * 0.9 + i) * 0.015), flower.z);
        dummy.rotation.set(0, calm ? 0 : Math.sin(time * 0.7 + i) * 0.2, calm ? 0 : Math.sin(time * 0.9 + i) * 0.04);
        dummy.scale.setScalar(0.18 + open * 0.95);
        dummy.updateMatrix();
        flowerMesh.setMatrixAt(i, dummy.matrix);
      }
      flowerMesh.instanceMatrix.needsUpdate = true;
      for (const [i, lamp] of lanterns.entries()) {
        const swayX = calm ? 0 : Math.sin(time * 0.8 + i * 1.3) * 0.045;
        const swayZ = calm ? 0 : Math.cos(time * 0.7 + i) * 0.035;
        dummy.position.set(lamp.baseX + swayX, lamp.baseY, lamp.baseZ + swayZ);
        dummy.rotation.set(0, 0, 0);
        const scale = i < lit ? 1.12 : 1;
        dummy.scale.set(scale, scale * 1.18, scale);
        dummy.updateMatrix();
        lanternMesh.setMatrixAt(i, dummy.matrix);
        if (lamp.glow) {
          lamp.glow.position.set(lamp.baseX + swayX, lamp.baseY, lamp.baseZ + 0.34 + swayZ);
          if (i < lit) lamp.glow.material.opacity = 0.3 + Math.sin(time * 2 + i) * 0.06;
        }
      }
      lanternMesh.instanceMatrix.needsUpdate = true;
      page.position.y = 2.45 + (calm ? 0 : Math.sin(time * 1.1) * 0.02);
      pageGlow.material.opacity = 0.05 + lit * 0.025 + (solved ? 0.08 : 0);
      deckInlay.material.emissiveIntensity = solved ? 0.65 : 0.18 + lit * 0.035;
      if (solved) {
        page.rotation.y = calm ? 0 : Math.sin(time * 0.6) * 0.02;
      }
    },
  };
}

export function buildPuzzleSite(island, def) {
  const palette = island.zone.palette;
  const accent = palette.accent;
  const site = new THREE.Group();
  let mechanism;
  if (def.kind === 'word') mechanism = buildVeilGate(island, def, accent);
  else if (def.kind === 'count') mechanism = buildCountCrossing(island, def, accent, palette);
  else if (def.kind === 'pattern') mechanism = buildPatternLift(island, def, accent);
  // The blending arch is the pattern lift's skeleton: an arch of empty
  // sockets that fills as each sound is earned. Same mechanics, new question.
  else if (def.kind === 'blend') {
    // The arch lifts a shelf; the words tree opens a door. One mechanism
    // family, but a child should meet a new place rather than a clone.
    mechanism = def.mechanism === 'hollow-tree'
      ? buildHollowWordTree(island, def, accent)
      : def.mechanism === 'tide-pool'
        ? buildTidePool(island, def, accent)
        : buildPatternLift(island, def, accent);
  }
  // The counting crossing is the count gate's brook, built one stone at a
  // time: every number the child zaps raises the next sleeping stone.
  else if (def.kind === 'measure') mechanism = buildMeasureBridge(island, def, accent);
  else if (def.kind === 'rhythm') mechanism = buildRhythmGlade(island, def, accent);
  else if (def.kind === 'trace') mechanism = buildTraceWriter(island, def, accent);
  else if (def.kind === 'lesson') mechanism = buildStoryTree(island, def, accent);
  else if (def.kind === 'sundial') mechanism = buildSundial(island, def, accent);
  else if (def.kind === 'groups') mechanism = buildCrateFerry(island, def, accent);
  // The counting cairn is the choose gate: the crossings raise a run of stones,
  // this one asks which number comes after the one Pip says.
  else if (def.kind === 'next') mechanism = buildNumberCairn(island, def, accent);
  else if (def.kind === 'skip') mechanism = buildSkipSpouts(island, def, accent);
  else if (def.kind === 'crossing') mechanism = buildCountCrossing(island, def, accent, palette);
  else if (def.kind === 'add') mechanism = buildShellGate(island, def, accent, palette);
  else mechanism = buildRunePath(island, def, accent);

  site.add(mechanism.group);

  const choices = [];
  if (def.kind === 'sundial') {
    // The dial itself is the aim target. Its handle is already part of the
    // mechanism, so there is no answer row and no separate standing stone.
    if (mechanism.handle) choices.push(mechanism.handle);
  } else {
    for (const choice of def.choices) {
      const stone = buildChoiceStone(choice, accent, def.kind === 'lesson');
      const y = island.heightAtLocal(choice.at.x, choice.at.z);
      stone.group.position.set(choice.at.x, y, choice.at.z);
      stone.baseY = y;
      stone.slotPosition = stone.group.position.clone();
      site.add(stone.group);
      choices.push(stone);
    }
  }

  // The trace slate is the standing stone's face, redrawn as an interactive
  // guide. It is attached to the stone so it turns with the stone's friendly
  // face-the-player behaviour, and it shares the same world-space plane the
  // game raycasts for the reticle sample.
  let traceArt = null;
  if (def.kind === 'trace' && choices[0]) traceArt = buildTraceSheet(choices[0], accent);
  const traceRaycaster = new THREE.Raycaster();

  // The approach: worn flat stones from the island's path to the puzzle, so it
  // reads as a place the path leads to and then stops at.
  const dir = new THREE.Vector3(def.at.x - def.faceTo.x, 0, def.at.z - def.faceTo.z);
  const len = dir.length() || 1;
  dir.multiplyScalar(1 / len);
  for (let i = 1; i <= 5; i++) {
    const x = def.at.x - dir.x * (4.5 + i * 1.35);
    const z = def.at.z - dir.z * (4.5 + i * 1.35);
    const slab = new THREE.Mesh(new THREE.CylinderGeometry(0.62, 0.7, 0.09, 7), mat(0x9aa08c, { rough: 0.95 }));
    slab.position.set(x, island.heightAtLocal(x, z) + 0.05, z);
    slab.rotation.y = i * 0.7;
    site.add(slab);
  }

  let ready = false;
  let solved = false;
  let roundIndex = -1;
  return {
    def,
    group: site,
    choices,
    get roundIndex() { return roundIndex; },
    get solved() { return solved; },
    get ready() { return ready; },
    setReady(on) {
      ready = on;
      for (const stone of choices) {
        if (stone.state === 'sleep' || stone.state === 'active') stone.setState(on ? 'active' : 'sleep');
      }
    },
    setStateFor(id, state) {
      const stone = choices.find((c) => c.id === id);
      if (stone) stone.setState(state);
    },
    shuffleChoices(rng = Math.random) {
      const slots = reshuffledSlots(choices.map((stone) => stone.slotPosition.clone()), rng);
      choices.forEach((stone, index) => {
        stone.moveTo(slots[index]);
        stone.setState('active');
      });
    },
    applyStep(count) {
      if (mechanism.applyStep) mechanism.applyStep(count);
    },
    setRound(index) {
      roundIndex = index;
      const round = def.rounds?.[index];
      if (round) {
        for (const [i, stone] of choices.entries()) {
          const spec = round.choices?.[i];
          if (!spec) continue;
          stone.id = spec.id;
          stone.choice.id = spec.id;
          stone.choice.glyph = spec.glyph;
          stone.choice.say = spec.say;
          stone.setGlyph(spec.glyph);
          stone.setState(solved ? 'correct' : ready ? 'active' : 'sleep');
        }
      }
      if (mechanism.setRound) mechanism.setRound(index);
    },
    pulseGap(index) {
      if (mechanism.pulseGap) mechanism.pulseGap(index);
    },
    pulseBeat(index) {
      if (mechanism.pulseBeat) mechanism.pulseBeat(index);
    },
    setShadow(angle) {
      mechanism.setShadow?.(angle);
    },
    dialPoint(camera) {
      return mechanism.dialPoint?.(camera) ?? null;
    },
    sunstonePoint() {
      return mechanism.sunstonePoint?.() ?? null;
    },
    /** Where the reticle hits the writing slate, in the slate's normalized
     *  contract space [-1, 1]. Null means the reticle is off the slate. */
    tracePoint(camera) {
      if (!traceArt || !camera) return null;
      traceRaycaster.setFromCamera({ x: 0, y: 0 }, camera);
      const hit = traceRaycaster.intersectObject(traceArt.plane, false)[0];
      if (!hit) return null;
      const local = traceArt.plane.worldToLocal(hit.point.clone());
      return { x: local.x / 0.8, y: local.y / 0.8 };
    },
    traceArt,
    blockPlayer(pos) {
      return mechanism.blockPlayer ? mechanism.blockPlayer(pos) : null;
    },
    surfaceAt(x, z) {
      return mechanism.surfaceAt ? mechanism.surfaceAt(x, z) : null;
    },
    applySolved(nextSolved, animate) {
      solved = nextSolved;
      if (nextSolved) {
        mechanism.open(animate);
        traceArt?.setSolved();
        for (const stone of choices) {
          // The Sun Clock stays live after its gate opens so the three suns can
          // be played again. The solve is already saved; replay never pays a
          // second reward.
          if (def.kind === 'sundial' && def.replayable) stone.setState('active');
          else if (stone.state !== 'correct') stone.setState('correct');
        }
      }
    },
    update(dt, time, camera, calm, player) {
      mechanism.update(dt, time, camera, calm, player);
      for (const stone of choices) stone.update(dt, time, camera, calm);
    },
    centerWorld(out = new THREE.Vector3()) {
      return out.set(
        island.zone.origin.x + def.at.x,
        island.zone.origin.y + island.heightAtLocal(def.at.x, def.at.z) + 1.2,
        island.zone.origin.z + def.at.z
      );
    },
  };
}
