  // Three bark-glass panes above the door: the word, one sound at a time.
  const panes = [];
  for (let i = 0; i < 3; i += 1) {
    const frame = new THREE.Mesh(new THREE.TorusGeometry(0.44, 0.08, 6, 14), barkDark);
    frame.position.set((i - 1) * 1.05, 4.35, 1.94);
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
    face.position.set((i - 1) * 1.05, 4.35, 1.98);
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
  for (let i = 0; i < 5; i += 1) {
    const a = (i / 5) * Math.PI * 2;
    const clump = new THREE.Mesh(
      new THREE.IcosahedronGeometry(1.35 + (i % 2) * 0.3, 0),
      mat(i % 2 ? 0x7fae6a : 0x8fbe73, { rough: 0.9 }),
    );
    clump.position.set(Math.cos(a) * 1.15, 6.5 + (i % 3) * 0.35, Math.sin(a) * 1.15);
    base.add(clump);
  }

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
