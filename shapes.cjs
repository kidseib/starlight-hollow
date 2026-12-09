const fs = require("fs");
const p = "godot/world/adventure/island_runtime.gd";
let t = fs.readFileSync(p, "utf8");
const anchor = "\t\t_:\n\t\t\tScenery.orb(treasure, 0.31, Vector3.ZERO, shiny).scale = Vector3(1.0, 1.28, 0.91)\n";
if (t.indexOf(anchor) < 0) throw new Error("anchor missing");
const shapes = [
  '\t\t"paperstar":',
  '\t\t\t# A folded paper star: two crossed plates make an eight-point silhouette',
  '\t\t\t# from the approach, a cream fold at the centre and a warm ring behind so',
  '\t\t\t# it reads at ten metres. Held face-on to the path, not spinning edge-on.',
  '\t\t\ttreasure.set_meta("fixed_front", true)',
  '\t\t\tfor turn in 2:',
  '\t\t\t\tvar plate := Scenery.box(treasure, Vector3(0.62, 0.16, 0.024), Vector3(0, 0.10 + 0.03 * turn, 0.012 * turn), shiny)',
  '\t\t\t\tplate.rotation.z = 0.0 if turn == 0 else PI * 0.25',
  '\t\t\tScenery.orb(treasure, 0.10, Vector3(0, 0.13, 0.04), Scenery.material(Color("#fff3c6"), 0.55))',
  '\t\t\tvar glow := Scenery.ring(treasure, 0.44, 0.028, Vector3(0, 0.13, -0.02), Scenery.material(Color("#ffe6a8"), 0.6))',
  '\t\t\tglow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF',
  '\t\t"pebble":',
  '\t\t\t# A smooth warm pebble: one flattened stone, a pale worn top and a thin',
  '\t\t\t# seam, so it reads as a stone and not as a second lantern.',
  '\t\t\tvar stone := Scenery.orb(treasure, 0.30, Vector3(0, 0.02, 0), shiny)',
  '\t\t\tstone.scale = Vector3(1.35, 0.66, 1.0)',
  '\t\t\tvar worn := Scenery.orb(treasure, 0.17, Vector3(-0.05, 0.15, 0.10), Scenery.material(Color("#f6e2b8"), 0.6))',
  '\t\t\tworn.scale = Vector3(1.25, 0.35, 1.0)',
  '\t\t\tvar seam := Scenery.box(treasure, Vector3(0.44, 0.02, 0.02), Vector3(0.0, 0.10, 0.24), Scenery.material(Color("#8a6a4a"), 0.85))',
  '\t\t\tseam.rotation.z = 0.18',
  '\t\t\tvar halo := Scenery.ring(treasure, 0.38, 0.02, Vector3(0, -0.16, 0), Scenery.material(Color("#ffe6a8"), 0.55))',
  '\t\t\thalo.rotation.x = PI * 0.5',
  '\t\t\thalo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF',
  '',
].join("\n");
t = t.replace(anchor, shapes + anchor);
fs.writeFileSync(p, t);
console.log("shapes", t.includes('"paperstar":'), t.includes('"pebble":'));
