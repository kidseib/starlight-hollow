/**
 * The Hollow Word Tree — the second blending station. The Sound Arch stands
 * back and lifts a shelf; this old tree is a door. Each sound the child zaps in
 * order lights one pane of bark-glass and paints its letter, and when the word
 * is whole the door swings inward and the hollow fills with warm light. The
 * reward is a place the child can walk into, not a ledge overhead.
 */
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

