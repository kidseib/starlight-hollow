// Offline art bake. Run from the repository root after npm ci.
import * as THREE from 'three';
import { bakeInstanceBatches, writeModel } from './godot-model-bake.mjs';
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
const zone = ZONE_BY_ID.meadow;
const island = new Island(zone);
island.surface.name = 'Walkable';
const station = zone.stations[0];
const blockers = [
  { x: 0, z: 4, r: 8 }, { x: 11, z: 10, r: 7 }, { x: 6.4, z: 21.5, r: 3.8 }, { ...zone.spawn, r: 7 },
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

bakeInstanceBatches(island);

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
for (const [name, root] of assets) await writeModel(name, root);
console.log({ spawn: island.heightAtLocal(zone.spawn.x, zone.spawn.z),
  station: island.heightAtLocal(station.x, station.z), mossy: island.heightAtLocal(-22, 8) });
