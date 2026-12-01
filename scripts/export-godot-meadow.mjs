// Offline art bake. Run from the repository root after npm ci.
import { writeFileSync } from 'node:fs';
import * as THREE from 'three';
import { GLTFExporter } from 'three/addons/exporters/GLTFExporter.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';
import { ZONE_BY_ID } from '../src/content.js';
import { Island } from '../src/world/terrain.js';
import { buildScatter, buildSkyIslands, buildWishTree } from '../src/world/props.js';
import { Blaster } from '../src/game/blaster.js';
import { Companion } from '../src/game/companion.js';
import { CreatureManager } from '../src/game/creatures.js';
import { mulberry32 } from '../src/engine/utils.js';

// Only the JS glow sprite factory needs canvas. Native presentation supplies its own glow.
globalThis.document = {
  createElement: () => ({
    getContext: () => ({
      createRadialGradient: () => ({ addColorStop() {} }),
      fillRect() {},
    }),
  }),
};
globalThis.FileReader = class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer();
    this.onloadend();
  }
};

const zone = ZONE_BY_ID.meadow;
const island = new Island(zone);
island.surface.name = 'Walkable';
const station = zone.stations[0];
const blockers = [
  { x: 0, z: 4, r: 8 }, { ...zone.spawn, r: 7 },
  ...zone.stations.map(s => ({ ...s, r: 7 })),
  ...zone.portals.map(p => ({ ...p, r: 5 })),
];
for (let z = 9; z <= 29; z += 4) blockers.push({ x: 0, z, r: 3.4 });
buildScatter(island, blockers);
const scene = new THREE.Scene();
scene.add(island.group);
buildSkyIslands(scene, zone);

const random = Math.random;
Math.random = mulberry32(zone.seed);
let tree;
try {
  tree = buildWishTree(zone.palette).group;
} finally {
  Math.random = random;
}
tree.position.set(0, island.heightAtLocal(0, 4) - 0.2, 4);
tree.name = 'StarTree';
tree.remove(tree.children.find(child => child.isMesh && child.material.opacity === 0));
island.group.add(tree);

// Bake colored instance batches into a few portable glTF primitives.
for (const batch of island.group.children.filter(node => node.isInstancedMesh)) {
  const pieces = [];
  for (let i = 0; i < batch.count; i++) {
    const geometry = batch.geometry.clone();
    const transform = new THREE.Matrix4();
    batch.getMatrixAt(i, transform);
    geometry.applyMatrix4(transform);
    if (batch.instanceColor) {
      const color = new THREE.Color();
      batch.getColorAt(i, color);
      const colors = [];
      for (let vertex = 0; vertex < geometry.attributes.position.count; vertex++) {
        colors.push(color.r, color.g, color.b);
      }
      geometry.setAttribute('color', new THREE.Float32BufferAttribute(colors, 3));
    }
    pieces.push(geometry);
  }
  batch.material.vertexColors = Boolean(batch.instanceColor);
  island.group.add(new THREE.Mesh(mergeGeometries(pieces), batch.material));
  batch.removeFromParent();
}

const pipScene = new THREE.Scene();
const pip = new Companion({ scene: pipScene });
pip.wings[0].pivot.name = 'LeftWing';
pip.wings[1].pivot.name = 'RightWing';
pip.group.name = 'Pip';

const creatureScene = new THREE.Scene();
const creatures = new CreatureManager(creatureScene);
creatures.buildZone({ ...zone, creatures: [zone.creatures[0]] }, (x, z) => island.heightAtLocal(x, z));
const mossy = creatures.creatures[0].group;
mossy.name = 'MossyPuff';
mossy.position.set(0, 0, 0);

const blasterScene = new THREE.Scene();
const view = new THREE.PerspectiveCamera();
const blaster = new Blaster(view, blasterScene);
blaster.group.name = 'StarBlaster';
blaster.group.position.set(0, 0, 0);
blasterScene.add(blaster.group);

const assets = [['meadow', scene], ['pip', pipScene], ['mossy', creatureScene], ['blaster', blasterScene]];
for (const [name, root] of assets) {
  const sprites = [];
  root.traverse(node => { if (node.isSprite) sprites.push(node); });
  for (const sprite of sprites) sprite.removeFromParent();
  const buffer = await new GLTFExporter().parseAsync(root, { binary: true });
  writeFileSync(`godot/assets/models/${name}.glb`, Buffer.from(buffer));
}
console.log({ spawn: island.heightAtLocal(zone.spawn.x, zone.spawn.z),
  station: island.heightAtLocal(station.x, station.z), mossy: island.heightAtLocal(-22, 8) });
