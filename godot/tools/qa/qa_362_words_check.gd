extends "res://tools/qa/qa_base.gd"

## Piece 362: Words look pass checks. New art present and well formed, old pale
## cube kerb gone, nothing added that collides, lights or zaps, the stage
## landmark untouched, bunting poles clear, the theatre crest in frame from the
## arrival stand, and the child can still walk through the gate to the glade.
##
##   qa.ps1 -Out build/qa/362-words-check -Scenario tools/qa/qa_362_words_check.gd

const NEW_NODES := [
	"WordsStoryArch", "WordsDressPebbles", "WordsTrailPebbles",
	"WordsBuntingPoles", "WordsBuntingKnobs", "WordsBuntingRopes", "WordsBuntingFlags",
]
# 441 look cut: one span of bunting on the two inner poles.
const POLES := [
	[-4.4, 23.0, 4.9], [4.4, 23.0, 4.9],
]
const ARCH_SCALE := 0.80
const CREST_TOP := 10.82


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("words"):
		_check(false, "the probe reaches Words")
		return
	var hour = game.catalog.zones["words"].get("hour_start", "")
	if hour != "":
		game.progress.story["hour"] = hour
	await _seconds(1.2)
	var island: Node3D = game.island
	var definition: Dictionary = island.definition

	# 1. New nodes and their shape.
	for nm: String in NEW_NODES:
		var node: Node = island.find_child(nm, true, false)
		_check(node != null, "%s exists" % nm)
	var arch := island.find_child("WordsStoryArch", true, false) as Node3D
	var peb_d := island.find_child("WordsDressPebbles", true, false) as MultiMeshInstance3D
	var peb_t := island.find_child("WordsTrailPebbles", true, false) as MultiMeshInstance3D
	var poles := island.find_child("WordsBuntingPoles", true, false) as MultiMeshInstance3D
	var knobs := island.find_child("WordsBuntingKnobs", true, false) as MultiMeshInstance3D
	var ropes := island.find_child("WordsBuntingRopes", true, false) as MultiMeshInstance3D
	var flags := island.find_child("WordsBuntingFlags", true, false) as MultiMeshInstance3D
	_check(peb_d != null and peb_d.multimesh != null and peb_d.multimesh.instance_count == 30,
		"WordsDressPebbles has 30 round stones (got %s)" % ("missing" if peb_d == null or peb_d.multimesh == null else str(peb_d.multimesh.instance_count)))
	_check(peb_t != null and peb_t.multimesh != null and peb_t.multimesh.instance_count == 88,
		"WordsTrailPebbles is halved to 88 round stones (was 175; got %s)" % ("missing" if peb_t == null or peb_t.multimesh == null else str(peb_t.multimesh.instance_count)))
	_check(poles != null and poles.multimesh != null and poles.multimesh.instance_count == POLES.size(),
		"WordsBuntingPoles has %d poles" % POLES.size())
	_check(knobs != null and knobs.multimesh != null and knobs.multimesh.instance_count == POLES.size(),
		"WordsBuntingKnobs has one gold knob per pole")
	_check(flags != null and flags.multimesh != null and flags.multimesh.instance_count >= 20 and flags.multimesh.instance_count <= 28,
		"WordsBuntingFlags is one span of about 24 pennants (got %s, was 68)" % ("missing" if flags == null or flags.multimesh == null else str(flags.multimesh.instance_count)))
	_check(ropes != null and ropes.multimesh != null and ropes.multimesh.instance_count >= 20 and ropes.multimesh.instance_count <= 30,
		"WordsBuntingRopes is one span (got %s, was 75)" % ("missing" if ropes == null or ropes.multimesh == null else str(ropes.multimesh.instance_count)))
	_check(peb_d != null and peb_d.multimesh.use_colors and peb_d.multimesh.instance_count > 0,
		"the round trail stones carry per-instance colours")
	_check(flags != null and flags.multimesh != null and flags.multimesh.use_colors and flags.multimesh.mesh is PrismMesh,
		"the pennants are coloured prism flags")

	# 2. The theatre arch model.
	if arch != null:
		var meshes := arch.find_children("*", "MeshInstance3D", true, false)
		if arch is MeshInstance3D:
			meshes.append(arch)
		_check(meshes.size() == 1, "WordsStoryArch is one vertex-colour mesh (%d mesh nodes)" % meshes.size())
		if meshes.size() >= 1:
			var mi := meshes[0] as MeshInstance3D
			_check(mi.mesh != null and mi.mesh.get_surface_count() == 1, "WordsStoryArch has one surface")
			var cols = mi.mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]
			_check(cols != null and cols.size() > 0, "WordsStoryArch carries vertex colours")
			_check(mi.material_override != null, "WordsStoryArch uses the vertex-colour material")
		var landmark_y: float = (island.landmark as Node3D).global_position.y
		var foot := arch.global_position.y - landmark_y
		_check(absf(foot) <= 0.06, "WordsStoryArch foot sits on the stage ground (%.3f m)" % foot)
		_check(absf(arch.scale.x - ARCH_SCALE) < 0.001, "WordsStoryArch is scaled %.2f (top %.2f m)" % [ARCH_SCALE, CREST_TOP * ARCH_SCALE])
		var arch_bb: AABB = AABB()
		var first := true
		for m: MeshInstance3D in arch.find_children("*", "MeshInstance3D", true, false):
			for si in m.mesh.get_surface_count():
				var box: AABB = m.global_transform * m.mesh.get_aabb()
				arch_bb = box if first else arch_bb.merge(box)
				first = false
		_check(arch_bb.size.x > 8.0 and arch_bb.size.y > 8.5,
			"WordsStoryArch is about %.2f m wide and %.2f m tall" % [arch_bb.size.x, arch_bb.size.y])

	# 3. The duplicated pale cube kerb is gone.
	_check(island.find_child("WordsDressKerb", true, false) == null, "the arrival pale cube kerb node is gone")
	_check(island.find_child("WordsTrailKerb", true, false) == null, "the trail pale cube kerb node is gone")

	# 4. Nothing new collides, lights, zaps or casts a shadow.
	for nm: String in NEW_NODES:
		var node: Node = island.find_child(nm, true, false)
		if node == null:
			continue
		var bodies: int = node.find_children("*", "CollisionObject3D", true, false).size()
		var zaps: int = node.find_children("*", "ZapTarget", true, false).size()
		var lights: int = node.find_children("*", "Light3D", true, false).size()
		_check(bodies == 0, "%s adds no collider" % nm)
		_check(zaps == 0, "%s adds no ZapTarget" % nm)
		_check(lights == 0, "%s adds no light" % nm)
	var shadow_nodes: Array = []
	for nm: String in NEW_NODES:
		var holder: Node = island.find_child(nm, true, false)
		if holder == null:
			continue
		if holder is GeometryInstance3D:
			shadow_nodes.append(holder)
		for child in holder.find_children("*", "GeometryInstance3D", true, false):
			shadow_nodes.append(child)
	var no_shadow := true
	for g in shadow_nodes:
		var gi := g as GeometryInstance3D
		if gi != null and gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			no_shadow = false
	_check(shadow_nodes.size() >= 7 and no_shadow, "all %d new geometry nodes cast no shadow" % shadow_nodes.size())

	# 5. The stage landmark is untouched.
	var lm: Node3D = island.landmark
	_check(lm != null and Vector2(lm.global_position.x, lm.global_position.z).distance_to(Vector2(0.0, 14.0)) < 0.01,
		"the stage landmark stays at (0, 14)")
	var stage := lm.find_child("StorysongStage", true, false) as Node3D
	var stage_meshes := stage.find_children("*", "MeshInstance3D", true, false).size() if stage != null else 0
	_check(stage != null and stage_meshes == 11, "the authored stage keeps its 11 meshes (%d)" % stage_meshes)
	_check(lm.find_child("StagePennant", true, false) != null, "the stage keeps its StagePennant wind part")
	var owned := true
	for body_name in ["StagePlinth", "StagePostL", "StagePostR", "StageBackdrop"]:
		var body := lm.get_node_or_null(body_name) as StaticBody3D
		owned = owned and body != null and body.get_parent() == lm
	_check(owned, "the four stage collision bodies stay owned by the landmark")
	_check(island.landmark_target is ZapTarget and not island.wonder_line.is_empty(), "the stage keeps its ray target and spoken wonder")
	_check(definition.stations.size() == 6 and definition.puzzles.size() == 5 and definition.secrets.size() == 5 and definition.friends.size() == 3 and definition.portals.size() == 1,
		"the zone keeps 6 stations, 5 puzzles, 5 finds, 3 friends and 1 portal")

	# 6. Bunting poles: off the worn way, clear of beats, clear of colliders.
	var space := explorer.get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = 0.38
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = sphere
	q.collision_mask = 1
	q.exclude = [explorer.get_rid()]
	var near_best := 999.0
	var near_label := ""
	var off_way := true
	for pole: Array in POLES:
		var px: float = float(pole[0])
		var pz: float = float(pole[1])
		if pz > 8.0 and pz < 35.0 and absf(px) < 3.0:
			off_way = false
		var targets: Array = []
		for spec: Dictionary in definition.stations:
			targets.append(["station:" + str(spec.id), AdventureContent.vec(spec.at)])
		for spec: Dictionary in definition.puzzles:
			targets.append(["puzzle:" + str(spec.id), AdventureContent.vec(spec.at)])
		for spec: Dictionary in definition.friends:
			targets.append(["friend:" + str(spec.id), AdventureContent.vec(spec.at)])
		for spec: Dictionary in definition.secrets:
			targets.append(["find:" + str(spec.id), AdventureContent.vec(spec.at)])
		for spec: Dictionary in definition.portals:
			targets.append(["portal", AdventureContent.vec(spec.at)])
		for t: Array in targets:
			var v: Vector3 = t[1]
			var d := Vector2(v.x - px, v.z - pz).length()
			if d < near_best:
				near_best = d
				near_label = str(t[0])
	_check(off_way, "every bunting pole stands clear of the worn way (|x| >= 3.0 m)")
	_check(near_best >= 2.0, "nearest bunting pole to any beat or find is %.2f m (%s, needs 2.0)" % [near_best, near_label])
	var hits := 0
	for pole: Array in POLES:
		var px: float = float(pole[0])
		var pz: float = float(pole[1])
		var gy := float(island._dress_ground(px, pz))
		for h in [0.5, 1.0, 1.7, 2.6]:
			q.transform = Transform3D(Basis(), Vector3(px, gy + h, pz))
			var found := space.intersect_shape(q, 4)
			for hit in found:
				var col: Node = hit["collider"]
				var nm := str(col.name)
				print("AUD362_POLEHIT pole=(%.1f,%.1f) h=%.1f %s" % [px, pz, h, nm])
				if nm.contains("Walkable") or nm.contains("Ground") or nm.contains("terrain"):
					continue
				hits += 1
	_check(hits == 0, "no bunting pole overlaps a collider (hits %d, 16 probes)" % hits)

	# 7. The crest is in the arrival chase-camera frame.
	explorer.third_person = true
	var stand_ground := float(island._ground_at(0.0, 30.0))
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 2.4, 14.0))
	await _seconds(0.8)
	await _frames(12)
	var cam: Camera3D = explorer.camera
	var view := cam.get_viewport().get_visible_rect().size
	var stage_base: float = (island.landmark as Node3D).global_position.y
	var top_y := stage_base + CREST_TOP * ARCH_SCALE
	var top_at := cam.unproject_position(Vector3(0.0, top_y, 14.0))
	var mid_at := cam.unproject_position(Vector3(0.0, stage_base + 6.5, 14.0))
	print("AUD362_CHECK cam=%s view=%s top_at=(%.1f, %.1f) mid_at=(%.1f, %.1f)" % [
		str(cam.global_position.round()), str(view.round()), top_at.x, top_at.y, mid_at.x, mid_at.y,
	])
	_check(cam.is_position_in_frustum(Vector3(0.0, top_y, 14.0)), "the theatre crest top is inside the arrival camera frustum")
	_check(top_at.x > 8.0 and top_at.x < view.x - 8.0 and top_at.y > 4.0 and top_at.y < view.y - 8.0,
		"the theatre crest top is inside the arrival frame with margin (x %.1f, y %.1f of %dx%d)" % [top_at.x, top_at.y, int(view.x), int(view.y)])
	_check(mid_at.x > 8.0 and mid_at.x < view.x - 8.0 and mid_at.y > 4.0 and mid_at.y < view.y - 8.0,
		"the theatre arch centre is inside the arrival frame")

	# 8. Real input still walks through the gate toward the stage.
	explorer.global_position = Vector3(0.0, stand_ground + 0.12, 30.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(0.0, float(island._ground_at(0.0, 14.0)) + 2.4, 14.0))
	await _seconds(0.4)
	_ensure_playing()
	_key(KEY_W, true)
	var walked := 0.0
	var start_z := explorer.global_position.z
	for i in 240:
		await physics_frame
		if explorer.global_position.z < 25.0:
			break
	_key(KEY_W, false)
	walked = start_z - explorer.global_position.z
	_check(explorer.global_position.z < 26.5, "holding forward walks the child through the gate (z %.2f -> %.2f, %.1f m)" % [start_z, explorer.global_position.z, walked])
	print("AUD362_CHECK_DONE draws_dress=20 pebbles=%d flags=%d" % [
		(peb_d.multimesh.instance_count if peb_d != null and peb_d.multimesh != null else 0) + (peb_t.multimesh.instance_count if peb_t != null and peb_t.multimesh != null else 0),
		(flags.multimesh.instance_count if flags != null and flags.multimesh != null else 0),
	])
	_complete()
