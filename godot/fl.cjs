const fs=require("fs");
const p="tools/qa/qa_bridge_cross.gd";
let t=fs.readFileSync(p,"utf8").replace(/\r\n/g,"\n");
t=t.replace('\tvar start := Vector3(BRIDGE.x + ALONG.x * 7.0, 0.0, BRIDGE.z + ALONG.y * 7.0)\n\tawait _walk_to(start, 1.2, 25.0)\n\tawait _until_grounded()\n\tawait _turn_to(BRIDGE + Vector3.UP * 1.4, 0.05)\n\tawait _frames(5)','''\t# Place the child on the near bank and face him at the crown directly. The
\t# old walk-to-then-turn pair drifted under the suite runner and sometimes left
\t# him facing away, which produced a false failure on the far side.
\tvar start := Vector3(BRIDGE.x + ALONG.x * 7.0, world.height_at(BRIDGE.x + ALONG.x * 7.0, BRIDGE.z + ALONG.y * 7.0) + 0.05, BRIDGE.z + ALONG.y * 7.0)
\tgame.explorer.global_position = start
\tgame.explorer.velocity = Vector3.ZERO
\tgame.explorer.look_at(BRIDGE + Vector3.UP * 1.4, Vector3.UP)
\tawait _frames(8)
\tawait _until_grounded()''');
fs.writeFileSync(p,t.replace(/\n/g,"\r\n"));
console.log("probe places and faces", t.includes("game.explorer.look_at(BRIDGE + Vector3.UP * 1.4, Vector3.UP)"));
