const fs = require('fs');
function load(p) {
  const b = fs.readFileSync(p);
  if (b.readUInt32LE(0) !== 0x46546C67) throw new Error('not glb: ' + p);
  let off = 12, json = null;
  while (off < b.length) {
    const len = b.readUInt32LE(off);
    const type = b.readUInt32LE(off + 4);
    if (type === 0x4E4F534A) json = JSON.parse(b.slice(off + 8, off + 8 + len).toString('utf8'));
    off += 8 + len;
  }
  return json;
}
for (const p of process.argv.slice(2)) {
  const g = load(p);
  const meshes = g.meshes || [];
  let meshNodes = 0, tris = 0;
  const per = [];
  (g.nodes || []).forEach(n => {
    if (n.mesh !== undefined) {
      meshNodes++;
      let t = 0;
      for (const pr of meshes[n.mesh].primitives) {
        const acc = pr.indices !== undefined ? g.accessors[pr.indices] : g.accessors[pr.attributes.POSITION];
        t += Math.floor(acc.count / 3);
      }
      tris += t;
      per.push(`${n.name}:${t}`);
    }
  });
  console.log(JSON.stringify({ file: p, nodes: (g.nodes || []).length, meshes: meshes.length, meshNodes, triangles: tris, per }));
}
