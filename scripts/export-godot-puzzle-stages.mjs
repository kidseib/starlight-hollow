// Rebuild only the `<zone>-puzzles.glb` stage models from src/world/puzzleArt.js.
//
// This is the puzzle-stage part of scripts/export-godot-adventure.mjs (same
// buildPuzzleSite calls, same step/solved loops, same node names, same walk
// surface and the same writeModel bake), split out so a puzzle art change can
// be rebuilt without the Android APK, the voice lines, the glyph pages or the
// rest of the adventure data. It writes nothing else.
//
// Run with the repo's node and `three` installed (see docs/qa/498):
//   node scripts/export-godot-puzzle-stages.mjs [output-dir]
// Default output dir is godot/assets/models.

import { createRequire } from 'node:module';
import { mkdirSync, writeFileSync } from 'node:fs';
import * as THREE from 'three';
import { GLTFExporter } from 'three/addons/exporters/GLTFExporter.js';
import { ZONES } from '../src/content.js';
import { WORLD_PUZZLES } from '../src/game/worldPuzzles.js';
import { Island } from '../src/world/terrain.js';
import { buildPuzzleSite } from '../src/world/puzzleArt.js';
import { mulberry32 } from '../src/engine/utils.js';
import { bakeInstanceBatches } from './godot-model-bake.mjs';

globalThis.FileReader = class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer();
    this.onloadend();
  }
};

const { createCanvas } = createRequire(import.meta.url)('@napi-rs/canvas');
globalIt();
function globalIt() {
  globalThis.document = { createElement: () => createCanvas(256, 256) };
  Math.random = mulberry32(4197);
}

const outDir = (process.argv[2] || 'godot/assets/models').replace(/\\/g, '/');
mkdirSync(outDir, { recursive: true });

async function writeStageModel(name, root) {
  const sprites = [];
  const instanceParents = new Set();
  root.traverse(node => {
    if (node.isSprite) sprites.push(node);
    if (node.isInstancedMesh) instanceParents.add(node.parent);
  });
  for (const group of instanceParents) bakeInstanceBatches({ group });
  for (const sprite of sprites) sprite.removeFromParent();
  const buffer = await new GLTFExporter().parseAsync(root, { binary: true });
  writeFileSync(`${outDir}/${name}.glb`, Buffer.from(buffer));
}

const optionalKinds = new Set(['word', 'count', 'add', 'sound', 'blend', 'crossing', 'skip', 'groups', 'pattern', 'next', 'lesson', 'measure', 'rhythm']);
const optionalPuzzles = WORLD_PUZZLES.filter(p => optionalKinds.has(p.kind));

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

for (const definition of ZONES) {
  const zone = { ...definition, origin: { x: 0, y: 0, z: 0 } };
  const island = new Island(zone);
  island.surface.name = 'Walkable';
  const puzzles = optionalPuzzles.filter(p => p.zone === zone.id);
  if (!puzzles.length) continue;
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
  await writeStageModel(`${zone.id}-puzzles`, mechanisms);
  console.log(`wrote ${outDir}/${zone.id}-puzzles.glb`);
}
