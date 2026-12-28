// 641: move the Star Tree from (0, 5.4) to (-8, -5) in every tree-anchored
// coordinate. Keeps each working file's line endings. Fails loudly on any
// string that does not match exactly once.
const fs = require("fs");

const files = [
  {
    path: "godot/world/meadow_world.gd",
    edits: [
      [
        `# 623b: the Star Tree stands 1.4 m further north (z 4.0 -> 5.4, x 0): in the
# 170-06 boot camera its trunk covered the left border and the "Pe" of the
# Cove name plate. The GLB itself is unchanged; its placement, its collider
# (a child of the node), its limbs, roots, vines, leaves, stars and face all
# move with this constant. No path point changes.
const STAR_TREE_Z := 5.4`,
        `# 641: the Star Tree stands at the hub's north-west shoulder, off the
# arrival and north lane axis, at x -8.0, z -5.0 (was x 0, z 5.4 on the axis,
# where the ground-level trunk closed the load-in ray to the Falls arch and
# the spawn-to-centre walk). The GLB itself is unchanged; its placement, its
# collider (a child of the node), its limbs, roots, vines, leaves, stars,
# face, workshop board, lamp ring, sun beam and key all move with these two
# constants. No path point changes.
const STAR_TREE_X := -8.0
const STAR_TREE_Z := -5.0`,
      ],
      [`Vector3(0, 0, STAR_TREE_Z), 4.6, 0.18)`, `Vector3(STAR_TREE_X, 0, STAR_TREE_Z), 4.6, 0.18)`],
      [`patch.position = Vector3(cos(angle) * 1.2, 0.2, STAR_TREE_Z + sin(angle) * 1.2)`, `patch.position = Vector3(STAR_TREE_X + cos(angle) * 1.2, 0.2, STAR_TREE_Z + sin(angle) * 1.2)`],
      [`glow.position = Vector3(0, 6.0, STAR_TREE_Z + 1.65)`, `glow.position = Vector3(STAR_TREE_X, 6.0, STAR_TREE_Z + 1.65)`],
      [`rune_node.position = Vector3(0, 4.9, STAR_TREE_Z)`, `rune_node.position = Vector3(STAR_TREE_X, 4.9, STAR_TREE_Z)`],
      [`var top := Vector3(cos(angle) * radius, 7.0 + (i % 2) * 0.5, STAR_TREE_Z + sin(angle) * radius)`, `var top := Vector3(STAR_TREE_X + cos(angle) * radius, 7.0 + (i % 2) * 0.5, STAR_TREE_Z + sin(angle) * radius)`],
      [`var at := Vector3(cos(angle) * radius, rng.randf_range(6.4, 10.6), STAR_TREE_Z + sin(angle) * radius)`, `var at := Vector3(STAR_TREE_X + cos(angle) * radius, rng.randf_range(6.4, 10.6), STAR_TREE_Z + sin(angle) * radius)`],
      [`Vector3(cos(angle) * radius, rng.randf_range(5.8, 8.6), STAR_TREE_Z + sin(angle) * radius)))`, `Vector3(STAR_TREE_X + cos(angle) * radius, rng.randf_range(5.8, 8.6), STAR_TREE_Z + sin(angle) * radius)))`],
      [`tree_light.position = Vector3(0, 3.0, STAR_TREE_Z + 2.0)`, `tree_light.position = Vector3(STAR_TREE_X, 3.0, STAR_TREE_Z + 2.0)`],
      [`tree.position.y += height_at(0, STAR_TREE_Z) + 0.02 - box.position.y`, `tree.position.y += height_at(STAR_TREE_X, STAR_TREE_Z) + 0.02 - box.position.y`],
      [`var end := Vector3(0, 0, STAR_TREE_Z) + direction * (1.60 + 0.18 * (i % 3))`, `var end := Vector3(STAR_TREE_X, 0, STAR_TREE_Z) + direction * (1.60 + 0.18 * (i % 3))`],
      [`var start := Vector3(0, height_at(0, STAR_TREE_Z) + 0.72, STAR_TREE_Z) + direction * 0.64`, `var start := Vector3(STAR_TREE_X, height_at(STAR_TREE_X, STAR_TREE_Z) + 0.72, STAR_TREE_Z) + direction * 0.64`],
      [`var from := Vector3(cos(angle) * trunk_width * 0.6, at_y, STAR_TREE_Z + sin(angle) * trunk_width * 0.6)`, `var from := Vector3(STAR_TREE_X + cos(angle) * trunk_width * 0.6, at_y, STAR_TREE_Z + sin(angle) * trunk_width * 0.6)`],
      [`var to := Vector3(cos(angle) * reach, at_y + height * (0.08 + 0.02 * (i % 2)), STAR_TREE_Z + sin(angle) * reach)`, `var to := Vector3(STAR_TREE_X + cos(angle) * reach, at_y + height * (0.08 + 0.02 * (i % 2)), STAR_TREE_Z + sin(angle) * reach)`],
      [`var foot := height_at(0.0, STAR_TREE_Z)`, `var foot := height_at(STAR_TREE_X, STAR_TREE_Z)`],
      [`var skirt := Scenery.place(self, flare, Vector3(0, foot + 0.62, STAR_TREE_Z), dark)`, `var skirt := Scenery.place(self, flare, Vector3(STAR_TREE_X, foot + 0.62, STAR_TREE_Z), dark)`],
      [`Vector3(cos(angle) * 1.32, foot + 1.9, STAR_TREE_Z + sin(angle) * 1.32), strips[i], 7)`, `Vector3(STAR_TREE_X + cos(angle) * 1.32, foot + 1.9, STAR_TREE_Z + sin(angle) * 1.32), strips[i], 7)`],
      [`var piece := Scenery.place(self, root, Vector3(cos(angle) * 2.3, foot + 0.28, STAR_TREE_Z + sin(angle) * 2.3), mid)`, `var piece := Scenery.place(self, root, Vector3(STAR_TREE_X + cos(angle) * 2.3, foot + 0.28, STAR_TREE_Z + sin(angle) * 2.3), mid)`],
      [`var at := Vector3(bark.get_center().x, height_at(0, STAR_TREE_Z) + 2.12, bark.end.z - 0.26)`, `var at := Vector3(bark.get_center().x, height_at(STAR_TREE_X, STAR_TREE_Z) + 2.12, bark.end.z - 0.26)`],
    ],
  },
  {
    path: "godot/world/meadow.gd",
    edits: [
      [`var targets: Array[Vector3] = [explorer.global_position + Vector3(0, 1.4, 0), Vector3(0, 3.0, 3.0)]`, `var targets: Array[Vector3] = [explorer.global_position + Vector3(0, 1.4, 0), Vector3(MeadowWorld.STAR_TREE_X, 3.0, MeadowWorld.STAR_TREE_Z - 2.4)]`],
      [`\tgate_bloom.global_position = Vector3(0, 5.5, 4)`, `\tgate_bloom.global_position = Vector3(MeadowWorld.STAR_TREE_X, 5.5, MeadowWorld.STAR_TREE_Z - 1.4)`],
      [`elif explorer.position.distance_to(Vector3(0, 0, 5.4)) < 8.0:`, `elif explorer.position.distance_to(Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)) < 8.0:`],
      [`\tflight.tween_property(star_reward, "position", Vector3(0, 5.9, 5.4), 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)`, `\tflight.tween_property(star_reward, "position", Vector3(MeadowWorld.STAR_TREE_X, 5.9, MeadowWorld.STAR_TREE_Z), 1.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)`],
      [`\tstar_reward.position = Vector3(0, _ground_at(0, 11.0), 11.0)`, `\t# 641: the seed stays 5.6 m south of the tree axis, 0.1 m in front of the board.\n\tvar seed_x := MeadowWorld.STAR_TREE_X\n\tvar seed_z := MeadowWorld.STAR_TREE_Z + 5.6\n\tstar_reward.position = Vector3(seed_x, _ground_at(seed_x, seed_z), seed_z)`],
      [`\tmotes.global_position = Vector3(0, 5.2, 5.4)`, `\tmotes.global_position = Vector3(MeadowWorld.STAR_TREE_X, 5.2, MeadowWorld.STAR_TREE_Z)`],
      [`\t\t\tnavigation = opening.current_position() if is_instance_valid(opening) else Vector3(0, 0, 5.4)`, `\t\t\tnavigation = opening.current_position() if is_instance_valid(opening) else Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)`],
      [`\t\t\tnavigation = Vector3(0, 0, 5)`, `\t\t\tnavigation = Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)`],
      [`\t\t\ttarget = Vector3(0, 6.2, 5.0)`, `\t\t\ttarget = Vector3(MeadowWorld.STAR_TREE_X, 6.2, MeadowWorld.STAR_TREE_Z - 0.4)`],
      [`\t\tvar at := Vector3(0, _ground_at(0, 5.4) + 0.35, 5.4).lerp(portal + Vector3.UP * 0.45, t)`, `\t\tvar at := Vector3(MeadowWorld.STAR_TREE_X, _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z) + 0.35, MeadowWorld.STAR_TREE_Z).lerp(portal + Vector3.UP * 0.45, t)`],
      [`\thoney_nest.position = Vector3(2.8, 2.52, 7.0)`, `\thoney_nest.position = Vector3(MeadowWorld.STAR_TREE_X + 2.8, 2.52, MeadowWorld.STAR_TREE_Z + 1.6)`],
      [`\tsockets.position = Vector3(0, _ground_at(0, 6.8) + 0.9, 6.8)`, `\tsockets.position = Vector3(MeadowWorld.STAR_TREE_X, _ground_at(MeadowWorld.STAR_TREE_X, MeadowWorld.STAR_TREE_Z + 1.4) + 0.9, MeadowWorld.STAR_TREE_Z + 1.4)`],
      [`\ttree_light.position = Vector3(0, 5.8, 5.4)`, `\ttree_light.position = Vector3(MeadowWorld.STAR_TREE_X, 5.8, MeadowWorld.STAR_TREE_Z)`],
      [`\tcrown.position = Vector3(0, 4.7, 5.4)`, `\tcrown.position = Vector3(MeadowWorld.STAR_TREE_X, 4.7, MeadowWorld.STAR_TREE_Z)`],
      [`\tending_bloom.position = Vector3(0, 0, 5.4)`, `\tending_bloom.position = Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)`],
      [`\tfestival_lights.position = Vector3(0, 5.8, 5.4)`, `\tfestival_lights.position = Vector3(MeadowWorld.STAR_TREE_X, 5.8, MeadowWorld.STAR_TREE_Z)`],
    ],
  },
  {
    path: "godot/world/adventure/tree_workshop.gd",
    edits: [
      [`\t# 623b: the Star Tree moved north z 4.0 -> 5.4; the hook board (5.5 m north of it),\n\t# the hung ornaments (0.28 m in front of the trunk) and the lamp ring move\n\t# with it.\n\tvar base := Vector3(0, 0, 10.9)`, `\t# 623b / 641: the hook board (5.5 m north of the trunk), the hung ornaments\n\t# (1.69 m north of it) and the lamp ring move with the Star Tree's own\n\t# MeadowWorld.STAR_TREE_X / STAR_TREE_Z.\n\tvar base := Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z + 5.5)`],
      [`\t\tdecoration.position = Vector3((i - 2.5) * 0.72, 2.48 + 0.38 * (i % 2), 7.09)`, `\t\tdecoration.position = Vector3(MeadowWorld.STAR_TREE_X + (i - 2.5) * 0.72, 2.48 + 0.38 * (i % 2), MeadowWorld.STAR_TREE_Z + 1.69)`],
      [`\t\tvar point := Vector3(cos(angle) * 7.1, 1.0, 5.4 + sin(angle) * 7.1)`, `\t\tvar point := Vector3(MeadowWorld.STAR_TREE_X + cos(angle) * 7.1, 1.0, MeadowWorld.STAR_TREE_Z + sin(angle) * 7.1)`],
    ],
  },
  {
    path: "godot/world/adventure/star_finale.gd",
    edits: [
      [`const KEY_REST := Vector3(0.55, 1.45, 7.45)`, `# 641: the key and its lock stay 2.05 m and 1.05 m south of the tree axis.\nconst KEY_REST := Vector3(MeadowWorld.STAR_TREE_X + 0.55, 1.45, MeadowWorld.STAR_TREE_Z + 2.05)`],
      [`const LOCK_AT := Vector3(0.55, 1.34, 6.45)`, `const LOCK_AT := Vector3(MeadowWorld.STAR_TREE_X + 0.55, 1.34, MeadowWorld.STAR_TREE_Z + 1.05)`],
    ],
  },
  {
    path: "godot/world/adventure/opening_quest.gd",
    edits: [
      [`\treturn Vector3(0, 0, 5.4)`, `\treturn Vector3(MeadowWorld.STAR_TREE_X, 0, MeadowWorld.STAR_TREE_Z)`],
      [`\tvar home := Vector3(0, 5.4, 4.2)`, `\tvar home := Vector3(MeadowWorld.STAR_TREE_X, 5.4, MeadowWorld.STAR_TREE_Z - 1.2)`],
    ],
  },
  {
    path: "godot/world/intro_cinematic.gd",
    edits: [
      [`const TITLE_LOOK := Vector3(0.0, 3.2, 5.4)`, `const TITLE_LOOK := Vector3(MeadowWorld.STAR_TREE_X, 3.2, MeadowWorld.STAR_TREE_Z)`],
      [`const REVEAL_LOOK := Vector3(0.0, 4.2, 5.4)`, `const REVEAL_LOOK := Vector3(MeadowWorld.STAR_TREE_X, 4.2, MeadowWorld.STAR_TREE_Z)`],
      [`\ttree_glow.position = Vector3(0, 3.6, 5.2)`, `\ttree_glow.position = Vector3(MeadowWorld.STAR_TREE_X, 3.6, MeadowWorld.STAR_TREE_Z - 0.2)`],
      [`\tlabel.position = Vector3(0.8, 7.4, 6.0)`, `\tlabel.position = Vector3(MeadowWorld.STAR_TREE_X + 0.8, 7.4, MeadowWorld.STAR_TREE_Z + 0.6)`],
      [`\tleaf.position = Vector3(1.1, 4.5, 10.8)`, `\tleaf.position = Vector3(MeadowWorld.STAR_TREE_X + 1.1, 4.5, MeadowWorld.STAR_TREE_Z + 5.4)`],
      [`\tfall.tween_property(leaf, "position", Vector3(3.7, 2.15, 15.1), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)`, `\tfall.tween_property(leaf, "position", Vector3(MeadowWorld.STAR_TREE_X + 3.7, 2.15, MeadowWorld.STAR_TREE_Z + 9.7), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)`],
    ],
  },
  {
    path: "godot/world/storybook_scenery.gd",
    edits: [
      [`\t\tat = Vector3(0, 1.2, 5.4)`, `\t\tat = Vector3(MeadowWorld.STAR_TREE_X, 1.2, MeadowWorld.STAR_TREE_Z)`],
    ],
  },
  {
    path: "godot/world/adventure/content.json",
    edits: [
      [`"id": "meadow-sunbeam-root",\n            "kind": "bud",\n            "rise": 16.2,\n            "at": [\n              0,\n              0,\n              5.4\n            ]`, `"id": "meadow-sunbeam-root",\n            "kind": "bud",\n            "rise": 16.2,\n            "at": [\n              -8.0,\n              0,\n              -5.0\n            ]`],
    ],
  },
];

let failed = false;
for (const f of files) {
  const raw = fs.readFileSync(f.path, "utf8");
  const eol = raw.includes("\r\n") ? "\r\n" : "\n";
  let text = raw.replace(/\r\n/g, "\n");
  for (const [from, to] of f.edits) {
    const parts = text.split(from);
    const count = parts.length - 1;
    if (count !== 1) {
      console.log(`MISS ${f.path}: ${count} matches for: ${JSON.stringify(from.slice(0, 70))}`);
      failed = true;
      continue;
    }
    text = parts.join(to);
  }
  if (eol === "\r\n") text = text.replace(/\n/g, "\r\n");
  fs.writeFileSync(f.path, text);
  console.log(`wrote ${f.path} (${f.edits.length} edits, ${eol === "\r\n" ? "crlf" : "lf"})`);
}
process.exit(failed ? 1 : 0);
