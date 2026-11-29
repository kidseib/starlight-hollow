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
