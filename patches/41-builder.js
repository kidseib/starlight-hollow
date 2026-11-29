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
