import { writeFileSync } from 'node:fs';
import * as THREE from 'three';
import { GLTFExporter } from 'three/addons/exporters/GLTFExporter.js';
import { mergeGeometries } from 'three/addons/utils/BufferGeometryUtils.js';

globalThis.FileReader = class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer();
    this.onloadend();
  }
};

// Convert colored instance batches into portable glTF primitives.
export function bakeInstanceBatches(island) {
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
    const combined = new THREE.Mesh(mergeGeometries(pieces), batch.material);
    combined.name = batch.name;
    combined.position.copy(batch.position);
    combined.rotation.copy(batch.rotation);
    combined.scale.copy(batch.scale);
    island.group.add(combined);
    batch.removeFromParent();
  }
}

export async function writeModel(name, root) {
  const sprites = [];
  const instanceParents = new Set();
  root.traverse(node => {
    if (node.isSprite) sprites.push(node);
    if (node.isInstancedMesh) instanceParents.add(node.parent);
  });
  for (const group of instanceParents) bakeInstanceBatches({ group });
  for (const sprite of sprites) sprite.removeFromParent();
  const buffer = await new GLTFExporter().parseAsync(root, { binary: true });
  writeFileSync(`godot/assets/models/${name}.glb`, Buffer.from(buffer));
}
