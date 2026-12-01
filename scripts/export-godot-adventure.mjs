import { createOrnamentMesh, paintShape } from '../src/world/ornaments.js';
import { SHOP_ITEMS, priceLine, payLine, coinValueLine, changeLine } from '../src/game/shop.js';
import { ORNAMENTS, shardSpot } from '../src/game/workshop.js';
import { GROTTO } from '../src/game/hubBloom.js';
import { subjectOfStation } from '../src/game/progress.js';
// Run after npm ci and npm run voice:script. The native canvas dependency is
// only used for this offline bake. Pass the path to its installed entry point.
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, writeFileSync } from 'node:fs';
import * as THREE from 'three';
import { GARDEN, ZONES, ZONE_STAR_ORDER } from '../src/content.js';
import { lineForText } from '../src/dialogue.js';
import { Island } from '../src/world/terrain.js';
import { buildScatter, buildSkyIslands } from '../src/world/props.js';
import { CURIO_AGAIN, CURIO_LINES, CURIO_REGROW, GATHER_TYPES, stoneFact } from '../src/game/curios.js';
import { ARBOR_EMPTY, ARBOR_HINT, ARBOR_LINES, BASKET_HINT, GIFT_EMPTY, GIFT_FULL, GIFT_LINES, MOON_PHASES } from '../src/game/gifts.js';
import { HOLLOW, HOLLOW_GATES, HOLLOW_LOOT } from '../src/game/hollow.js';
import { TOOL_INFO } from '../src/game/tools.js';
import { Whisk } from '../src/world/whisk.js';
import { CurioField } from '../src/world/curios.js';
import { dressLanternHollow } from '../src/world/lanternHollow.js';
import { buildPuzzleSite } from '../src/world/puzzleArt.js';
import { glyphTexture } from '../src/world/textures.js';
import { WORLD_PUZZLES } from '../src/game/worldPuzzles.js';
import { SECRETS } from '../src/game/secrets.js';
import { mulberry32 } from '../src/engine/utils.js';
import { CreatureManager } from '../src/game/creatures.js';
import { bakeInstanceBatches, writeModel } from './godot-model-bake.mjs';

const [apk, canvasModule = '@napi-rs/canvas', fontPath] = process.argv.slice(2);
if (!apk) throw new Error('Pass the beta.48 Android APK as the first argument.');
const { createCanvas, GlobalFonts } = createRequire(import.meta.url)(canvasModule);
if (fontPath) GlobalFonts.registerFromPath(fontPath, 'Fredoka Variable');
globalThis.document = { createElement: () => createCanvas(256, 256) };
Math.random = mulberry32(4197);

const output = 'godot/assets';
const voices = new Map();
const glyphs = new Map();
const text = (caption) => {
  if (!caption) return [];
  const clip = lineForText(caption);
  if (!clip) throw new Error(`No released voice line for ${caption}`);
  voices.set(clip.id, caption);
  return [clip.id, caption];
};
const glyph = (spec) => {
  if (!spec) return -1;
  const key = JSON.stringify(spec);
  if (!glyphs.has(key)) glyphs.set(key, { index: glyphs.size, spec });
  return glyphs.get(key).index;
};
const padKey = (pad) => String(pad.key ?? pad.text ?? pad.count ?? pad.shape);
function addWalkSurface(art, site, spec) {
  const vertices = [];
  const step = 0.45;
  for (let iz = -33; iz < 33; iz++) {
    for (let ix = -33; ix < 33; ix++) {
      const x = spec.at.x + ix * step;
      const z = spec.at.z + iz * step;
      const height = site.surfaceAt(x + step * 0.5, z + step * 0.5);
      if (!Number.isFinite(height)) continue;
      vertices.push(x, height, z, x, height, z + step, x + step, height, z,
        x + step, height, z, x, height, z + step, x + step, height, z + step);
    }
  }
  if (!vertices.length) return;
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute('position', new THREE.Float32BufferAttribute(vertices, 3));
  geometry.computeVertexNormals();
  const surface = new THREE.Mesh(geometry, new THREE.MeshStandardMaterial());
  surface.name = 'WalkSurface';
  art.add(surface);
}
const MARKET = { x: 11, z: 10 }; // Original beta market position.
const modelZones = ZONES;
const optionalKinds = new Set(['word', 'count', 'add', 'sound', 'blend', 'crossing', 'skip', 'groups', 'pattern', 'next', 'lesson', 'measure', 'rhythm']);
const optionalPuzzles = WORLD_PUZZLES.filter(p => optionalKinds.has(p.kind));
const data = { star_order: ZONE_STAR_ORDER, zones: {}, lines: {} };

for (const [key, caption] of Object.entries({
  arches: 'Choose a glowing arch. Each one leads somewhere new.',
  explore: 'Explore this island. Find a glowing sign, listen to Pip, and zap your answer.',
  watch: 'Watch the order, then copy it. One, two, three. Ready?',
  copy: 'Now you! Same order!',
  retry: 'Almost! Try once more.',
  praise: 'You did it!',
  collect: 'You solved every sign here! A Starberry is waiting in the middle of the island. Follow the beam of light!',
  found: 'You found a Starberry! Beautiful work!',
  home: 'You found this island’s Starberry. Walk back through the glowing arch to the meadow, or stay and explore.',
  wake: 'You found all five Starberries! Bring them to the Star Tree in the meadow!',
  ending: 'You did it! The Star Tree is awake, and every light in the hollow is singing.',
  bolt: TOOL_INFO.bolt.line,
  whisk: TOOL_INFO.whisk.line,
  hollow: 'This is Lantern Hollow. Everything here is made of quiet light.',
  sleepy: HOLLOW.asleep,
  awake: HOLLOW.wake,
  thanks: 'Thank you, explorer. The meadow will remember you forever.',
})) data.lines[key] = text(caption);

for (const definition of modelZones) {
  const zone = { ...definition, origin: { x: 0, y: 0, z: 0 } };
  const island = new Island(zone);
  island.surface.name = 'Walkable';
  const point = ({ x, z }) => [x, island.heightAtLocal(x, z), z];
  const yaw = (from, to) => Math.atan2(to.x - from.x, to.z - from.z);
  const station = (s) => ({
    id: s.id, subject: s.learn, study: subjectOfStation(s, zone.id), kind: s.type, at: point(s),
    yaw: s.faceTo ? yaw(s, s.faceTo) : 0,
    sign: glyph(s.sign), pattern: (s.pattern ?? []).map(glyph),
    choices: s.pads.map(p => ({ key: padKey(p), glyph: glyph(p) })),
    answers: (s.answerKeys ?? [s.answerKey]).map(String),
    prompt: text(s.prompt), hint: text(s.hint),
  });
  const choices = (items) => items.map(c => ({ key: String(c.id), glyph: glyph(c.glyph), say: text(c.say) }));
  const puzzle = (p) => {
    const entry = {
      id: p.id, subject: p.title, study: p.subject, kind: p.sequence ? 'sequence' : 'pick', mechanism: p.mechanism ?? p.kind,
      at: point(p.at), yaw: yaw(p.at, p.faceTo ?? { x: 0, z: 0 }),
      sign: glyph({ kind: 'mystery' }), pattern: [],
      choices: choices(p.choices), answers: (p.sequence ?? [p.answer]).map(String),
      prompt: text(p.instruction), hint: text(p.hint), success: text(p.success),
      wrong: text(p.wrong), reward: 8,
    };
    if (p.kind === 'lesson' || p.kind === 'next') {
      entry.kind = 'pages';
      entry.rounds = p.rounds.map(r => ({
        ask: text(r.line), praise: text(r.success), answer: String(r.answer ?? r.next),
        sign: glyph(r.page ?? { kind: 'number', text: String(r.from) }),
        choices: r.choices ? choices(r.choices) : entry.choices,
      }));
    }
    if (p.kind === 'rhythm') {
      entry.kind = 'rhythm';
      entry.rounds = p.rounds.map(r => ({ ask: text(r.line), beats: r.beats }));
    }
    return entry;
  };
  if (zone.id === 'meadow') {
    data.hub = {
      market: { at: point(MARKET), items: SHOP_ITEMS.map(item => ({
        id: item.id, name: item.name, price: item.price, quote: text(priceLine(item)),
        pay: text(payLine(item)), confirmation: text(item.line),
        glyph: glyph({ kind: 'ornament', shape: item.shape }),
      })), coin: [10, 20, 50].map(coinValueLine).map(text),
      change: [0, 10, 20, 30, 40].map(changeLine).map(text),
        short: Array.from({ length: Math.max(...SHOP_ITEMS.map(item => item.price)) }, (_, i) =>
          text(`You need ${i + 1} more sparkles for that. Sparkles hide all over the islands!`)) },
      ornaments: ORNAMENTS.map(item => ({
        ...item, collect: text(item.line), hang: text(item.placeLine),
        icon: glyph({ kind: 'ornament', shape: item.shape }),
      })),
      keepsakes: SECRETS.map(s => ({ id: s.id, name: s.name, color: s.color, trophy: s.trophy })),
      grotto: { at: point(GROTTO.local), line: text(GROTTO.line), reward: GROTTO.sparkles },
      onboarding: ['Hello! I am Pip. I am so glad you came.', 'Look! This is how I walk.',
        'And this is how I look around.', 'When you are ready, press the big glowing button. I will wait right here.'].map(text),
    };
  }
  const puzzles = optionalPuzzles.filter(p => p.zone === zone.id);
  if (puzzles.length) {
    const mechanisms = new THREE.Scene();
    for (const [index, spec] of puzzles.entries()) {
      const steps = ['crossing', 'measure'].includes(spec.kind) ? spec.sequence.length : 1;
      for (let step = 0; step <= steps; step++) {
        const solved = step === steps;
        const site = buildPuzzleSite(island, spec);
        if (solved) {
          site.applyStep(spec.sequence?.length ?? spec.rounds?.length ?? 1);
          site.applySolved(true, false);
          // Resolve animated transforms to their solved resting poses.
          for (let i = 0; i < 140; i++) site.update(1 / 30, i / 30, null, true, null);
        } else if (step > 0) {
          site.applyStep(step);
          for (let i = 0; i < 100; i++) site.update(1 / 30, i / 30, null, true, null);
        }
        const art = site.group.children[0];
        art.name = `Puzzle${index}${solved ? 'Open' : step === 0 ? 'Closed' : `Step${step}`}`;
        const remove = [];
        art.traverse(node => {
          if (!node.isMesh) return;
          const materials = Array.isArray(node.material) ? node.material : [node.material];
          if (materials.some(m => m.map?.isCanvasTexture || m.isShaderMaterial)) remove.push(node);
        });
        for (const node of remove) node.removeFromParent();
        addWalkSurface(art, site, spec);
        mechanisms.add(art);
      }
    }
    await writeModel(`${zone.id}-puzzles`, mechanisms);
  }
  const curioScene = new THREE.Scene();
  const curioField = new CurioField({ island, zone });
  const curios = curioField.items.map((item, index) => {
    item.group.name = `Curio${index}`;
    curioScene.add(item.group);
    return {
      model: item.group.name, kind: item.type,
      gather: GATHER_TYPES.includes(item.type), regrow: CURIO_REGROW[item.type] ?? 0,
      effect: text(item.type === 'stone' ? stoneFact(item.id) : CURIO_LINES[item.type]),
      regrowth: text(CURIO_AGAIN[item.type]),
    };
  });
  await writeModel(`${zone.id}-curios`, curioScene);
  if (zone.id === 'meadow') {
    data.garden = {
      at: point(GARDEN), yaw: yaw(GARDEN, GARDEN.faceTo),
      gifts: Object.fromEntries(Object.entries(GIFT_LINES).map(([kind, lines]) => [kind, {
        filled: lines.map(text), empty: text(GIFT_EMPTY[kind]), full: text(GIFT_FULL[kind]),
        gathered: text(BASKET_HINT[kind]),
      }])),
      arbor: ARBOR_LINES.map(text), full: text(ARBOR_HINT), empty: text(ARBOR_EMPTY),
      phases: MOON_PHASES.map(phase => ({ line: text(phase.line), glow: phase.glow, angle: phase.angle })),
    };
  }
  const creatures = new THREE.Scene();
  const manager = new CreatureManager(creatures);
  manager.buildZone(zone, (x, z) => island.heightAtLocal(x, z));
  const friends = [];
  for (let i = 0; i < manager.creatures.length; i++) {
    const creature = manager.creatures[i];
    const spec = zone.creatures[i];
    if (spec.kind !== 'puff' || (zone.id === 'meadow' && i === 0)) continue;
    const name = `Friend${i}`;
    creature.group.name = name;
    creature.group.position.set(0, 0, 0);
    friends.push({ id: name, at: point(spec), fact: text(`This is a ${spec.species}. ${spec.fact}`) });
  }
  for (const child of [...creatures.children]) {
    if (!friends.some(friend => friend.id === child.name)) child.removeFromParent();
  }
  await writeModel(`${zone.id}-friends`, creatures);

  if (zone.id !== 'meadow') {
    buildScatter(island, [
      { x: 0, z: 0, r: 7 }, { ...zone.spawn, r: 7 },
      ...zone.stations.map(s => ({ ...s, r: 8 })),
      ...zone.portals.map(p => ({ ...p, r: 6 })),
      ...puzzles.map(p => ({ ...p.at, r: 7 })),
    ]);
    if (zone.id === "hollow") dressLanternHollow(island);
    bakeInstanceBatches(island);
    const scene = new THREE.Scene();
    scene.add(island.group);
    buildSkyIslands(scene, zone);
    await writeModel(zone.id, scene);
  }

  if (zone.id === 'peaks') {
    const writer = WORLD_PUZZLES.find(p => p.kind === 'trace');
    data.sky_writer = {
      id: writer.id, at: point(writer.at), yaw: yaw(writer.at, writer.faceTo),
      prompt: text(writer.instruction), complete: text(writer.success),
      rounds: writer.rounds.map(r => ({
        name: r.name, intro: text(r.line), turn: text(r.turn), hint: text(r.hint),
        praise: text(r.success), strokes: r.strokes.map(s => s.points),
      })),
    };
  }
  if (zone.id === 'meadow') {
    const clock = WORLD_PUZZLES.find(p => p.kind === 'sundial');
    data.sun_clock = {
      id: clock.id, at: point(clock.at), yaw: yaw(clock.at, clock.faceTo),
      terrace: point(clock.pocket), prompt: text(clock.instruction), hint: text(clock.hint),
      wrong: text(clock.wrong), success: text(clock.success), replay: text(clock.replay),
      replay_success: text(clock.replaySuccess), discovery: text(clock.discovery),
      sun: glyph({ kind: 'picture', picture: 'sun' }),
      rounds: clock.rounds.map(r => ({ angle: r.angle, color: r.colour, ask: text(r.line), hint: text(r.hint), success: text(r.success) })),
    };
  }

  const rng = mulberry32(Math.floor(definition.origin.x * 13 + definition.origin.z * 7) + zone.sparkles);
  const sparkles = Array.from({ length: zone.sparkles }, () => {
    const angle = rng() * Math.PI * 2;
    const radius = Math.sqrt(rng()) * zone.radius * 0.78;
    const item = point({ x: Math.cos(angle) * radius, z: Math.sin(angle) * radius });
    item[1] += 0.85 + rng() * 0.7;
    return item;
  });
  data.zones[zone.id] = {
    shard: shardSpot(zone) ? point(shardSpot(zone)) : [], name: zone.name, radius: zone.radius, palette: zone.palette,
    spawn: point(zone.spawn), center: point({ x: 0, z: 0 }), friends, sparkles, curios,
    portals: zone.portals.map(p => ({
      to: p.to, at: point(p), yaw: yaw(p, { x: 0, z: 0 }), title: p.label, color: p.color, needs: p.needs ?? "",
    })),
    stations: zone.stations.map(station),
    puzzles: puzzles.map((p, i) => {
      const entry = puzzle(p);
      const direction = new THREE.Vector2(Math.sin(entry.yaw), Math.cos(entry.yaw));
      entry.at = point({ x: p.at.x + direction.x * 4.8, z: p.at.z + direction.y * 4.8 });
      entry.art = i;
      entry.physical_steps = ['crossing', 'measure'].includes(p.kind) ? p.sequence.length : 1;
      return entry;
    }),
    secrets: SECRETS.filter(s => s.zone === zone.id).concat(zone.id === 'hollow' ? HOLLOW_LOOT.map(s => ({
      ...s, at: { x: s.x, z: s.z }, trophy: s.kind, color: s.colour, hidden: s.line,
      gate: s.gate ? HOLLOW_GATES.find(g => g.id === s.gate) : null,
    })) : []).map(s => ({
      id: s.id, at: point(s.at), color: s.color, trophy: s.trophy, name: s.name,
      reward: s.sparkles, found: text(s.hidden),
      gate: s.gate ? { id: s.gate.id, kind: s.gate.kind, at: point(s.gate.at ?? s.gate), teach: text(s.gate.teach), open: text(s.gate.open) } : null,
    })),
  };
}

const view = new THREE.PerspectiveCamera();
const toolScene = new THREE.Scene();
const whisk = new Whisk(view, toolScene, null);
whisk.group.visible = true;
whisk.group.position.set(0, 0, 0);
whisk.group.rotation.set(0, 0, 0);
whisk.group.name = 'Leafwhisk';
whisk.fan.name = 'IntakeFan';
toolScene.add(whisk.group);
await writeModel('leafwhisk', toolScene);
const ornaments = new THREE.Scene();
for (const item of ORNAMENTS) {
  const model = createOrnamentMesh(item.shape);
  model.name = `Ornament-${item.id}`;
  ornaments.add(model);
}
await writeModel('ornaments', ornaments);

for (const directory of ['glyphs', 'adventure_voice']) mkdirSync(`${output}/${directory}`, { recursive: true });
const cells = 8;
const tile = 192;
const pageSize = cells * cells;
const entries = [...glyphs.values()];
for (let start = 0; start < entries.length; start += pageSize) {
  const page = entries.slice(start, start + pageSize);
  const canvas = createCanvas(cells * tile, Math.ceil(page.length / cells) * tile);
  const ctx = canvas.getContext('2d');
  page.forEach(({ spec }, i) => {
    const x = (i % cells) * tile;
    const y = Math.floor(i / cells) * tile;
    if (spec.kind === 'ornament') {
      ctx.save();
      ctx.translate(x, y);
      paintShape(ctx, spec.shape, tile, { plate: true });
      ctx.restore();
    } else {
      ctx.drawImage(glyphTexture(spec).image, x, y, tile, tile);
    }
  });
  writeFileSync(`${output}/glyphs/page-${start / pageSize}.png`, canvas.toBuffer('image/png'));
}

for (const [id] of voices) {
  const opus = execFileSync('unzip', ['-p', apk, `assets/public/voice/${id}.ogg`]);
  if (existsSync(`${output}/adventure_voice/${id}.ogg`)) continue;
  execFileSync('ffmpeg', ['-nostdin', '-v', 'error', '-y', '-i', 'pipe:0', '-c:a', 'libvorbis', '-q:a', '4',
    `${output}/adventure_voice/${id}.ogg`], { input: opus });
}
writeFileSync('godot/world/adventure/content.json', JSON.stringify(data, null, 2) + '\n');
console.log(`Baked ${modelZones.length} worlds, ${glyphs.size} glyphs and ${voices.size} recordings.`);
