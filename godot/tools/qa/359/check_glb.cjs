// Piece 359 audit: independent GLB sha256/bytes/triangle count and credits/doc match.
const fs = require('fs'), path = require('path'), crypto = require('crypto');
const root = process.argv[2] || 'C:/Users/error/freebuff/projects/StarlightHollow';
const names = ['cove-sea.glb','cove-rock-shelf.glb','cove-sea-rock.glb','cove-driftwood.glb','cove-weed.glb','cove-shell.glb','cove-jetty.glb','cove-rowboat.glb','cove-net-pole.glb'];
const credits = fs.readFileSync(path.join(root,'godot/ASSET_CREDITS.md'),'utf8');
const doc = fs.readFileSync(path.join(root,'docs/qa/356-cove.md'),'utf8');
let totalTris = 0, totalBytes = 0, failures = 0;
for (const n of names) {
  const p = path.join(root,'godot/assets/models', n);
  const buf = fs.readFileSync(p);
  const sha = crypto.createHash('sha256').update(buf).digest('hex');
  if (buf.readUInt32LE(0) !== 0x46546c67) throw new Error(n + ' not GLB');
  const jsonLen = buf.readUInt32LE(12);
  const json = JSON.parse(buf.slice(20,20+jsonLen).toString('utf8'));
  let tris = 0;
  for (const m of json.meshes || []) {
    for (const pr of m.primitives || []) {
      if (pr.indices !== undefined) tris += json.accessors[pr.indices].count / 3;
      else if (pr.attributes && pr.attributes.POSITION !== undefined) tris += json.accessors[pr.attributes.POSITION].count / 3;
    }
  }
  const esc = n.replace(/\./g, '\\.');
  const cre = credits.match(new RegExp('godot/assets/models/' + esc + '` — ([\\d,]+) triangles, ([\\d,]+) bytes,\\s*SHA-256\\s*`([0-9a-f]{64})`'));
  const dre = doc.match(new RegExp('\\| `' + esc + '` \\| ([\\d,]+) \\| ([\\d,]+) \\| `([0-9a-f]{64})` \\|'));
  const okC = !!cre && +cre[1].replace(/,/g,'') === tris && +cre[2].replace(/,/g,'') === buf.length && cre[3] === sha;
  const okD = !!dre && +dre[1].replace(/,/g,'') === tris && +dre[2].replace(/,/g,'') === buf.length && dre[3] === sha;
  if (!okC || !okD) failures++;
  totalTris += tris; totalBytes += buf.length;
  console.log(`${n} tris=${tris} bytes=${buf.length} sha256=${sha} credits_match=${okC} doc_match=${okD}`);
}
console.log(`TOTAL tris=${totalTris} bytes=${totalBytes}`);
const totalLine = credits.includes('Total: 5,814 triangles, 496,908 bytes across the nine GLBs.');
const builder = crypto.createHash('sha256').update(fs.readFileSync(path.join(root,'tools/blender/build_cove_coast.py'))).digest('hex');
const shader = crypto.createHash('sha256').update(fs.readFileSync(path.join(root,'godot/world/cove_sea.gdshader'))).digest('hex');
console.log(`total_line_ok=${totalLine} builder_sha256=${builder} shader_sha256=${shader}`);
if (totalTris !== 5814 || totalBytes !== 496908 || failures || !totalLine) process.exit(1);
