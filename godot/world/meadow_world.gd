class_name MeadowWorld
extends Node3D

const WORLD_SIZE := 120.0
const SEGMENTS := 180
const WATER_LEVEL := -1.72

const TREE_PATHS := {
	"common": "res://assets/nature/CommonTree_1.glb",
	"common2": "res://assets/nature/CommonTree_2.glb",
	"common3": "res://assets/nature/CommonTree_3.glb",
	"common5": "res://assets/nature/CommonTree_5.glb",
	"birch": "res://assets/nature/BirchTree_1.glb",
	"birch3": "res://assets/nature/BirchTree_3.glb",
	"willow": "res://assets/nature/Willow_2.glb",
	"willow3": "res://assets/nature/Willow_3.glb",
	"pine": "res://assets/nature/PineTree_3.glb",
	"pine4": "res://assets/nature/PineTree_4.glb",
}

## The authored pond bridge (W-09). Six stone metres of arch ring, parapet and
## lanterns replace the flat plank deck; the deck collider stays code-owned.
const POND_BRIDGE := preload("res://assets/models/meadow-pond-bridge.glb")

const PATHS := [
	[Vector2(0, 34), Vector2(1.2, 31), Vector2(0.2, 28), Vector2(-2.2, 25), Vector2(-3.2, 22), Vector2(-2.4, 19), Vector2(0.8, 17), Vector2(1.8, 14), Vector2(1.1, 11), Vector2(0, 8), Vector2(0, 5)],
	[Vector2(-3.2, 22), Vector2(-7, 22), Vector2(-10.5, 20.5), Vector2(-13, 20)],
	[Vector2(-2.4, 19), Vector2(2.5, 20), Vector2(6.5, 20.5), Vector2(10, 20), Vector2(13, 20)],
	[Vector2(-3, 19), Vector2(-7, 15), Vector2(-11, 10), Vector2(-15, 5), Vector2(-20, 0), Vector2(-25, -7), Vector2(-30, -16)],
	[Vector2(0, 5), Vector2(1.5, 0), Vector2(0.5, -7), Vector2(0, -16), Vector2(0, -25), Vector2(0, -36), Vector2(0, -42)],
	[Vector2(2, 5), Vector2(7, 2), Vector2(13, -3), Vector2(19, -8), Vector2(25, -12), Vector2(30, -16)],
	[Vector2(13, 20), Vector2(18, 17), Vector2(22, 13), Vector2(25, 8), Vector2(26, 4), Vector2(26, 2)],
	[Vector2(-13, 20), Vector2(-18, 17), Vector2(-22, 13), Vector2(-25, 8), Vector2(-26, 4), Vector2(-26, 2), Vector2(-29, 2.23)],
]

var catalog: AdventureContent
var progress: AdventureSave
var terrain: MeshInstance3D
var star_tree: Node3D
var tree_light: OmniLight3D
var rng := RandomNumberGenerator.new()
var path_clearance := 2.15


func setup(data: AdventureContent, checkpoint: AdventureSave) -> void:
	catalog = data
	progress = checkpoint
	rng.seed = 314159


func _ready() -> void:
	_build_terrain()
	_build_water()
	_build_path_details()
	_scatter_grass()
	_scatter_flowers()
	_plant_trees()
	_build_star_tree()
	_build_pond_bridge()
	_build_path_lanterns()
	_build_ground_relief()
	_build_village_stalls()
	_build_places_pass()
	_build_read_pass()
	_build_landmarks()
	_build_village_dressing()
	# NOTE: the mesh the camera sees at the spawn is a merged `Ground` under the
	# meadow root, not this world's terrain, so neither the terrain shader nor the
	# relief above tones it. `_tone_the_drawn_ground` tried and found no such mesh
	# at this moment (no GROUND_TONE line in look15), so it was removed rather
	# than left as dead code. Defect 1 stays open with the node named.
	# Sky is kept clean; cloud cards read as smudges in this painterly palette.
	_build_wildlife()
	_build_lights()
	_batch_static_art()
	_build_meadow_read_370()
	_build_market_read_372()
	_build_pond_read_374()
	_build_far_read_376()


## 263: the first look froze for 0.8-1.2 s on the frame that first drew the far
## meadow, because every tree arrived as six to ten MeshInstance3D nodes and
## every fence post, path slab and flower barrel as its own. None of that art
## ever moves, so it is merged into one mesh per shared exact material here.
##
## Every source node stays in the tree and is only hidden, so collision bodies,
## scripts, node paths and the authored art are unchanged, and
## `STARLIGHT_QA_NO_MERGE=1` gives a same-world before/after for the evidence.
##
## Deliberately left alone: the Star Tree (its canopy changes as the game opens
## up), the market stalls and their goods (each stall's cloth is tinted on its
## own and a probe names the goods by material), the pond bridge, the welcome
## arch, the terrain and the water (their own shaders), the grass and the
## flowers (already one MultiMesh each), and every node that carries a script or
## a non-uniform scale.
func _batch_static_art() -> void:
	if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1":
		print("STATIC263 merge=off")
		return
	var total := {"groups": 0, "sources": 0, "nodes": 0}
	var skipped: Array[String] = []
	for child in get_children():
		if not (child is Node3D):
			continue
		var label := String(child.name)
		if label.begins_with("VillageStall") or label.begins_with("VillageProp") \
			or label == "PondBridge" \
			or (is_instance_valid(star_tree) and child == star_tree):
			skipped.append(label)
			continue
		# Per child, not across the whole world: a merged mesh is one draw with
		# one bounding box, so merging every tree into one world-sized mesh would
		# draw the far meadow while the camera faces the near one (263 measured
		# that as +0.7 ms on the ordinary frame). Keeping each tree or prop group
		# its own batch keeps frustum culling exact.
		var report := StaticGeometryBatch.merge_group(child as Node3D)
		total.groups += int(report.groups)
		total.sources += int(report.sources)
		total.nodes += int(report.nodes)
	# 483: the meadow's own loose static primitives (path slabs, chips, lantern
	# posts, fences, barrels, flowers, ground relief, market cords and flags)
	# are direct MeshInstance3D children of this world with no group of their
	# own, so the per-child pass above never saw them. Merge them per 40 m cell
	# and per exact material: each cell keeps its own bounding box for frustum
	# culling, the authored nodes stay in the tree hidden, and `Ground`/water
	# (shader), quads, contact shadows and anything scripted are left alone.
	var loose_cells := {}
	for child in get_children():
		if not (child is MeshInstance3D):
			continue
		var item := child as MeshInstance3D
		if item.is_in_group("contact_shadow") or String(item.name).begins_with("ContactShadow"):
			continue
		# 486: use the batcher's full guard list (visible, visibility range,
		# top_level, queued, skin, script, overlay, static_batch_keep), so a
		# future hidden or range-limited loose mesh can never be merged and shown.
		if not StaticGeometryBatch.is_mergeable(item, self):
			continue
		var at := item.global_position
		var cell := Vector2i(floori(at.x / 40.0), floori(at.z / 40.0))
		if not loose_cells.has(cell):
			loose_cells[cell] = []
		(loose_cells[cell] as Array).append(item)
	var cells: Array = loose_cells.keys()
	cells.sort()
	for cell: Vector2i in cells:
		var items: Array = loose_cells[cell]
		if items.size() < 2:
			continue
		var report := StaticGeometryBatch.merge_sources_into(self, items, "StaticBatch_%d_%d_" % [cell.x, cell.y])
		total.groups += int(report.groups)
		total.sources += int(report.sources)
		total.nodes += int(report.nodes)
	print("STATIC263 merge=on groups=%d sources=%d batches=%d kept=%s" % [
		int(total.groups), int(total.sources), int(total.nodes), ",".join(skipped)])
	# 299's flat pass across the authored groups was removed in 301: it merged the
	# trees and the crown-density check could no longer find them, and it bought no
	# time (299 measured 24,285 ms with it off against 24,466 ms with it on).


func set_active(active: bool) -> void:
	visible = active
	for body in find_children("*", "StaticBody3D", true, false):
		# Direct, so a Meadow rebuilt in the same frame as re-entry can raycast
		# its terrain when FunPass places pickups (`set_deferred` left layer 0).
		# 508: camera-only occluders (layer 8) keep their layer, so the child and
		# the sightline rays never touch them.
		if body.has_meta("camera_occluder"):
			body.collision_layer = 128 if active else 0
		else:
			body.collision_layer = (2 if body is ZapTarget else 1) if active else 0
	for area: Area3D in find_children("*", "Area3D", true, false):
		area.set_deferred("monitoring", active)
		area.set_deferred("monitorable", active)


func height_at(x: float, z: float) -> float:
	var h := -1.06
	h += 0.24 * sin(x * 0.105 + 0.7) * cos(z * 0.088 - 0.3)
	h += 0.10 * sin(x * 0.29 + z * 0.17)
	h += 0.58 * exp(-((x * x) + (z - 34.0) * (z - 34.0)) / 95.0)
	h += 0.62 * exp(-((x * x) + (z - 4.0) * (z - 4.0)) / 42.0)
	h -= 1.35 * exp(-((x + 16.0) * (x + 16.0) / 55.0 + (z - 8.0) * (z - 8.0) / 35.0))
	h += smoothstep(22.0, 44.0, x) * 2.8
	h += smoothstep(30.0, 50.0, -x) * 2.1
	h += smoothstep(-30.0, -48.0, z) * 2.4
	h += smoothstep(42.0, 58.0, z) * 2.3
	return h


func is_on_path(x: float, z: float, extra := 0.0) -> bool:
	var point := Vector2(x, z)
	for line in PATHS:
		for i in range(line.size() - 1):
			if _distance_to_segment(point, line[i], line[i + 1]) < path_clearance + extra:
				return true
	return false


func _distance_to_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(SEGMENTS + 1):
		var wz := (float(z) / SEGMENTS - 0.5) * WORLD_SIZE
		for x in range(SEGMENTS + 1):
			var wx := (float(x) / SEGMENTS - 0.5) * WORLD_SIZE
			var y := height_at(wx, wz)
			var n := _normal_at(wx, wz)
			var slope := 1.0 - n.y
			var tint := Color(0.96, 1.0, 0.92).lerp(Color(0.78, 0.86, 0.72), clampf(slope * 2.2, 0.0, 0.55))
			st.set_color(tint)
			st.set_normal(n)
			st.set_uv(Vector2(float(x) / SEGMENTS, float(z) / SEGMENTS))
			st.add_vertex(Vector3(wx, y, wz))
	for z in range(SEGMENTS):
		for x in range(SEGMENTS):
			var i := z * (SEGMENTS + 1) + x
			st.add_index(i)
			st.add_index(i + 1)
			st.add_index(i + SEGMENTS + 1)
			st.add_index(i + 1)
			st.add_index(i + SEGMENTS + 2)
			st.add_index(i + SEGMENTS + 1)
	var mesh := st.commit()
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/meadow_ground.gdshader")
	material.set_shader_parameter("ground_texture", load("res://assets/nature/meadow_ground.png"))
	material.set_shader_parameter("detail_texture", load("res://assets/nature/meadow_detail.png"))
	material.set_shader_parameter("detail_scale", 32.0)
	material.set_shader_parameter("detail_strength", 0.30)
	terrain = MeshInstance3D.new()
	terrain.name = "Ground"
	terrain.mesh = mesh
	terrain.material_override = material
	terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(terrain)
	var body := StaticBody3D.new()
	body.name = "GroundCollision"
	body.collision_layer = 1
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	body.add_child(shape)
	add_child(body)


func _normal_at(x: float, z: float) -> Vector3:
	var e := 0.28
	var hx := height_at(x + e, z) - height_at(x - e, z)
	var hz := height_at(x, z + e) - height_at(x, z - e)
	return Vector3(-hx, 2.0 * e, -hz).normalized()


func _build_water() -> void:
	var water := MeshInstance3D.new()
	var disc := CylinderMesh.new()
	disc.top_radius = 7.0
	disc.bottom_radius = 7.0
	disc.height = 0.06
	disc.radial_segments = 64
	disc.rings = 1
	water.mesh = disc
	water.position = Vector3(-16.0, WATER_LEVEL, 8.0)
	water.scale = Vector3(1.0, 1.0, 0.74)
	var material := ShaderMaterial.new()
	material.shader = preload("res://world/meadow_water.gdshader")
	water.material_override = material
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	for i in 11:
		var angle := TAU * i / 11.0
		var at := Vector3(-16.0 + cos(angle) * (4.4 + rng.randf() * 2.3), WATER_LEVEL + 0.04, 8.0 + sin(angle) * (3.3 + rng.randf() * 1.6))
		# 334: draw the pad's size and turn before skipping, so the scatter that
		# follows keeps the same random sequence. Keep pads off the bridge deck and
		# both approaches: a pad over the deck hid the direction marks.
		var pad_scale := 1.2 + rng.randf() * 0.8
		var pad_yaw := rng.randf() * TAU
		if absf(PondBridgeFrame.along_of(at)) < 7.5 and absf(PondBridgeFrame.across_of(at)) < 3.6:
			continue
		var pad := _add_scene("res://assets/nature/Lilypad.glb", at, pad_scale, pad_yaw, false)
		pad.scale.y = 0.2
	var reed_occluders: Array = []
	for i in 24:
		var angle := rng.randf() * TAU
		var radius := 6.4 + rng.randf() * 2.0
		var at := Vector3(-16.0 + cos(angle) * radius, 0, 8.0 + sin(angle) * radius * 0.75)
		# 334: the corridor reaches the near-bank approach as well as the deck, so
		# no reed stands in the sightline from path 4. Draw the two random values
		# even when a reed is skipped, so every later scatter keeps its old spot.
		var reed_scale := 1.0 + rng.randf() * 1.1
		var reed_yaw := rng.randf() * TAU
		if at.x > -15.0 and at.z > 4.0 and at.z < 16.5:
			continue
		var reed := _add_scene("res://assets/nature/Plant_4.glb", at, reed_scale, reed_yaw)
		reed.scale.y *= 1.8
		reed_occluders.append([at, reed_scale])
	# 508: the tall reed clumps are visual only, so the chase camera used to sit
	# inside their leaves and hide the child. One camera-only body on layer 8
	# (bit 128) gives the chase sphere cast a trunk per clump to pull in against;
	# the child's own mask is layer 1, so she still walks between them.
	var reed_guard := StaticBody3D.new()
	reed_guard.name = "ReedCameraOccluder"
	reed_guard.collision_layer = 128
	reed_guard.collision_mask = 0
	reed_guard.set_meta("camera_occluder", true)
	for entry: Array in reed_occluders:
		var reed_at: Vector3 = entry[0]
		var reed_size: float = entry[1]
		var reed_shape := CollisionShape3D.new()
		var reed_cylinder := CylinderShape3D.new()
		reed_cylinder.radius = 0.85 * reed_size
		reed_cylinder.height = 3.0
		reed_shape.shape = reed_cylinder
		reed_shape.position = Vector3(reed_at.x, height_at(reed_at.x, reed_at.z) + 1.3, reed_at.z)
		reed_guard.add_child(reed_shape)
	add_child(reed_guard)


func _build_path_details() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("#8d8a82")
	stone.roughness = 0.98
	var pebble := StandardMaterial3D.new()
	pebble.albedo_color = Color("#b6aa95")
	pebble.roughness = 1.0
	var lantern_wood := StandardMaterial3D.new()
	lantern_wood.albedo_color = Color("#5d3b2b")
	lantern_wood.roughness = 0.95
	var lantern_glow := StandardMaterial3D.new()
	lantern_glow.albedo_color = Color("#ffbf6b")
	lantern_glow.emission_enabled = true
	lantern_glow.emission = Color("#ffbf63")
	lantern_glow.emission_energy_multiplier = 0.9
	var lantern_index := 0
	var start := AdventureContent.vec(catalog.zones["meadow"].spawn)
	var arrival := Vector2(start.x, start.z)
	for line_index in 3:
		var line: Array = PATHS[line_index]
		for i in range(line.size() - 1):
			var a: Vector2 = line[i]
			var b: Vector2 = line[i + 1]
			var steps := maxi(1, int(a.distance_to(b) / 2.8))
			for step in steps:
				var t := (float(step) + 0.5) / steps
				var p := a.lerp(b, t)
				var at := Vector3(p.x + rng.randf_range(-0.22, 0.22), height_at(p.x, p.y) + 0.035, p.y + rng.randf_range(-0.22, 0.22))
				var slab := MeshInstance3D.new()
				var slab_mesh := CylinderMesh.new()
				slab_mesh.top_radius = rng.randf_range(0.32, 0.58)
				slab_mesh.bottom_radius = slab_mesh.top_radius * 0.92
				slab_mesh.height = 0.07
				slab_mesh.radial_segments = 7
				slab.mesh = slab_mesh
				slab.material_override = stone
				slab.position = at
				slab.rotation.y = rng.randf() * TAU
				slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(slab)
				if rng.randf() < 0.55:
					var chip := MeshInstance3D.new()
					var chip_mesh := SphereMesh.new()
					chip_mesh.radius = rng.randf_range(0.05, 0.12)
					chip_mesh.height = chip_mesh.radius * 2.0
					chip_mesh.radial_segments = 6
					chip_mesh.rings = 3
					chip.mesh = chip_mesh
					chip.material_override = pebble
					chip.position = at + Vector3(rng.randf_range(-0.7, 0.7), 0.02, rng.randf_range(-0.7, 0.7))
					add_child(chip)
				if line_index == 0 and step == steps - 1 and lantern_index < 5:
					var spot := Vector2(p.x + 2.5, p.y)
					if spot.distance_to(arrival) < 8.0:
						continue
					lantern_index += 1
					_build_path_lantern(Vector3(spot.x, height_at(spot.x, spot.y), spot.y), lantern_wood, lantern_glow)


func _build_path_lantern(at: Vector3, wood: StandardMaterial3D, glow: StandardMaterial3D) -> void:
	var post := MeshInstance3D.new()
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.055
	post_mesh.bottom_radius = 0.09
	post_mesh.height = 1.9
	post_mesh.radial_segments = 8
	post.mesh = post_mesh
	post.material_override = wood
	post.position = at + Vector3.UP * 0.95
	add_child(post)
	var lamp := MeshInstance3D.new()
	var lamp_mesh := SphereMesh.new()
	lamp_mesh.radius = 0.105
	lamp_mesh.height = 0.21
	lamp_mesh.radial_segments = 12
	lamp_mesh.rings = 6
	lamp.mesh = lamp_mesh
	lamp.material_override = glow
	lamp.position = at + Vector3.UP * 1.94
	add_child(lamp)
	var cap := MeshInstance3D.new()
	var cap_mesh := CylinderMesh.new()
	cap_mesh.top_radius = 0.02
	cap_mesh.bottom_radius = 0.17
	cap_mesh.height = 0.12
	cap_mesh.radial_segments = 8
	cap.mesh = cap_mesh
	cap.material_override = wood
	cap.position = at + Vector3.UP * 2.10
	add_child(cap)
	var light := OmniLight3D.new()
	light.light_color = Color("#ffca75")
	light.light_energy = 0.30
	light.omni_range = 3.6
	light.position = at + Vector3.UP * 1.92
	add_child(light)


func _scatter_grass() -> void:
	var mesh := Scenery.grass_clump_mesh(rng)
	var unit := 1.0
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in 16000:
		# Bias the scatter toward the playable heart of the meadow: dense ground
		# cover where the child actually walks, thin at the rim.
		var spread := sqrt(rng.randf()) * 52.0
		var angle := rng.randf() * TAU
		var x := cos(angle) * spread
		var z := sin(angle) * spread
		if is_on_path(x, z, 0.3):
			continue
		if Vector2(x + 16, (z - 8) / 0.74).length() < 8.0:
			continue
		if Vector2(x, z).length() > 56.0:
			continue
		var s := unit * rng.randf_range(0.7, 1.5)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.4), s))
		transforms.append(Transform3D(basis, Vector3(x, height_at(x, z) + 0.01, z)))
		colors.append(Color(0.68 + rng.randf() * 0.22, 0.82 + rng.randf() * 0.15, 0.50 + rng.randf() * 0.16))
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_color(i, colors[i])
	var node := MultiMeshInstance3D.new()
	node.name = "Grass"
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.WHITE
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	node.material_override = material
	add_child(node)


func _scatter_flowers() -> void:
	var mesh := Scenery.flower_clump_mesh()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	var palette := [Color("#ffd86c"), Color("#ff9eb5"), Color("#a8d8ff"), Color("#f3e7ff"), Color("#ffb86e")]
	var unit := 1.35
	# Blooms grow in drifts, the way a meadow does, instead of an even sprinkle.
	for i in 130:
		var centre := Vector2(rng.randf_range(-40, 40), rng.randf_range(-30, 38))
		var tint: Color = palette[rng.randi() % palette.size()]
		for j in rng.randi_range(4, 12):
			var x := centre.x + rng.randf_range(-2.6, 2.6)
			var z := centre.y + rng.randf_range(-2.6, 2.6)
			if is_on_path(x, z, 0.8) or Vector2(x + 16, (z - 8) / 0.74).length() < 8.0:
				continue
			var s := unit * rng.randf_range(0.8, 1.4)
			var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s))
			transforms.append(Transform3D(basis, Vector3(x, height_at(x, z) + 0.01, z)))
			colors.append(tint.lerp(Color.WHITE, rng.randf() * 0.25))
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i, transforms[i])
		mm.set_instance_color(i, colors[i])
	var node := MultiMeshInstance3D.new()
	node.name = "Flowers"
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	node.material_override = material
	add_child(node)


func _plant_trees() -> void:
	var trees := [
		[-10.5, 29.0, "birch", 1.6, 0.4], [10.8, 30.2, "common", 1.5, 1.1],
		[-17.5, 26.0, "common2", 1.8, 2.2], [18.5, 25.5, "birch3", 1.7, 0.2],
		[-2.2, 10.2, "willow", 1.0, 0.6], [8.5, 9.8, "common3", 1.35, 2.4],
		[-22.0, 19.5, "common5", 1.8, 1.4], [32.0, 24.0, "birch", 1.5, 2.8],
		[-32.0, 10.0, "pine", 1.7, 0.5], [34.0, 6.0, "pine4", 1.55, 1.8],
		[-36.0, -4.0, "willow3", 1.7, 2.3], [36.0, -2.0, "common2", 1.8, 0.9],
		[-14.0, -15.0, "birch3", 1.5, 1.7], [14.0, -18.0, "common5", 1.6, 2.0],
		[-25.0, -25.0, "pine", 1.9, 0.2], [25.0, -27.0, "willow", 1.7, 1.3],
		[-42.0, 24.0, "common", 2.0, 2.5], [42.0, 22.0, "birch", 1.8, 1.0],
		[-44.0, -20.0, "pine4", 2.1, 0.4], [44.0, -22.0, "common3", 1.9, 2.1],
		[-6.0, 42.0, "birch", 1.9, 1.2], [8.0, 43.0, "common2", 1.8, 2.7],
		[-30.0, 34.0, "common5", 2.1, 0.8], [30.0, 35.0, "birch3", 2.0, 1.9],
		[-48.0, 6.0, "willow3", 2.0, 2.1],
	]
	for entry in trees:
		var at := Vector3(entry[0], 0, entry[1])
		var scale: float = entry[3]
		var node := _add_scene(TREE_PATHS[entry[2]], at, scale, entry[4])
		if node:
			_add_tree_collision(node, 0.30 * scale, 2.2 * scale)
	for i in 16:
		var angle := rng.randf() * TAU
		var radius := rng.randf_range(34.0, 48.0)
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		if is_on_path(x, z, 2.0):
			continue
		var key: String = ["birch", "common", "common2", "pine", "willow"][rng.randi() % 5]
		var node := _add_scene(TREE_PATHS[key], Vector3(x, 0, z), rng.randf_range(1.2, 2.0), rng.randf() * TAU)
		if node:
			_add_tree_collision(node, 0.25, 2.0)
	for i in 10:
		var angle := rng.randf() * TAU
		var radius := rng.randf_range(44.0, 58.0)
		var x := cos(angle) * radius
		var z := sin(angle) * radius
		if is_on_path(x, z, 2.5):
			continue
		var key: String = ["birch", "common2", "pine", "willow3"][rng.randi() % 4]
		_add_scene(TREE_PATHS[key], Vector3(x, 0, z), rng.randf_range(1.6, 2.4), rng.randf() * TAU)


# 623b: the Star Tree stands 1.4 m further north (z 4.0 -> 5.4, x 0): in the
# 170-06 boot camera its trunk covered the left border and the "Pe" of the
# Cove name plate. The GLB itself is unchanged; its placement, its collider
# (a child of the node), its limbs, roots, vines, leaves, stars and face all
# move with this constant. No path point changes.
const STAR_TREE_Z := 5.4

# 623c: the Market Lantern Spire stands between the Cove and Grove name
# plates of the 170-06 boot camera at (4.6, height_at, -1.4), scale 1.0,
# yaw 0. Move it by editing this line only; qa_372_market_check.gd pins
# the same x/z in its SPIRE_AT. Its base planter is 0.55 m radius; it has
# no collider and moves no path. See docs/qa/623-look-pass.md 623c.
const SPIRE_AT := Vector3(4.6, 0.0, -1.4)

# 627b: the market spire's planter drum is an octagon: bottom ring circumradius
# 0.550 and flat-face (inscribed) radius 0.508 at 0.14 m below SPIRE_AT.y, top
# ring 0.500 / 0.462 at 0.46 m above it (measured from the GLB). The play
# collider is one cylinder radius 0.48 (inside the visible flats at the ground,
# 0.497, and within 0.018 m of the visible flat at the drum top), height 0.46,
# standing on the ground: the child stops at the planter.
const SPIRE_FOOT_RADIUS_627B := 0.48
const SPIRE_FOOT_HEIGHT_627B := 0.46


func _build_star_tree() -> void:
	star_tree = _add_scene("res://assets/models/star_tree_alpha8.glb", Vector3(0, 0, STAR_TREE_Z), 4.6, 0.18)
	if star_tree == null:
		return
	_rebase_tree_parts(star_tree)
	_add_tree_collision(star_tree, 1.45, 5.0)
	_shape_star_tree(star_tree)
	_dress_star_tree()
	_fit_tree_face(star_tree)
	var moss := StandardMaterial3D.new()
	moss.albedo_color = Color("#5d8f45")
	moss.roughness = 1.0
	for i in 5:
		var angle := TAU * i / 5.0 + 0.4
		var patch := MeshInstance3D.new()
		var patch_mesh := SphereMesh.new()
		patch_mesh.radius = 0.55
		patch_mesh.height = 1.1
		patch_mesh.radial_segments = 12
		patch_mesh.rings = 6
		patch.mesh = patch_mesh
		patch.material_override = moss
		patch.position = Vector3(cos(angle) * 1.2, 0.2, STAR_TREE_Z + sin(angle) * 1.2)
		patch.scale = Vector3(1.2, 0.28, 1.0)
		add_child(patch)
	var glow := MeshInstance3D.new()
	var glow_mesh := SphereMesh.new()
	glow_mesh.radius = 0.34
	glow_mesh.height = 0.68
	glow_mesh.radial_segments = 20
	glow_mesh.rings = 10
	glow.mesh = glow_mesh
	var glow_mat := StandardMaterial3D.new()
	glow_mat.albedo_color = Color("#ffc46a")
	glow_mat.emission_enabled = true
	glow_mat.emission = Color("#ffb24e")
	glow_mat.emission_energy_multiplier = 0.45
	glow.material_override = glow_mat
	glow.position = Vector3(0, 6.0, STAR_TREE_Z + 1.65)
	add_child(glow)
	var rune := TorusMesh.new()
	rune.inner_radius = 1.65
	rune.outer_radius = 1.75
	rune.rings = 48
	rune.ring_segments = 12
	var rune_node := MeshInstance3D.new()
	rune_node.mesh = rune
	var rune_mat := StandardMaterial3D.new()
	rune_mat.albedo_color = Color("#f5c777")
	rune_mat.emission_enabled = true
	rune_mat.emission = Color("#ffbe5e")
	rune_mat.emission_energy_multiplier = 0.55
	rune_node.material_override = rune_mat
	rune_node.position = Vector3(0, 4.9, STAR_TREE_Z)
	rune_node.rotation.x = PI / 2
	add_child(rune_node)
	var vine_green := StandardMaterial3D.new()
	vine_green.albedo_color = Color("#4f8d52")
	vine_green.roughness = 0.95
	var blossom := StandardMaterial3D.new()
	blossom.albedo_color = Color("#e86f9f")
	blossom.roughness = 0.8
	for i in 6:
		var angle := TAU * i / 6.0 + 0.3
		var radius := 2.6 + (i % 3) * 0.35
		# 623b: vines i=3,4,5 hang on the camera side in the 170-06 boot view and
		# crossed the Cove plate text; they now drop 1.20..1.30 m so they end
		# above the plate rows there and still read as vines from the path. The
		# three far vines keep their old drop.
		var top := Vector3(cos(angle) * radius, 7.0 + (i % 2) * 0.5, STAR_TREE_Z + sin(angle) * radius)
		var length := 2.4 + (i % 4) * 0.55 if i < 3 else 1.20 + 0.05 * (i - 3)
		var vine := MeshInstance3D.new()
		var vine_mesh := CylinderMesh.new()
		vine_mesh.top_radius = 0.035
		vine_mesh.bottom_radius = 0.055
		vine_mesh.height = length
		vine_mesh.radial_segments = 6
		vine.mesh = vine_mesh
		vine.material_override = vine_green
		vine.position = top - Vector3.UP * length * 0.5
		add_child(vine)
		for leaf in 2:
			var leaf_node := MeshInstance3D.new()
			var leaf_mesh := SphereMesh.new()
			leaf_mesh.radius = 0.13
			leaf_mesh.height = 0.22
			leaf_mesh.radial_segments = 8
			leaf_mesh.rings = 4
			leaf_node.mesh = leaf_mesh
			leaf_node.material_override = vine_green if leaf % 2 == 0 else blossom
			var drop := 0.55 + leaf * 0.75 if i < 3 else 0.32 + leaf * (length - 0.52)
			leaf_node.position = top - Vector3.UP * drop + Vector3(cos(angle + 1.2) * 0.08, 0, sin(angle + 1.2) * 0.08)
			add_child(leaf_node)
	# Layered leaf clusters and hanging lights break up the imported canopy.
	var leaf_mesh := SphereMesh.new()
	leaf_mesh.radius = 1.0
	leaf_mesh.height = 2.0
	leaf_mesh.radial_segments = 10
	leaf_mesh.rings = 5
	var leaf_multi := MultiMesh.new()
	leaf_multi.transform_format = MultiMesh.TRANSFORM_3D
	leaf_multi.use_colors = true
	leaf_multi.mesh = leaf_mesh
	leaf_multi.instance_count = 22
	var cluster_colors: Array[Color] = [
		Color("#2f6e4f"), Color("#43855b"), Color("#5b9b69"),
		Color("#77ad70"), Color("#3b7a52"), Color("#8ab77a"),
	]
	for i in 22:
		var angle := TAU * i / 22.0 + rng.randf_range(-0.14, 0.14)
		var radius := rng.randf_range(1.9, 4.1)
		var at := Vector3(cos(angle) * radius, rng.randf_range(6.4, 10.6), STAR_TREE_Z + sin(angle) * radius)
		var size := rng.randf_range(0.52, 1.15)
		leaf_multi.set_instance_transform(i, Transform3D(Basis().scaled(Vector3(
			size * rng.randf_range(1.0, 1.35), size * rng.randf_range(0.62, 0.92), size * rng.randf_range(0.9, 1.2))), at))
		leaf_multi.set_instance_color(i, cluster_colors[i % cluster_colors.size()])
	var leaves := MultiMeshInstance3D.new()
	leaves.multimesh = leaf_multi
	var leaf_material := StandardMaterial3D.new()
	leaf_material.albedo_color = Color.WHITE
	leaf_material.vertex_color_use_as_albedo = true
	leaf_material.roughness = 0.92
	leaves.material_override = leaf_material
	leaves.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(leaves)
	var star_mesh := SphereMesh.new()
	star_mesh.radius = 1.0
	star_mesh.height = 2.0
	star_mesh.radial_segments = 6
	star_mesh.rings = 3
	var star_multi := MultiMesh.new()
	star_multi.transform_format = MultiMesh.TRANSFORM_3D
	star_multi.mesh = star_mesh
	star_multi.instance_count = 12
	for i in 12:
		var angle := TAU * i / 12.0 + 0.2
		var radius := rng.randf_range(1.6, 3.8)
		var size := rng.randf_range(0.10, 0.18)
		star_multi.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * size),
			Vector3(cos(angle) * radius, rng.randf_range(5.8, 8.6), STAR_TREE_Z + sin(angle) * radius)))
	var stars := MultiMeshInstance3D.new()
	stars.multimesh = star_multi
	var star_material := StandardMaterial3D.new()
	star_material.albedo_color = Color("#ffe4a0")
	star_material.emission_enabled = true
	star_material.emission = Color("#ffca72")
	star_material.emission_energy_multiplier = 1.3
	star_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stars.material_override = star_material
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stars)
	# A quiet breathing light around the base makes the landmark readable at distance.
	tree_light = OmniLight3D.new()
	tree_light.light_color = Color("#ffd18a")
	tree_light.light_energy = 1.4
	tree_light.omni_range = 16.0
	tree_light.position = Vector3(0, 3.0, STAR_TREE_Z + 2.0)
	add_child(tree_light)


func _rebase_tree_parts(tree: Node3D) -> void:
	# This asset's meshes are Y-up but its exported part offsets describe
	# the Blender ground plane. Convert offsets only, keeping the meshes upright.
	var trunk := tree.find_child("trunk", true, false) as MeshInstance3D
	if trunk == null:
		return
	var origin := trunk.position
	for part: MeshInstance3D in tree.find_children("*", "MeshInstance3D", true, false):
		var source := part.position - origin
		part.position = Vector3(source.x, -source.z, source.y)
		if part.name.begins_with("limb_") or part.name.begins_with("root_") or part.name.begins_with("thread_") or part.name.begins_with("light_") or part.name.begins_with("trunk_band"):
			part.hide()
	var box := trunk.global_transform * trunk.mesh.get_aabb()
	tree.position.y += height_at(0, STAR_TREE_Z) + 0.02 - box.position.y
	var bark := Scenery.material(Color("#694d38"))
	for i in 6:
		var angle := TAU * i / 6.0
		var direction := Vector3(cos(angle), 0, sin(angle))
		var end := Vector3(0, 0, STAR_TREE_Z) + direction * (1.60 + 0.18 * (i % 3))
		end.y = height_at(end.x, end.z) + 0.07
		var start := Vector3(0, height_at(0, STAR_TREE_Z) + 0.72, STAR_TREE_Z) + direction * 0.64
		_branch(self, start, end, 0.22, bark)


## The imported tree fans seventeen flat boards out of the trunk at one
## height, which reads as a beach umbrella from the meadow path. Hide the
## boards and grow three tiers of round limbs that reach into the canopy.
func _shape_star_tree(tree: Node3D) -> void:
	var trunk := tree.find_child("trunk", true, false) as MeshInstance3D
	var box := trunk.global_transform * trunk.mesh.get_aabb() if trunk else _bounds(tree)
	var height := maxf(box.size.y, 1.0)
	var base := box.position.y
	for limb in tree.find_children("limb_*", "MeshInstance3D", true, false):
		(limb as MeshInstance3D).visible = false
	# The importer drops the glTF node names, so the boards are found by
	# shape: one thin axis and one long axis, unlike the rounded canopy lobes.
	for mesh_node in tree.find_children("*", "MeshInstance3D", true, false):
		var board := mesh_node as MeshInstance3D
		if board.mesh == null:
			continue
		var size: Vector3 = (board.global_transform * board.mesh.get_aabb()).size
		var dims: Array[float] = [size.x, size.y, size.z]
		dims.sort()
		if dims[0] < 0.32 and dims[2] > 1.0:
			board.visible = false
	var bark := Scenery.material(Color("#6b4a33"))
	var tiers: Array[Vector2] = [Vector2(0.36, 3), Vector2(0.46, 4), Vector2(0.56, 4)]
	for tier in tiers:
		var at_y := base + height * tier.x
		var count := int(tier.y)
		var trunk_width := maxf(0.020 * height, 0.10)
		for i in count:
			var angle := TAU * i / count + tier.x * 9.0
			var reach := height * (0.085 + 0.015 * (i % 3))
			var from := Vector3(cos(angle) * trunk_width * 0.6, at_y, STAR_TREE_Z + sin(angle) * trunk_width * 0.6)
			var to := Vector3(cos(angle) * reach, at_y + height * (0.08 + 0.02 * (i % 2)), STAR_TREE_Z + sin(angle) * reach)
			_branch(self, from, to, trunk_width * 1.2, bark)
			var leaf := Scenery.material(Color("#4f8f5e"))
			Scenery.orb(self, height * 0.030, to, leaf)
			if i % 2 == 0:
				var twig_end := to + Vector3(cos(angle + 0.5) * reach * 0.45, height * 0.07, sin(angle + 0.5) * reach * 0.45)
				_branch(self, to, twig_end, trunk_width * 0.8, bark)


## The Star Tree is the landmark, and at 8 m its trunk read as a flat slab: one
## bark value, a straight edge, no roots. This adds a flare at the foot, four
## strips of different bark, and five roots that break the silhouette.
func _dress_star_tree() -> void:
	var foot := height_at(0.0, STAR_TREE_Z)
	var dark := Scenery.material(Color("#5d3f2b"), 0.9)
	var mid := Scenery.material(Color("#6f4d33"), 0.9)
	var pale := Scenery.material(Color("#84603f"), 0.9)
	# The flare: a wide, shallow taper so the trunk meets the ground instead of
	# dropping into it.
	var flare := CylinderMesh.new()
	flare.top_radius = 1.15
	flare.bottom_radius = 2.35
	flare.height = 1.5
	flare.radial_segments = 18
	var skirt := Scenery.place(self, flare, Vector3(0, foot + 0.62, STAR_TREE_Z), dark)
	skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Four vertical bark strips, each a different value, so the trunk turns.
	var strips := [dark, mid, pale, mid]
	for i in 4:
		var angle := TAU * float(i) / 4.0 + 0.35
		var strip := Scenery.column(self, 0.22, 3.4, Vector3(cos(angle) * 1.32, foot + 1.9, STAR_TREE_Z + sin(angle) * 1.32), strips[i], 7)
		strip.scale = Vector3(1.0, 1.0, 0.55)
		strip.rotation.y = angle
	# Five roots that leave the flare and break the straight edge at 8 m.
	for i in 5:
		var angle := TAU * float(i) / 5.0 + 0.2
		var root := CylinderMesh.new()
		root.top_radius = 0.16
		root.bottom_radius = 0.42
		root.height = 2.2
		root.radial_segments = 8
		var piece := Scenery.place(self, root, Vector3(cos(angle) * 2.3, foot + 0.28, STAR_TREE_Z + sin(angle) * 2.3), mid)
		piece.rotation = Vector3(0.0, -angle, PI * 0.5)
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _fit_tree_face(tree: Node3D) -> void:
	var trunk := tree.find_child("trunk", true, false) as MeshInstance3D
	if trunk == null:
		return
	var bark := trunk.global_transform * trunk.mesh.get_aabb()
	# 623b: the face sits 0.16 m closer to the trunk (bark.end.z - 0.26): at the
	# moved position (z 5.4) the chase camera pose at (-0.39, 1.80, 7.08) hit the
	# left eye orb (qa_541_cam_occluders meadow); the eye surface was at 7.14.
	var at := Vector3(bark.get_center().x, height_at(0, STAR_TREE_Z) + 2.12, bark.end.z - 0.26)
	var cream := Scenery.material(Color("#ffe4ab"), 0.07)
	var ink := Scenery.material(Color("#442f36"))
	var face := Node3D.new()
	add_child(face)
	face.global_position = at
	for name in ["left_eye", "right_eye", "left_pupil", "right_pupil", "smile_left", "smile_right"]:
		var old := tree.find_child(name, true, false) as MeshInstance3D
		if old:
			old.hide()
	for side in [-1.0, 1.0]:
		var x: float = side * 0.35
		Scenery.orb(face, 0.22, Vector3(x, 0.05, 0.0), cream).scale = Vector3(1, 1.32, 0.45)
		Scenery.orb(face, 0.105, Vector3(x, 0.012, 0.10), ink).scale = Vector3(0.84, 1.24, 0.55)
	var smile := Curve3D.new()
	for i in 9:
		var t := (i - 4.0) / 4.0
		smile.add_point(Vector3(t * 0.23, -0.29 + t * t * 0.11, 0.08))
	for i in range(1, smile.point_count):
		_branch(face, smile.get_point_position(i - 1), smile.get_point_position(i), 0.027, ink)


func _branch(parent: Node3D, from: Vector3, to: Vector3, radius: float, surface: Material) -> void:
	var span := to - from
	if span.length() < 0.01:
		return
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius * 0.30
	mesh.bottom_radius = radius
	mesh.height = span.length()
	mesh.radial_segments = 8
	mesh.rings = 1
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = surface
	parent.add_child(node)
	node.position = (from + to) * 0.5
	node.look_at_from_position(node.position, to, Vector3.UP if absf(span.normalized().y) < 0.98 else Vector3.FORWARD)
	node.rotate_object_local(Vector3.RIGHT, PI * 0.5)




## The path lanterns: wooden posts with iron lamps along the walk to the garden.
## Two scenes (lit and unlit glass) so the count of lit posts can vary, one post
## half buried, one leaning, all off the walking line.
func _build_path_lanterns() -> void:
	for i in MeadowLanterns.POSTS.size():
		var spec: Dictionary = MeadowLanterns.POSTS[i]
		var scene := MeadowLanterns.LIT if spec["lit"] else MeadowLanterns.UNLIT
		var post := scene.instantiate() as Node3D
		post.name = "PathLantern%d" % i
		var spot := MeadowLanterns.ground_point(spec)
		var stretch: float = spec["stretch"]
		post.position = Vector3(spot.x, height_at(spot.x, spot.y) - float(spec["sink"]), spot.y)
		post.rotation.y = atan2(-(spec["at"].x - spot.x), -(spec["at"].y - spot.y))
		post.rotation.z = float(spec["lean"])
		post.scale = Vector3.ONE * stretch
		post.add_to_group("path_lantern")
		post.set_meta("lit", spec["lit"])
		add_child(post)
		if spec["lit"]:
			var lamp := OmniLight3D.new()
			lamp.light_color = Color("#ffcf8a")
			lamp.light_energy = 0.42
			lamp.omni_range = 3.4
			lamp.position = Vector3(0.0, 1.95 * stretch, 0.36 * stretch)
			post.add_child(lamp)


## 191: the market has to say "things happen here" from 12 m, and the far bank of
## the pond bridge has to give the eye something to cross to. No new system: two
## batched props, three warm lights and one quiet bell from the game's own clips.
var _pennants: MultiMeshInstance3D
var _pennant_bases: Array[Transform3D] = []
var _pennant_swing := 0.0

const MARKET_LAMP := Vector3(6.9, 0.0, 4.4)
const BRIDGE_LAMP := Vector3(-17.6, 0.0, 2.8)



func _build_places_pass() -> void:
	var wood := Scenery.material(Color("#7d5637"))
	var rope := Scenery.material(Color("#cbb184"))
	# The rope and its two posts, either side of the market's open side.
	var left := Vector3(3.60, height_at(3.60, 9.20), 9.20)
	var right := Vector3(3.60, height_at(3.60, 0.20), 0.20)
	for end in [left, right]:
		var post := Scenery.column(self, 0.09, 2.5, end + Vector3(0, 1.25, 0), wood, 6)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var span := right - left
	var wire := Scenery.box(self, Vector3(0.03, 0.03, span.length()), (left + right) * 0.5 + Vector3(0, 2.36, 0), rope)
	wire.look_at_from_position((left + right) * 0.5 + Vector3(0, 2.36, 0), right + Vector3(0, 2.36, 0), Vector3.UP)
	wire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Six cloth pennants along the rope, in the awnings' own colours plus a cream
	# and a green, so the square reads as one trade with many goods.
	var flag := BoxMesh.new()
	flag.size = Vector3(0.52, 0.62, 0.03)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = flag
	var tints: Array[Color] = [Color("#a8322a"), Color("#e7b94f"), Color("#3a3f8f"), Color("#f1e6c8"), Color("#1f6f6a"), Color("#c9683a")]
	var count := tints.size()
	multi.instance_count = count
	for i in count:
		var t := (float(i) + 0.5) / float(count)
		var at: Vector3 = left.lerp(right, t) + Vector3(0, 2.02, 0)
		# The row runs north-south now, so every flag's face turns west to the path.
		var basis := Basis(Vector3.UP, PI * 0.5)
		var spot := Transform3D(basis, at)
		_pennant_bases.append(spot)
		multi.set_instance_transform(i, spot)
		multi.set_instance_color(i, tints[i])
	_pennants = MultiMeshInstance3D.new()
	_pennants.name = "MarketPennants"
	_pennants.multimesh = multi
	_pennants.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pennant_material := StandardMaterial3D.new()
	pennant_material.vertex_color_use_as_albedo = true
	pennant_material.roughness = 0.85
	pennant_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_pennants.material_override = pennant_material
	add_child(_pennants)
	# Three hanging lanterns over the square and one warm light: the pool the eye
	# lands on from the path. Lit all day, because a market keeps its lamps on.
	var lamp_glow := Scenery.material(Color("#ffd18a"), 0.35)
	lamp_glow.emission_enabled = true
	lamp_glow.emission = Color("#ffc26f")
	# 228: the lanterns over the counters carry the square from the path, so the
	# globe is brighter than the paper lanterns elsewhere. Same material, no new
	# light.
	lamp_glow.emission_energy_multiplier = 2.2
	for spot in [Vector2(5.6, 3.4), Vector2(7.0, 4.6), Vector2(10.3, 7.6)]:
		var ground := height_at(spot.x, spot.y)
		Scenery.orb(self, 0.19, Vector3(spot.x, ground + 2.30, spot.y), lamp_glow)
	var pool := OmniLight3D.new()
	pool.name = "MarketPool"
	pool.light_color = Color("#ffcf8a")
	# 228: the square has to be the warmest spot in the frame from the path.
	pool.light_energy = 1.35
	pool.omni_range = 10.5
	pool.shadow_enabled = false
	pool.position = Vector3(MARKET_LAMP.x, height_at(MARKET_LAMP.x, MARKET_LAMP.z) + 2.4, MARKET_LAMP.z)
	add_child(pool)
	# No market voice in this pass: every clip in the pack is a spoken line, and a
	# bell has to be baked before it can play. Recorded in docs/iterations/191-places.md.
	# The far bank of the pond bridge: a tall post with a lit head, on the bank the
	# child crosses to, so the near end has something to walk toward.
	var post := Scenery.column(self, 0.11, 3.05, Vector3(BRIDGE_LAMP.x, height_at(BRIDGE_LAMP.x, BRIDGE_LAMP.z) + 1.52, BRIDGE_LAMP.z), wood, 7)
	post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var head_at := Vector3(BRIDGE_LAMP.x, height_at(BRIDGE_LAMP.x, BRIDGE_LAMP.z) + 3.12, BRIDGE_LAMP.z)
	Scenery.orb(self, 0.26, head_at, lamp_glow)
	Scenery.ring(self, 0.40, 0.03, head_at + Vector3(0, -0.05, 0), lamp_glow)
	# No second light here on purpose: the head is emissive and reads at 14 m, and
	# a second omni measured about a millisecond a frame on this renderer, which a
	# landmark does not earn.
	print("PLACES191 market_lamp=%s pennants=%d beacon=%s" % [
		str(MARKET_LAMP), count, str(BRIDGE_LAMP),
	])


## 228: the two places a child walks past without knowing they are for something.
## Both are judged from the boots of a child, standing, 5-8 m away, so every
## piece below is sized to carry at that distance and from that side: the face of
## the counter the child arrives at, goods at eye height on it, a brass bell on
## the rope the square already rings, crates and a barrel beside the counters, and
## across the water a gate arch with a warm lantern over a pale stone way out.
##
## Materials are made once and shared, because a hub material is compile time at
## boot (224). Eight new ones for the whole pass.
var _bell: Node3D
var _bell_swing := 0.0
var _bridge_lantern: Node3D
var _bridge_swing := 0.0
var _valance: MultiMeshInstance3D
var _valance_bases: Array[Transform3D] = []
var _valance_colors: Array[Color] = []
var _hang_swing := 0.0
var _hang_tick := 0
var _market_lanterns: MultiMeshInstance3D
var _market_fruit: MultiMeshInstance3D
var _market_strips: MultiMeshInstance3D
var _hang_lantern_data: Array[Dictionary] = []
var _hang_fruit_data: Array[Dictionary] = []
var _hang_strip_data: Array[Dictionary] = []


func _build_read_pass() -> void:
	# Materials are made once and shared across the whole pass.
	var wood := Scenery.material(Color("#7d5637"))
	var cloth_base := Scenery.material(Color("#b8805a"))
	var brass := Scenery.material(Color("#b9823a"), 0.18)
	var stone := Scenery.material(Color("#c9c0ae"), 0.30)
	var cream := Scenery.material(Color("#f1e6c8"))
	var warm := Scenery.material(Color("#ffcf8a"), 0.35)
	warm.emission_enabled = true
	warm.emission = Color("#ffc26f")
	warm.emission_energy_multiplier = 2.3
	var market_red := Scenery.material(Color("#a8322a"))
	var market_amber := Scenery.material(Color("#d99a4e"))
	var market_blue := Scenery.material(Color("#3a3f8f"))
	var produce_orange := Scenery.material(Color("#e2571f"))
	var produce_gold := Scenery.material(Color("#f0a11c"))
	var produce_green := Scenery.material(Color("#7c8f3a"))
	_market_read(cloth_base, cream, warm, wood, market_red, market_amber, market_blue, produce_orange, produce_gold, produce_green)
	_market_focal(cloth_base, cream, warm, wood, market_red, market_amber, market_blue, produce_orange, produce_gold, produce_green)
	_bell_read(wood, brass, warm)
	_bridge_read(wood, stone, cream, warm, cloth_base, market_red, market_amber)
	_build_market_hang(warm)


## 308: the pale paint the market band uses where a stall's cloth is too cool to
## paint timber with. It is the apron timber (#b8805a) lifted toward the cream
## rail (#f1e6c8), so the band stays in the pale wood family of the stalls beside
## it instead of reading as a cold panel.
const BAND_PAINT := Color("#d6a878")


## The stalls, made solid on the side the child arrives from and on the side the
## counter faces, with cloth tabs under both counter edges so the timber frame
## reads as a booth and not as scaffolding.
func _market_read(cloth_base: Material, cream: Material, warm: Material, wood: Material,
		market_red: Material, market_amber: Material, market_blue: Material,
		produce_orange: Material, produce_gold: Material, produce_green: Material) -> void:
	# 346: the stall dressing sits under one static container so StaticGeometryBatch
	# folds every post, tray, basket and cloth panel into a few draws. Nothing here
	# is added to a VillageStall node, so the stall footprint/collider probes keep
	# the authored model as their only measure.
	var group := Node3D.new()
	group.name = "MarketRead346"
	add_child(group)
	var teal := Scenery.material(Color("#1f6f6a"))
	var basket := Scenery.material(Color("#8a6238"))
	var cloth_mats: Array[Material] = [market_red, market_amber, market_blue, teal]
	var goods_sets: Array = [
		[produce_orange, market_red, produce_gold],
		[produce_green, produce_gold, produce_orange],
		[cream, produce_orange, produce_gold],
		[produce_gold, produce_green, market_red],
	]
	# 441 look cut: the 25 worked-earth aisle discs that covered the market lane
	# are gone, so the lane reads as ground and the stall row is not a carpet.
	var lane_discs := 0
	var static_pieces := 0
	for i in VillageStalls.STALLS.size():
		var spec: Dictionary = VillageStalls.STALLS[i]
		var at: Vector2 = spec["at"]
		var scale := float(spec["scale"])
		var basis := Basis(Vector3.UP, float(spec["yaw"])).scaled(Vector3.ONE * scale)
		var xf := Transform3D(basis, Vector3(at.x, height_at(at.x, at.y), at.y))
		var cloth: Color = spec["cloth"]
		var special := bool(spec["special"])
		var cloth_mat: Material = cloth_mats[i % cloth_mats.size()]
		var colours: Array = goods_sets[i % goods_sets.size()]
		# 346: the old pass covered each stall with two blank apron boards, front
		# and back, which read as flat orange walls under the awning. The counter
		# and shelves are now left open. A striped cloth skirt hangs from the
		# counter rail to the ground on the front (both faces on the round pavilion),
		# with an alternating long/short hem that reads as hung cloth, not a board.
		var sides: Array = [1.0, -1.0] if special else [1.0]
		for side: float in sides:
			var front := side * (0.985 if special else 1.035)
			_stall_box(group, xf, Vector3(2.18, 0.10, 0.08), Vector3(0.0, 0.86, front + side * 0.02), cloth_mat)
			static_pieces += 1
			for t in 7:
				var sx := -0.90 + float(t) * 0.30
				var cloth_h := 0.74 if t % 2 == 0 else 0.60
				_valance_bases.append(xf * Transform3D(
					Basis().scaled(Vector3(0.29 / 0.24, cloth_h / 0.34, 1.0)),
					Vector3(sx, 0.85 - cloth_h * 0.5, front + side * 0.045)))
				_valance_colors.append(cloth_mat.albedo_color if t % 2 == 0 else Color("#f1e6c8"))
		# 346: two wooden trays of piled produce on the counter top, where a child
		# can see them over the lip. Spheres are 0.21 m across, larger than the old
		# 0.23 cm orbs, and stand in two layers so the colours carry at 8 m.
		for slot in 2:
			var tx := -0.55 + float(slot) * 1.08
			var tz := 0.58 if special else 0.80
			_stall_box(group, xf, Vector3(0.60, 0.08, 0.46), Vector3(tx, 0.99, tz), wood)
			_stall_box(group, xf, Vector3(0.64, 0.06, 0.05), Vector3(tx, 1.03, tz - 0.20), basket)
			_stall_box(group, xf, Vector3(0.64, 0.06, 0.05), Vector3(tx, 1.03, tz + 0.20), basket)
			static_pieces += 3
			for row in 2:
				for col in 4:
					var orb := Scenery.orb(group, 0.105, Vector3.ZERO, colours[(row * 4 + col + slot) % colours.size()])
					var lx := tx - 0.21 + float(col) * 0.14 + (0.03 if row % 2 == 0 else -0.03)
					var lz := tz - 0.10 + float(row) * 0.20
					orb.transform = xf * Transform3D(Basis().scaled(Vector3(1.0, 0.92, 1.0)), Vector3(lx, 1.14, lz))
					orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
					orb.add_to_group("market_read")
					static_pieces += 1
			for top in 2:
				var orb := Scenery.orb(group, 0.105, Vector3.ZERO, colours[(slot + top) % colours.size()])
				orb.transform = xf * Transform3D(Basis(), Vector3(tx - 0.07 + float(top) * 0.14, 1.27, tz))
				orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				orb.add_to_group("market_read")
				static_pieces += 1
		# 346: a basket of the stall's produce on the ground beside the counter, at
		# child knee height. Ordinary stalls use the outer corner only so the
		# 170-08 stand and the aisle stay clear; the round pavilion gets both.
		for corner in ([0, 1] if special else [0]):
			var local_pt := Vector3((-1.26 if corner == 0 else 1.26), 0.0, 1.18)
			var wp: Vector3 = xf * local_pt
			var gy := height_at(wp.x, wp.z)
			var pot := Scenery.column(group, 0.30, 0.30, Vector3.ZERO, basket, 12)
			pot.transform = Transform3D(Basis(), Vector3(wp.x, gy + 0.15, wp.z))
			pot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			pot.add_to_group("market_read")
			static_pieces += 1
			for k in 4:
				var ang := TAU * float(k) / 4.0 + 0.4
				var orb := Scenery.orb(group, 0.105, Vector3.ZERO, colours[(k + corner) % colours.size()])
				orb.transform = Transform3D(Basis().scaled(Vector3(1.0, 0.9, 1.0)),
					Vector3(wp.x + cos(ang) * 0.13, gy + 0.33 + 0.04 * float(k % 2), wp.z + sin(ang) * 0.13))
				orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				orb.add_to_group("market_read")
				static_pieces += 1
		# Cloth fringe hanging from the eave, two long side ribbons and two warm
		# paper lanterns over each counter. They use the three swaying MultiMeshes
		# already drawn, so the booth looks alive without a new per-frame pass.
		for t in 9:
			var lx := -1.0 + float(t) * 0.25
			var strip_colour: Color = Color("#f1e6c8") if t % 2 == 0 else cloth
			_hang_strip(xf * Vector3(lx, 1.96, 1.05), Vector3(0.24, 0.34 + 0.06 * float(t % 3), 0.035), strip_colour, 0.3 + 0.25 * float(t))
		for side_x: float in [-1.0, 1.0]:
			_hang_strip(xf * Vector3(side_x * 1.14, 2.02, 0.72), Vector3(0.19, 0.78, 0.035), cloth if side_x < 0.0 else Color("#f1e6c8"), 0.9 + side_x * 0.3)
			_hang_lantern(xf * Vector3(side_x * 0.80, 1.98, 1.03), 0.24, 0.6 + absf(side_x))
		for hx: float in [-0.62, 0.60]:
			var anchor: Vector3 = xf * Vector3(hx, 1.94, 1.08)
			_hang_fruit(anchor, 0.27, 0.15, (colours[0] as StandardMaterial3D).albedo_color, 0.4 + absf(hx))
			_hang_fruit(anchor + Vector3(0.10, 0.0, 0.02), 0.34, 0.13, (colours[1] as StandardMaterial3D).albedo_color, 0.7 + absf(hx))
	# One draw for every cloth stripe and panel in the square.
	_build_valance()
	# A barrel and crate stack beside the row, out of the aisle now, with produce
	# on the top crate so the corner reads as goods, not boxes.
	_barrel(Vector3(4.42, 0.0, 4.02), wood, group, "market_read")
	var crates := Vector3(4.58, 0.0, 4.86)
	_crate_stack(crates, wood, group, "market_read")
	_stall_box_world(group, Vector3(0.66, 0.30, 0.56), Vector3(crates.x, height_at(crates.x, crates.z) + 1.07, crates.z), wood)
	for g in 3:
		var orb := Scenery.orb(group, 0.105, Vector3.ZERO, produce_gold if g % 2 == 0 else produce_orange)
		orb.transform = Transform3D(Basis(), Vector3(crates.x - 0.20 + float(g) * 0.20, height_at(crates.x, crates.z) + 1.31, crates.z))
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		orb.add_to_group("market_read")
	print("READ346 market_dressing lane_discs=%d static_sources=%d valance=%d" % [lane_discs, static_pieces, _valance_bases.size()])


func _local_box(xf: Transform3D, size: Vector3, at: Vector3, surface: Material) -> MeshInstance3D:
	var node := Scenery.box(self, size, xf * at, surface)
	node.transform = xf * Transform3D(Basis(), at)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# One group for everything this pass adds to the square, so a probe can hide
	# it and say whether the stand sees it at all.
	node.add_to_group("market_read")
	return node


## 346: a box placed in a stall's local frame, collected under the market's static
## container and tagged market_read.
func _stall_box(parent: Node3D, xf: Transform3D, size: Vector3, at: Vector3, surface: Material) -> MeshInstance3D:
	var node := Scenery.box(parent, size, Vector3.ZERO, surface)
	node.transform = xf * Transform3D(Basis(), at)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group("market_read")
	return node


func _stall_box_world(parent: Node3D, size: Vector3, at: Vector3, surface: Material) -> MeshInstance3D:
	var node := Scenery.box(parent, size, at, surface)
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_to_group("market_read")
	return node


## 334: the open market from the approach. One taller striped canopy gives the
## square a centre above the stall roofs; two side poles, a rope of lanterns and
## swaying strips frame it from the path. Trays of round produce sit on every
## stall lip, and barrels, crates and a second produce pile cluster at the way in.
func _market_focal(cloth_base: Material, cream: Material, warm: Material, wood: Material,
		market_red: Material, market_amber: Material, market_blue: Material,
		produce_orange: Material, produce_gold: Material, produce_green: Material) -> void:
	# Every static piece goes under one container so StaticGeometryBatch folds the
	# focal, trays and produce into one draw per material instead of about 100.
	var group := Node3D.new()
	group.name = "MarketFocal334"
	add_child(group)
	var c := Vector2(6.95, 10.90)
	var g := height_at(c.x, c.y)
	var post_b := 1.15
	var eave := 1.62
	var eave_y := g + 3.58
	var apex := Vector3(c.x, g + 4.95, c.y)
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var fx: float = c.x + corner.x * post_b
		var fz: float = c.y + corner.y * post_b
		var foot_y := height_at(fx, fz)
		var post := Scenery.column(group, 0.085, 3.70, Vector3(fx, foot_y + 1.85, fz), wood, 7)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		post.add_to_group("market_focal")
		var cap := Scenery.orb(group, 0.11, Vector3(fx, foot_y + 3.74, fz), cream)
		cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cap.add_to_group("market_focal")
	var corners: Array[Vector2] = [Vector2(c.x - eave, c.y - eave), Vector2(c.x + eave, c.y - eave), Vector2(c.x + eave, c.y + eave), Vector2(c.x - eave, c.y + eave)]
	var face_mats: Array[Material] = [market_red, market_amber, market_blue, market_red]
	for f in 4:
		var a: Vector2 = corners[f]
		var b: Vector2 = corners[(f + 1) % 4]
		var face_mat: Material = face_mats[f]
		for s in 3:
			var t0 := float(s) / 3.0
			var t1 := float(s + 1) / 3.0
			var e0: Vector2 = a.lerp(b, t0)
			var e1: Vector2 = a.lerp(b, t1)
			var e_mid: Vector2 = (e0 + e1) * 0.5
			var eave_mid := Vector3(e_mid.x, eave_y, e_mid.y)
			var slope: Vector3 = apex - eave_mid
			var dir := slope.normalized()
			var tangent := Vector3(b.x - a.x, 0.0, b.y - a.y).normalized()
			var normal := tangent.cross(dir).normalized()
			if normal.y < 0.0:
				normal = -normal
			var mid := eave_mid + slope * 0.5
			var strip := Scenery.box(group, Vector3(Vector2(e1.x - e0.x, e1.y - e0.y).length() * 1.04, 0.055, slope.length() + 0.04),
				mid, face_mat if s != 1 else cream)
			strip.transform = Transform3D(Basis.looking_at(dir, normal), mid)
			strip.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			strip.add_to_group("market_focal")
	var finial_post := Scenery.column(group, 0.04, 0.55, apex + Vector3(0.0, 0.24, 0.0), wood, 6)
	finial_post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	finial_post.add_to_group("market_focal")
	var finial := Scenery.orb(group, 0.18, apex + Vector3(0.0, 0.58, 0.0), produce_gold)
	finial.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	finial.add_to_group("market_focal")
	var center_glow := Scenery.orb(group, 0.22, Vector3(c.x, g + 3.30, c.y), warm)
	center_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	center_glow.add_to_group("market_focal")
	_hang_lantern(Vector3(c.x, g + 3.42, c.y), 0.40, 0.1)
	for i in corners.size():
		var corner: Vector2 = corners[i]
		var strip_colour: Color = Color("#a8322a") if i % 2 == 0 else Color("#f1e6c8")
		_hang_strip(Vector3(corner.x, eave_y - 0.02, corner.y), Vector3(0.22, 0.62, 0.035), strip_colour, 0.2 + 0.3 * float(i))
	# Two side poles flank the way in, with a swaying strip and a rope of lanterns
	# running back to the canopy eaves.
	var pole_spots: Array[Vector2] = [Vector2(4.20, 12.05), Vector2(9.85, 11.55)]
	var pole_tops: Array[Vector3] = []
	for i in 2:
		var p2: Vector2 = pole_spots[i]
		var pg := height_at(p2.x, p2.y)
		var p := Vector3(p2.x, pg, p2.y)
		var h := 3.25 if i == 0 else 3.08
		var pole := Scenery.column(group, 0.07, h, p + Vector3.UP * h * 0.5, wood, 7)
		pole.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		pole.add_to_group("market_focal")
		var knob := Scenery.orb(group, 0.09, p + Vector3.UP * (h + 0.04), cream)
		knob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		knob.add_to_group("market_focal")
		var strip_colour: Color = Color("#a8322a") if i == 0 else Color("#d99a4e")
		_hang_strip(p + Vector3.UP * (h - 0.12), Vector3(0.26, 0.68, 0.035), strip_colour, 0.5 + 0.4 * float(i))
		pole_tops.append(p + Vector3.UP * (h - 0.05))
	for i in 2:
		var from: Vector3 = pole_tops[i]
		var corner: Vector2 = corners[3] if i == 0 else corners[2]
		var to := Vector3(corner.x, eave_y, corner.y)
		_rope_between(from, to, 0.30, cloth_base, 5, "market_focal", group)
		for t in [0.22, 0.42, 0.62, 0.80]:
			_hang_lantern(_rope_at(from, to, 0.30, float(t)), 0.20, float(t) * 2.0 + float(i))
		_hang_strip(_rope_at(from, to, 0.30, 0.52), Vector3(0.16, 0.36, 0.03), Color("#f1e6c8"), 1.2 + float(i))
	# 346: the stall counters and their goods are dressed with the stalls in
	# `_market_read` so every tray sits on its own counter and no flat apron board
	# hides the goods. Ground goods at the way in stay here: barrel, crate stack
	# with a produce tray.
	_barrel(Vector3(4.50, 0.0, 12.60), wood, group)
	var crate_at := Vector3(9.25, 0.0, 11.95)
	_crate_stack(crate_at, wood, group)
	var tray_y := height_at(crate_at.x, crate_at.z) + 1.055
	var tray := Scenery.column(group, 0.27, 0.12, Vector3(crate_at.x, tray_y, crate_at.z), wood, 12)
	tray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tray.add_to_group("market_read")
	for p in 3:
		var ang := TAU * float(p) / 3.0
		var orb := Scenery.orb(group, 0.135, Vector3(crate_at.x + cos(ang) * 0.11, tray_y + 0.13, crate_at.z + sin(ang) * 0.11), produce_orange if p % 2 == 0 else produce_gold)
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		orb.add_to_group("market_read")
	print("AFF334 focal=%s apex_y=%.2f poles=%s" % [str(apex.round()), apex.y, str(pole_spots)])


func _rope_at(from: Vector3, to: Vector3, sag: float, t: float) -> Vector3:
	var p := from.lerp(to, t)
	p.y -= sin(PI * t) * sag
	return p


func _rope_between(from: Vector3, to: Vector3, sag: float, surface: Material, segments: int, group_name: String, parent: Node3D = null) -> void:
	var host: Node3D = self if parent == null else parent
	for s in segments:
		var t0 := float(s) / float(segments)
		var t1 := float(s + 1) / float(segments)
		var p0 := _rope_at(from, to, sag, t0)
		var p1 := _rope_at(from, to, sag, t1)
		var span := p1 - p0
		var seg := Scenery.box(host, Vector3(0.035, 0.035, span.length()), (p0 + p1) * 0.5, surface)
		seg.transform = Transform3D(Basis.looking_at(span.normalized(), Vector3.UP), (p0 + p1) * 0.5)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not group_name.is_empty():
			seg.add_to_group(group_name)


func _hang_lantern(anchor: Vector3, diameter: float, phase := 0.0) -> void:
	_hang_lantern_data.append({
		"anchor": anchor,
		"scale": Vector3(diameter, diameter * 1.18, diameter),
		"offset": Vector3(0.0, -diameter * 0.62, 0.0),
		"phase": phase,
	})


func _hang_fruit(anchor: Vector3, drop: float, size: float, colour: Color, phase := 0.0) -> void:
	_hang_fruit_data.append({
		"anchor": anchor,
		"scale": Vector3(size, size, size),
		"offset": Vector3(0.0, -drop, 0.0),
		"colour": colour,
		"phase": phase,
	})


func _hang_strip(anchor: Vector3, size: Vector3, colour: Color, phase := 0.0) -> void:
	_hang_strip_data.append({
		"anchor": anchor,
		"scale": size,
		"offset": Vector3(0.0, -size.y * 0.5, 0.0),
		"colour": colour,
		"phase": phase,
	})


func _hang_transform(item: Dictionary, swing: float) -> Transform3D:
	var phase: float = _hang_swing * 1.05 + float(item["phase"])
	var tilt: float = sin(phase) * swing
	var drift: float = sin(phase * 0.73 + 0.8) * swing * 0.45
	var anchor: Vector3 = item["anchor"]
	var scale_v: Vector3 = item["scale"]
	var offset: Vector3 = item["offset"]
	var pivot := Transform3D(Basis(Vector3.RIGHT, tilt) * Basis(Vector3.BACK, drift), anchor)
	return pivot * Transform3D(Basis().scaled(scale_v), offset)


func _sway_hang(node: MultiMeshInstance3D, data: Array[Dictionary], flex: float) -> void:
	if not is_instance_valid(node) or data.is_empty():
		return
	var multi := node.multimesh
	for i in data.size():
		multi.set_instance_transform(i, _hang_transform(data[i], flex))


func _even_pick(items: Array[Dictionary], keep: int) -> Array[Dictionary]:
	var picked: Array[Dictionary] = []
	if items.is_empty() or keep <= 0:
		return picked
	if items.size() <= keep:
		return items.duplicate()
	for k in keep:
		var idx := int(round(float(k) * float(items.size() - 1) / float(keep - 1))) if keep > 1 else 0
		picked.append(items[mini(idx, items.size() - 1)])
	return picked


func _build_market_hang(warm: Material) -> void:
	# 441 look cut: the four booths' full trim hung 54 strips, 17 lanterns and 16
	# fruit bunches over the square. Six strips and four lanterns keep the warm
	# hang; the fruit bunches are gone.
	_hang_lantern_data = _even_pick(_hang_lantern_data, 4)
	_hang_fruit_data = []
	_hang_strip_data = _even_pick(_hang_strip_data, 6)
	var hang_mat := StandardMaterial3D.new()
	hang_mat.vertex_color_use_as_albedo = true
	hang_mat.roughness = 0.86
	hang_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	sphere.radial_segments = 10
	sphere.rings = 5
	if not _hang_lantern_data.is_empty():
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = sphere
		multi.instance_count = _hang_lantern_data.size()
		multi.custom_aabb = AABB(Vector3(-21.0, -4.0, -2.0), Vector3(34.0, 18.0, 24.0))
		_market_lanterns = MultiMeshInstance3D.new()
		_market_lanterns.name = "MarketHangingLanterns"
		_market_lanterns.multimesh = multi
		_market_lanterns.material_override = warm
		_market_lanterns.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_market_lanterns.add_to_group("market_read")
		add_child(_market_lanterns)
		for i in _hang_lantern_data.size():
			multi.set_instance_transform(i, _hang_transform(_hang_lantern_data[i], 0.0))
	if not _hang_fruit_data.is_empty():
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = sphere
		multi.instance_count = _hang_fruit_data.size()
		multi.custom_aabb = AABB(Vector3(-21.0, -4.0, -2.0), Vector3(34.0, 18.0, 24.0))
		var node := MultiMeshInstance3D.new()
		node.name = "MarketHangingFruit"
		node.multimesh = multi
		node.material_override = hang_mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_to_group("market_read")
		add_child(node)
		_market_fruit = node
		for i in _hang_fruit_data.size():
			var item: Dictionary = _hang_fruit_data[i]
			multi.set_instance_transform(i, _hang_transform(item, 0.0))
			multi.set_instance_color(i, item["colour"])
	if not _hang_strip_data.is_empty():
		var box := BoxMesh.new()
		box.size = Vector3.ONE
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.use_colors = true
		multi.mesh = box
		multi.instance_count = _hang_strip_data.size()
		multi.custom_aabb = AABB(Vector3(-21.0, -4.0, -2.0), Vector3(34.0, 18.0, 24.0))
		var node := MultiMeshInstance3D.new()
		node.name = "MarketHangingStrips"
		node.multimesh = multi
		node.material_override = hang_mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		node.add_to_group("market_read")
		add_child(node)
		_market_strips = node
		for i in _hang_strip_data.size():
			var item: Dictionary = _hang_strip_data[i]
			multi.set_instance_transform(i, _hang_transform(item, 0.0))
			multi.set_instance_color(i, item["colour"])
	print("AFF334 hang lanterns=%d fruit=%d strips=%d" % [
		_hang_lantern_data.size(), _hang_fruit_data.size(), _hang_strip_data.size(),
	])


func _build_valance() -> void:
	if _valance_bases.is_empty():
		return
	var tab := BoxMesh.new()
	tab.size = Vector3(0.24, 0.34, 0.03)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = tab
	multi.instance_count = _valance_bases.size()
	for i in _valance_bases.size():
		multi.set_instance_transform(i, _valance_bases[i])
		multi.set_instance_color(i, _valance_colors[i])
	_valance = MultiMeshInstance3D.new()
	_valance.name = "MarketValance"
	_valance.multimesh = multi
	_valance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cloth := StandardMaterial3D.new()
	cloth.vertex_color_use_as_albedo = true
	cloth.roughness = 0.95
	cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
	_valance.material_override = cloth
	_valance.add_to_group("market_read")
	add_child(_valance)
	print("READE228 valance tabs=%d" % multi.instance_count)


## A barrel is a wide column with two iron hoops: the same shapes the rest of the
## Meadow is built from, at the size a child sees beside a counter.
func _barrel(at: Vector3, wood: Material, parent: Node3D = null, group_name: String = "") -> void:
	var host: Node3D = self if parent == null else parent
	var iron := wood
	var ground := height_at(at.x, at.z)
	var body := Scenery.column(host, 0.34, 0.86, Vector3(at.x, ground + 0.43, at.z), wood, 12)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not group_name.is_empty():
		body.add_to_group(group_name)
	for y in [0.20, 0.66]:
		var hoop := Scenery.column(host, 0.355, 0.07, Vector3(at.x, ground + y, at.z), iron, 12)
		hoop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if not group_name.is_empty():
			hoop.add_to_group(group_name)


func _crate_stack(at: Vector3, wood: Material, parent: Node3D = null, group_name: String = "") -> void:
	var host: Node3D = self if parent == null else parent
	var ground := height_at(at.x, at.z)
	var lower := Scenery.box(host, Vector3(0.62, 0.56, 0.58), Vector3(at.x, ground + 0.28, at.z), wood)
	lower.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not group_name.is_empty():
		lower.add_to_group(group_name)
	var upper := Scenery.box(host, Vector3(0.50, 0.44, 0.48), Vector3(at.x + 0.06, ground + 0.78, at.z - 0.04), wood)
	upper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	upper.rotation.y = 0.34
	if not group_name.is_empty():
		upper.add_to_group(group_name)


## A small solid foot for the props beside a counter. They sit off every walked
## line, so this can only stop a child who walks into them, never the way in.
func _add_knee_collider(at: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = "ReadPropCollider"
	body.collision_layer = 1
	body.collision_mask = 0
	_add_box_shape(body, Vector3(radius * 2.0, height, radius * 2.0), Vector3(0.0, height * 0.5, 0.0))
	body.position = at
	add_child(body)


## The bell the square already rings, now a thing the child can see: a brass bell
## on the pennant rope, with a clapper. `ring_bell()` swings it when the existing
## walk-in trigger plays the clip — no new trigger, no new sound.
func _bell_read(wood: Material, brass: Material, cream: Material) -> void:
	# Its own little frame at the square's open corner, so the bell is the thing
	# the eye meets walking in — a bell hung on the pennant rope sat behind the
	# rope's own post from every stand on the path.
	var at := Vector3(5.30, 0.0, 6.20)
	for dz in [-0.95, 0.95]:
		var foot := Vector3(at.x, 0.0, at.z + dz)
		foot.y = height_at(foot.x, foot.z)
		var bell_post := Scenery.column(self, 0.09, 2.94, foot + Vector3(0.0, 1.47, 0.0), wood, 6)
		bell_post.add_to_group("market_read")
		# No collider: this pass adds no new solid anything. 212's rule and this
		# piece's own route both say a prop that stops the walk is a worse fault
		# than a prop a child can pass through.
	var ground := height_at(at.x, at.z)
	var beam := Scenery.box(self, Vector3(0.16, 0.14, 2.10), Vector3(at.x, ground + 2.94, at.z), wood)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.add_to_group("market_read")
	var top := Vector3(at.x, ground + 2.90, at.z)
	_bell = Node3D.new()
	_bell.name = "MarketBell"
	_bell.add_to_group("market_read")
	_bell.position = top
	add_child(_bell)
	var cord := Scenery.column(_bell, 0.025, 0.24, Vector3(0.0, -0.12, 0.0), cream, 5)
	cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var yoke := Scenery.box(_bell, Vector3(0.46, 0.07, 0.07), Vector3(0.0, -0.26, 0.0), brass)
	yoke.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 346: a flared bronze body with a dark rim and a clapper hanging clear below
	# it. The old straight pale cylinder filled the 170-08 foreground as a blank
	# cream slab; from the same stand this reads as a bell at 3 m.
	var bell_mesh := CylinderMesh.new()
	bell_mesh.top_radius = 0.21
	bell_mesh.bottom_radius = 0.40
	bell_mesh.height = 0.56
	bell_mesh.radial_segments = 16
	var body := Scenery.place(_bell, bell_mesh, Vector3(0.0, -0.58, 0.0), brass)
	body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rim := Scenery.column(_bell, 0.42, 0.075, Vector3(0.0, -0.86, 0.0), wood, 16)
	rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cap := Scenery.orb(_bell, 0.16, Vector3(0.0, -0.34, 0.0), brass)
	cap.scale = Vector3(1.0, 0.58, 1.0)
	cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var clapper := Scenery.orb(_bell, 0.10, Vector3(0.0, -0.99, 0.0), wood)
	clapper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	print("READE228 bell=%s" % str(top.round()))


func ring_bell() -> void:
	_bell_swing = 1.0


## The far bank, made the goal from the near bank (built in `_bridge_read`): five
## pale stone slabs step out of the deck, then a gate of two pale stone posts at
## 2.45 m either side of the line, a stone beam with an ochre banner and crest,
## and the warm lantern hung under the beam. The gate adds no collider; only the
## deck body collides, so the 2.15 m path corridor stays open.
## Where the far-bank gate stands. One owner, so the probe that judges the far
## bank and the world that builds it cannot drift apart.
func arch_point() -> Vector3:
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	return PondBridgeFrame.CENTRE - along * (PondBridgeFrame.DECK_HALF + 0.4 + 3.0)


## 337: the authored pond bridge GLB is the visible body (see
## _build_pond_bridge); this keeps only the 334 approach, gate and deck dressing.
func _bridge_read(wood: Material, stone: Material, cream: Material, warm: Material,
		cloth_base: Material, market_red: Material, market_amber: Material) -> void:
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var across := Vector3(along.z, 0.0, -along.x)
	var body := Node3D.new()
	body.name = "PondBridgeRead"
	add_child(body)
	var far_end := PondBridgeFrame.CENTRE - along * (PondBridgeFrame.DECK_HALF + 0.4)
	var yaw := atan2(-across.z, across.x)
	# 347: the near bank gets a readable mouth: two tall timber posts on stone
	# feet, warm lanterns, a sagging rope with seven cloth flags, and a stone
	# threshold across the path. The posts sit outside the 2.15 m walk corridor,
	# so they frame the way without adding a collider or narrowing the path.
	var threshold := Node3D.new()
	threshold.name = "BridgeThreshold347"
	body.add_child(threshold)
	var near_at := PondBridgeFrame.CENTRE + along * 6.95
	var near_ground := height_at(near_at.x, near_at.z)
	var rope_a := Vector3.ZERO
	var rope_b := Vector3.ZERO
	for side in [-1.0, 1.0]:
		var foot: Vector3 = near_at + across * (2.45 * side)
		foot.y = height_at(foot.x, foot.z)
		var base := Scenery.column(threshold, 0.18, 0.42, foot + Vector3.UP * 0.21, stone, 8)
		base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		base.add_to_group("bridge_threshold")
		# 627b: the stone foot the child can see (radius 0.18, height 0.42) is
		# the play collider for this near-bank post; the timber post above it
		# (radius 0.105) stays inside that footprint.
		_add_foot_collider_627b(threshold, "ThresholdPostFoot" + ("L" if side < 0.0 else "R"), foot + Vector3(0.0, 0.21, 0.0), 0.18, 0.42)
		var post := Scenery.column(threshold, 0.105, 3.30, foot + Vector3.UP * 1.65, wood, 7)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		post.add_to_group("bridge_threshold")
		var lamp := Scenery.orb(threshold, 0.27, foot + Vector3.UP * 3.38, warm)
		lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		lamp.add_to_group("bridge_threshold")
		var cap := Scenery.column(threshold, 0.12, 0.09, foot + Vector3.UP * 3.62, wood, 6)
		cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cap.add_to_group("bridge_threshold")
		var top := foot + Vector3.UP * 3.18
		if side < 0.0:
			rope_a = top
		else:
			rope_b = top
	var slab_at := Vector3(near_at.x, near_ground + 0.04, near_at.z)
	var threshold_slab := Scenery.box(threshold, Vector3(4.60, 0.08, 0.55), slab_at, stone)
	threshold_slab.transform = Transform3D(Basis(Vector3.UP, yaw), slab_at)
	threshold_slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	threshold_slab.add_to_group("bridge_threshold")
	_rope_between(rope_a, rope_b, 0.24, cloth_base, 6, "bridge_threshold", threshold)
	var flag_colours := [market_red, cream, market_amber]
	for i in 7:
		var t := float(i + 1) / 8.0
		var at := _rope_at(rope_a, rope_b, 0.24, t) + Vector3.DOWN * 0.17
		var flag := Scenery.box(threshold, Vector3(0.22, 0.30, 0.03), at, flag_colours[i % 3])
		flag.transform = Transform3D(Basis(Vector3.UP, yaw), at)
		flag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flag.add_to_group("bridge_threshold")
	for i in 5:
		var at := far_end - along * (0.80 + 0.74 * float(i))
		var slab := Scenery.column(body, 0.48, 0.03, Vector3(at.x, height_at(at.x, at.z) + 0.02, at.z), stone, 10)
		slab.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		slab.rotation.y = 0.3 * float(i)
	# As close to the deck as the ramp allows (the ramp ends 6.45 m out), because
	# at 18 m a gate has to be big to be a gate.
	var arch := far_end - along * 2.6
	var ground := height_at(arch.x, arch.z)
	# 347: the far gate is taller and wider, so its crest, flags and orb clear
	# the foreground vines from the middle of the span. The posts stay outside
	# the 2.15 m walk corridor. 621: the half-spacing is 2.65 m (was 2.45 m), so
	# the right post and its head lamp sit clear of the Letterleaf Grove name
	# plate in the 170-09 bridge-deck view. No collider is added or moved (the
	# far gate adds no collider; only the deck body collides).
	var post_height := 4.35
	for side in [-1.0, 1.0]:
		var foot: Vector3 = arch + across * (2.65 * side)
		foot.y = height_at(foot.x, foot.z)
		# 627b: the stone base the child can see (radius 0.40, height 0.40) is
		# the play collider for this far-gate post; the post above it (radius
		# 0.22) stays inside that footprint. The 2.15 m walk corridor is clear.
		_add_foot_collider_627b(body, "GatePostFoot" + ("L" if side < 0.0 else "R"), foot + Vector3(0.0, 0.20, 0.0), 0.40, 0.40)
		# Pale stone, not timber: dark posts vanished into the dark hedge behind
		# them, and a gate the far bank does not show is not a gate.
		var post := Scenery.column(body, 0.22, post_height, foot + Vector3(0.0, post_height * 0.5, 0.0), stone, 9)
		post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		post.add_to_group("bridge_arch")
		var base := Scenery.column(body, 0.40, 0.40, foot + Vector3(0.0, 0.20, 0.0), stone, 9)
		base.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		base.add_to_group("bridge_arch")
		# A warm lamp on each post's head: two points of light make a gateway
		# where one makes a lamp.
		var head := Scenery.orb(body, 0.34, foot + Vector3(0.0, post_height, 0.0), warm)
		head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		head.add_to_group("bridge_arch")

	# 621: the crossbeam and the banner under it drop 0.55 m (beam centre
	# ground + 3.70, was 4.25), so in the 170-09 bridge-deck view the beam sits
	# below the "Grove" line of the name plate instead of across it. The
	# opening is still 3.7 m over the gate ground, well clear of a child.
	var beam_at := Vector3(arch.x, ground + 3.70, arch.z)
	var beam := Scenery.box(body, Vector3(6.20, 0.34, 0.34), beam_at, stone)
	beam.name = "BridgeGateBeam"
	beam.transform = Transform3D(Basis(Vector3.UP, yaw), beam_at)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	beam.add_to_group("bridge_arch")
	# 334: a bright ochre cloth banner with a cream band, and a tall crest above
	# the lintel, so the far end is a landmark from the near bank even when the
	# low foreground vines sit beside the view. 347 raised and widened it.
	var banner_at := Vector3(arch.x, ground + 3.00, arch.z)
	var banner := Scenery.box(body, Vector3(4.40, 1.15, 0.08), banner_at, market_amber)
	banner.transform = Transform3D(Basis(Vector3.UP, yaw), banner_at)
	banner.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	banner.add_to_group("bridge_arch")
	var band := Scenery.box(body, Vector3(4.20, 0.20, 0.095), banner_at, cream)
	band.transform = Transform3D(Basis(Vector3.UP, yaw), banner_at)
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	band.add_to_group("bridge_arch")
	# 621: the crest (mast, crossbar, orb, halo, finial, two flags, two
	# streamers) moved from the middle of the gate onto the right post head
	# (across +2.65 m, base ground + 4.70 m, on top of the post lamp orb). In
	# the 170-09 view the old central mast and streamers crossed the first
	# line of the Letterleaf Grove plate; on the right post the crest rises
	# beside the plate and its streamers end above the plate's top edge.
	# 623b: the mast rises 4.60 m more (2.55 -> 7.15 m) so the crest bar, flags,
	# orb+halo and streamers leave the Cove plate rows in the 170-06 boot view
	# (the streamer tips end above row 360). Its base stays on the right post
	# head (ground + 4.70 m, on the post lamp orb).
	var mast_at := Vector3(arch.x, ground + 4.70, arch.z) + across * 2.65
	var mast := Scenery.column(body, 0.075, 7.15, mast_at + Vector3(0.0, 3.575, 0.0), wood, 7)
	mast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mast.add_to_group("bridge_arch")
	var crest_bar_at := mast_at + Vector3(0.0, 7.10, 0.0)
	var crest_bar := Scenery.box(body, Vector3(2.20, 0.12, 0.12), crest_bar_at, wood)
	crest_bar.transform = Transform3D(Basis(Vector3.UP, yaw), crest_bar_at)
	crest_bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crest_bar.add_to_group("bridge_arch")
	for side in [-1.0, 1.0]:
		var flag_at: Vector3 = mast_at + Vector3(0.0, 6.65, 0.0) + across * (0.62 * side)
		var flag := Scenery.box(body, Vector3(0.66, 0.90, 0.05), flag_at, market_amber if side < 0.0 else market_red)
		flag.transform = Transform3D(Basis(Vector3.UP, yaw), flag_at)
		flag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flag.add_to_group("bridge_arch")
		# Long streamers hang below the flags, so the crest reads as cloth from
		# the middle of the span, not as two small boards.
		var streamer_at: Vector3 = mast_at + Vector3(0.0, 5.95, 0.0) + across * (0.98 * side)
		var streamer := Scenery.box(body, Vector3(0.18, 1.10, 0.04), streamer_at, market_red if side < 0.0 else market_amber)
		streamer.transform = Transform3D(Basis(Vector3.UP, yaw), streamer_at)
		streamer.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		streamer.add_to_group("bridge_arch")
	var crest_top := mast_at + Vector3(0.0, 7.55, 0.0)
	var crest_orb := Scenery.orb(body, 0.24, crest_top, warm)
	crest_orb.name = "BridgeCrestOrb"
	crest_orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	crest_orb.add_to_group("bridge_arch")
	crest_orb.add_to_group("bridge_crest")
	var halo := Scenery.ring(body, 0.55, 0.06, crest_top, warm)
	halo.transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, PI * 0.5), crest_top)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.add_to_group("bridge_arch")
	halo.add_to_group("bridge_crest")
	var finial := Scenery.column(body, 0.035, 0.55, crest_top + Vector3.UP * 0.55, warm, 6)
	finial.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	finial.add_to_group("bridge_arch")
	finial.add_to_group("bridge_crest")
	var tail_l := Vector3(arch.x, ground + 2.58, arch.z) + across * 1.58
	var tail_r := Vector3(arch.x, ground + 2.58, arch.z) - across * 1.58
	_hang_strip(tail_l, Vector3(0.26, 0.52, 0.035), Color("#a8322a"), 0.3)
	_hang_strip(tail_r, Vector3(0.26, 0.52, 0.035), Color("#f1e6c8"), 0.9)
	# The lantern under the arch. Its own pivot so it can drift without the rope
	# leaving the beam.
	_bridge_lantern = Node3D.new()
	_bridge_lantern.name = "BridgeArchLantern"
	# 621: the lantern drops 0.55 m with the beam, and its cord is lengthened
	# (0.30 -> 0.95 m) so it still reaches the lowered beam.
	_bridge_lantern.position = Vector3(arch.x, ground + 2.90, arch.z)
	add_child(_bridge_lantern)
	var cord := Scenery.column(_bridge_lantern, 0.022, 0.95, Vector3(0.0, 0.175, 0.0), cream, 5)
	cord.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cap := Scenery.orb(_bridge_lantern, 0.15, Vector3(0.0, -0.32, 0.0), warm)
	cap.scale = Vector3(1.0, 0.6, 1.0)
	cap.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var globe := Scenery.orb(_bridge_lantern, 0.44, Vector3(0.0, -0.68, 0.0), warm)
	globe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	globe.add_to_group("bridge_arch")
	# One warm light, so the ground under the arch is the bright end of the
	# crossing. 191 measured a second omni on this bank at about a millisecond and
	# removed it; this one is the piece's own cost and is measured at the stands.
	var lamp := OmniLight3D.new()
	lamp.name = "BridgeArchLight"
	lamp.light_color = Color("#ffcf8a")
	lamp.light_energy = 1.45
	lamp.omni_range = 8.0
	lamp.shadow_enabled = false
	lamp.position = Vector3(arch.x, ground + 2.00, arch.z)
	add_child(lamp)
	lamp.add_to_group("bridge_arch")
	# Warm ground under the gate. Emissive, not a second light: the far bank has to
	# show as a lit place from 20 m across the water, and a flat patch of warm
	# ground does that at no lighting cost.
	var pool := Scenery.column(body, 2.70, 0.02, Vector3(arch.x, ground + 0.05, arch.z), warm, 14)
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pool.add_to_group("bridge_arch")
	# The post's head on the far bank is the other warm point in that direction.
	var head := Vector3(BRIDGE_LAMP.x, height_at(BRIDGE_LAMP.x, BRIDGE_LAMP.z) + 3.12, BRIDGE_LAMP.z)
	var crown := Scenery.ring(body, 0.52, 0.04, head + Vector3(0.0, -0.02, 0.0), warm)
	crown.rotation.x = PI * 0.5
	crown.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# 334: a deck that points across. Five red chevrons lie on the humped deck's
	# centre line (following the 0.16 m crown so they sit on the stone, not in it),
	# each pointing at the far gate. Visual only, on top of the flat collider.
	for i in 5:
		var reach := -2.8 + 1.4 * float(i)
		var mark: Vector3 = PondBridgeFrame.CENTRE + along * reach
		var hump: float = 0.16 * cos(clampf(reach / 4.2, -1.0, 1.0) * PI * 0.5)
		var mark_y := PondBridgeFrame.DECK_TOP + hump + 0.018
		var tip := Vector3(mark.x, mark_y, mark.z) - along * 0.20
		for side: float in [-1.0, 1.0]:
			var tail: Vector3 = Vector3(mark.x, mark_y, mark.z) + along * 0.20 + across * (0.22 * side)
			var span: Vector3 = tip - tail
			var mid: Vector3 = (tip + tail) * 0.5
			var arm := Scenery.box(body, Vector3(0.10, 0.03, span.length() + 0.02), mid, market_red)
			arm.transform = Transform3D(Basis.looking_at(span.normalized(), Vector3.UP), mid)
			arm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			arm.add_to_group("bridge_arch")
			arm.add_to_group("deck_chevron")
	# 334: low posts and a rope along both bank shoulders, so the crossing reads
	# before the deck starts. 349 removed the old 334 tall entry posts: they
	# stood 0.1 m beside the 347 threshold posts and made the mouth read as two
	# pairs; the 347 pair is now the one tall lit post each side.
	for side in [-1.0, 1.0]:
		var low_a: Vector3 = PondBridgeFrame.CENTRE + along * 6.75 + across * (1.98 * side)
		var low_b: Vector3 = PondBridgeFrame.CENTRE + along * 8.45 + across * (1.98 * side)
		var pa := Vector3(low_a.x, height_at(low_a.x, low_a.z), low_a.z)
		var pb := Vector3(low_b.x, height_at(low_b.x, low_b.z), low_b.z)
		for pp in [pa, pb]:
			var low_post := Scenery.column(body, 0.065, 0.82, pp + Vector3.UP * 0.41, wood, 6)
			low_post.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			low_post.add_to_group("bridge_arch")
		_rope_between(pa + Vector3.UP * 0.76, pb + Vector3.UP * 0.76, 0.14, cloth_base, 4, "bridge_arch", body)
	print("READE228 arch=%s far_end=%s ground=%.2f lantern=%s" % [
		str(arch.round()), str(far_end.round()), ground, str(Vector3(arch.x, ground + 2.22, arch.z).round()),
	])


func _process(delta: float) -> void:
	_pennant_swing += delta
	# 228: the bell swings down from its ring instead of stopping dead, and the
	# lantern over the bridge's far end drifts in the same air as the pennants.
	_bell_swing = maxf(0.0, _bell_swing - delta * 0.42)
	if is_instance_valid(_bell):
		_bell.rotation.z = sin(_bell_swing * 11.0) * 0.34 * _bell_swing
	_bridge_swing += delta
	if is_instance_valid(_bridge_lantern):
		_bridge_lantern.rotation.x = sin(_bridge_swing * 1.05) * 0.055
		_bridge_lantern.rotation.z = sin(_bridge_swing * 0.77 + 1.1) * 0.035
	_hang_swing += delta
	_hang_tick += 1
	if _hang_tick % 2 == 0:
		_sway_hang(_market_lanterns, _hang_lantern_data, 0.10)
		_sway_hang(_market_fruit, _hang_fruit_data, 0.14)
		_sway_hang(_market_strips, _hang_strip_data, 0.20)
	if is_instance_valid(_pennants) and not _pennant_bases.is_empty():
		# The same slow air the lantern halos drift in: a small per-flag lag so the
		# line ripples instead of turning as one board.
		var multi := _pennants.multimesh
		for i in _pennant_bases.size():
			var phase := _pennant_swing * 1.15 + float(i) * 0.55
			var tilt := sin(phase) * 0.22
			var drift := sin(phase * 0.7) * 0.05
			var base: Transform3D = _pennant_bases[i]
			base.basis = Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.BACK, tilt) * Basis(Vector3.RIGHT, drift)
			multi.set_instance_transform(i, base)



func _build_village_stalls() -> void:
	for i in VillageStalls.STALLS.size():
		var spec: Dictionary = VillageStalls.STALLS[i]
		var scene: PackedScene = VillageStalls.SPECIAL_SCENE if spec["special"] else VillageStalls.STALL_SCENE
		var stall := scene.instantiate() as Node3D
		stall.name = "VillageStall%d" % i
		var at: Vector2 = spec["at"]
		stall.position = Vector3(at.x, height_at(at.x, at.y), at.y)
		stall.rotation.y = float(spec["yaw"])
		stall.scale = Vector3.ONE * float(spec["scale"])
		_tint_cloth(stall, spec["cloth"])
		stall.add_to_group("village_stall")
		stall.set_meta("special", bool(spec["special"]))
		stall.set_meta("lit", bool(spec["lit"]))
		stall.set_meta("cloth", spec["cloth"])
		add_child(stall)
		# Real colliders on the solid parts: the counter at chest height, the back
		# shelves and every post. The roof is above the child's head, so it gets no
		# shape. The market ground was moved clear of every walked line first; the
		# probe proves both the shapes and the clearance.
		_add_stall_collider(stall, spec)
		_build_stall_goods(stall, i)
		if spec["lit"]:
			var lamp := OmniLight3D.new()
			lamp.name = "StallLamp"
			lamp.light_color = Color("#ffcf8a")
			lamp.light_energy = 1.0
			lamp.omni_range = 5.0
			lamp.position = Vector3(0.0, 2.70 * float(spec["scale"]), 0.0)
			stall.add_child(lamp)
	_market_bunting()
	for spec: Dictionary in VillageStalls.PROPS:
		var kind: String = spec["kind"]
		var scene: PackedScene = VillageStalls.PROP_SCENES[kind]
		var prop := scene.instantiate() as Node3D
		var at: Vector2 = spec["at"]
		prop.name = "VillageProp_%s_%d_%d" % [kind, int(at.x * 10), int(at.y * 10)]
		prop.position = Vector3(at.x, height_at(at.x, at.y), at.y)
		prop.rotation.y = float(spec["yaw"])
		prop.scale = Vector3.ONE * float(spec["scale"])
		prop.add_to_group("village_prop")
		prop.set_meta("kind", kind)
		add_child(prop)
		_add_prop_collider(prop)


## 316: the way into the market, told as a hanging thing. From the approach the
## square read as three stalls standing in grass — awnings, cloth and goods, but
## nothing that joined them into one place at the height a child looks. One line
## of small cloth flags across the way in does that, in the cloth colours the
## stalls already wear, and it costs two posts and twelve flags. The posts are
## 2.95 m tall, the cord runs at 2.90 m at each post and sags to 2.60 m at the
## middle, and the lowest flag edge is about 2.28 m up, so no child walks into it
## and no collider is needed. 318: the flags face the path — 316 turned each one
## a quarter turn, which put its 0.24 m width along the cord's normal and left
## the child looking at its 0.02 m edge.
func _market_bunting() -> void:
	var wood := Scenery.material(Color("#8a6a45"))
	var posts := [Vector2(4.20, 1.30), Vector2(8.90, 1.30)]
	var tops: Array[float] = []
	for spot: Vector2 in posts:
		var foot := height_at(spot.x, spot.y)
		Scenery.column(self, 0.075, 2.95, Vector3(spot.x, foot + 1.47, spot.y), wood, 7)
		tops.append(foot + 2.94)
	var cloths := [
		Scenery.material(Color("#a8322a")),
		Scenery.material(Color("#c98a1e")),
		Scenery.material(Color("#3a3f8f")),
	]
	var from: Vector2 = posts[0]
	var to: Vector2 = posts[1]
	# The cord: four short boxes following the sag, so the cloth hangs from a line
	# and not from air. 316 ran one straight box at 2.90 m while the flag tops
	# sagged 0.30 m below it at the middle.
	for s in 5:
		var t0 := float(s) / 5.0
		var t1 := float(s + 1) / 5.0
		var x0 := lerpf(from.x, to.x, t0)
		var x1 := lerpf(from.x, to.x, t1)
		var z0 := lerpf(from.y, to.y, t0)
		var z1 := lerpf(from.y, to.y, t1)
		var y0 := height_at(x0, z0) + 2.90 - sin(PI * t0) * 0.30
		var y1 := height_at(x1, z1) + 2.90 - sin(PI * t1) * 0.30
		var run := Vector2(x1 - x0, z1 - z0).length()
		var drop := y1 - y0
		var seg := Scenery.box(self, Vector3(sqrt(run * run + drop * drop), 0.025, 0.025),
			Vector3((x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5), wood)
		seg.name = "MarketCord%d" % s
		seg.rotation.y = atan2(-(z1 - z0), x1 - x0)
		seg.rotation.z = atan2(drop, run)
		seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 12:
		var t := float(i + 1) / 13.0
		var x := lerpf(from.x, to.x, t)
		var z := lerpf(from.y, to.y, t)
		var sag := sin(PI * t) * 0.30
		var top := height_at(x, z) + 2.90 - sag
		var flag := Scenery.box(self, Vector3(0.24, 0.30, 0.02), Vector3(x, top - 0.17, z), cloths[i % 3])
		# 318: no turn. The cord runs along x, so an unrotated 0.24 x 0.30 box
		# shows its face to the path (along z) and hangs its width along the cord.
		flag.name = "MarketFlag%d" % i
		flag.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The goods on each counter: ten big shapes, one trade per stall, in colours
## that are warmer or cooler than the timber and strong enough to survive the
## awning's shade. The stall probe's rays name them by material, so a still can
## say whether the goods read at 8 m. Shapes are 0.3-0.55 m, the size a child
## sees from the path; no shape adds collision.
func _build_ground_relief() -> void:
	# The near ground read as one flat bright sheet (look pass 138): the eye
	# landed on the floor, not on the Star Tree. Flat patches of a darker green,
	# clumps and stones break the sheet, and a darker band closes the ground at
	# the tree line, so the floor falls away instead of glowing.
	var mid := Scenery.material(Color("#c2d47f"), 0.35)
	var deep := Scenery.material(Color("#9dbb62"), 0.4)
	var stone := Scenery.material(Color("#b0a894"), 0.6)
	var tuft := Scenery.material(Color("#87b451"), 0.35)
	# 490: fewer flat discs, tufts and pebbles near the arrival lane; the sheet
	# reads calm instead of scattered.
	var patches := [
		Vector3(-6.5, 0.0, 26.0), Vector3(3.0, 0.0, 22.0), Vector3(-1.0, 0.0, 18.5),
	]
	for spot: Vector3 in patches:
		var disc := Scenery.column(self, 0.9 + 0.25 * fmod(absf(spot.x), 3.0), 0.02, Vector3(spot.x, height_at(spot.x, spot.z) + 0.012, spot.z), mid if int(spot.x) % 2 == 0 else deep, 12)
		disc.scale = Vector3(1.0, 1.0, 0.8)
	# A darker band where the ground meets the trees north of the village.
	for i in 4:
		var x := -9.0 + i * 4.2
		var z := 33.5 + 0.6 * sin(i * 1.7)
		Scenery.column(self, 1.25, 0.02, Vector3(x, height_at(x, z) + 0.01, z), deep, 12)
	for i in 4:
		var x := -7.0 + i * 3.6
		var z := 27.0 - 0.8 * fmod(i * 1.3, 2.0)
		var clump := Scenery.column(self, 0.05, 0.26 + 0.05 * (i % 3), Vector3(x, height_at(x, z) + 0.12, z), tuft, 5)
		clump.rotation.z = 0.12 * (i % 3 - 1)
	for i in 2:
		var x := -4.5 + i * 5.0
		var z := 25.5 + 0.7 * i
		var pebble := Scenery.orb(self, 0.13 + 0.04 * i, Vector3(x, height_at(x, z) + 0.05, z), stone)
		pebble.scale = Vector3(1.2, 0.55, 1.0)


func _build_stall_goods(stall: Node3D, index: int) -> void:
	var root := Node3D.new()
	root.name = "Goods"
	stall.add_child(root)
	match index:
		0:
			# A fruit pile: round, bright, six deep.
			var fruit := [Color("#e2571f"), Color("#f0a11c"), Color("#cf3b2a")]
			for i in 6:
				var orb := Scenery.orb(root, 0.19 + 0.02 * (i % 3), Vector3(-0.72 + i * 0.28, 1.18, 0.60 + 0.06 * (i % 2)), _goods_material(fruit[i % 3], "goods_fruit"))
				orb.scale = Vector3(1.0, 0.9, 1.0)
		1:
			# Folded cloth, then a bolt hanging over the front edge.
			var cloth := [Color("#e8d9b8"), Color("#b8452f"), Color("#2f6f8f")]
			for i in 3:
				Scenery.box(root, Vector3(0.62, 0.17, 0.5), Vector3(-0.28 + i * 0.05, 1.03 + i * 0.17, 0.52), _goods_material(cloth[i], "goods_cloth"))
			Scenery.box(root, Vector3(0.44, 1.10, 0.05), Vector3(0.62, 0.56, 0.99), _goods_material(Color("#b8452f"), "goods_cloth"))
		2:
			# Pottery for the special pavilion. The counter's front lip hid the jars
			# (look pass 138), so they stand on a raised board and three different
			# heights carry the shapes above the lip: one tall blue, one round cream,
			# one squat copper.
			Scenery.box(root, Vector3(1.70, 0.10, 0.62), Vector3(0.0, 1.28, 0.62), _goods_material(Color("#8a6338"), "goods_board"))
			Scenery.column(root, 0.21, 0.74, Vector3(-0.52, 1.70, 0.60), _goods_material(Color("#4d7ea8"), "goods_pottery"), 10)
			var cream_jar := Scenery.orb(root, 0.26, Vector3(0.02, 1.62, 0.64), _goods_material(Color("#f2e6cf"), "goods_pottery"))
			cream_jar.scale = Vector3(1.0, 1.15, 1.0)
			Scenery.column(root, 0.17, 0.44, Vector3(0.55, 1.56, 0.60), _goods_material(Color("#c47a3a"), "goods_pottery"), 10)
			Scenery.orb(root, 0.20, Vector3(0.55, 1.80, 0.60), _goods_material(Color("#f2e6cf"), "goods_pottery"))
			# The pavilion's counter runs all the way round, and the 8 m still looks
			# at its back, so the back gets its own jars.
			Scenery.column(root, 0.20, 0.50, Vector3(-0.40, 1.20, -0.62), _goods_material(Color("#f2e6cf"), "goods_pottery"), 10)
			Scenery.column(root, 0.16, 0.38, Vector3(0.10, 1.14, -0.60), _goods_material(Color("#4d7ea8"), "goods_pottery"), 10)
			Scenery.column(root, 0.18, 0.44, Vector3(0.56, 1.17, -0.64), _goods_material(Color("#d9a05b"), "goods_pottery"), 10)
		_:
			# Roots and greens: squat, earthy, five in a row.
			var roots := [Color("#c98a1e"), Color("#8f5a2a"), Color("#7c8f3a")]
			for i in 5:
				var orb := Scenery.orb(root, 0.21, Vector3(-0.66 + i * 0.33, 1.12, 0.58), _goods_material(roots[i % 3], "goods_roots"))
				orb.scale = Vector3(1.0, 0.62, 1.0)


func _goods_material(color: Color, name: String) -> Material:
	var mat := Scenery.material(color, 0.35)
	mat.resource_name = name
	return mat


## Solid shapes that match the stall's real mesh footprint. Sizes are the
## authored metres scaled by the owner's scale, so a bigger stall gets a bigger
## counter. The counter is one box a child can put a hand on; the posts are thin
## so the child can step between the counter and the back shelves.
func _add_stall_collider(stall: Node3D, spec: Dictionary) -> void:
	var body := StaticBody3D.new()
	body.name = "StallCollider"
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group("village_stall_collider")
	var s := float(spec["scale"])
	if bool(spec["special"]):
		# Hex counter ring: a cylinder is the honest plan shape here.
		_add_box_shape(body, Vector3(2.10 * s, 0.95, 1.90 * s), Vector3(0.0, 0.475, 0.0))
		for i in range(6):
			var angle := TAU * i / 6.0 + PI / 6.0
			_add_box_shape(body, Vector3(0.18, 2.42 * s, 0.18),
				Vector3(cos(angle) * 1.42 * s, 1.21 * s, sin(angle) * 1.42 * s))
	else:
		_add_box_shape(body, Vector3(2.30 * s, 0.95, 0.82), Vector3(0.0, 0.475, 0.60))
		_add_box_shape(body, Vector3(2.10 * s, 1.86 * s, 0.46),
			Vector3(0.0, 0.93 * s, -0.78 * s))
		for sx: float in [-1.0, 1.0]:
			_add_box_shape(body, Vector3(0.16, 1.94 * s, 0.16),
				Vector3(sx * 1.06 * s, 0.97 * s, 0.98 * s))
			_add_box_shape(body, Vector3(0.16, 2.70 * s, 0.16),
				Vector3(sx * 1.06 * s, 1.35 * s, -0.98 * s))
	stall.add_child(body)


func _add_box_shape(body: StaticBody3D, size: Vector3, at: Vector3) -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position = at
	body.add_child(shape)


## A prop's own mesh box, capped to its height: a crate is a knee-high block, a
## pot a low cylinder. Nothing wider than the child's body stays walk-through.
func _add_prop_collider(prop: Node3D) -> void:
	var box := AABB()
	var first := true
	for node in prop.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null:
			continue
		var local := item.transform * item.get_aabb()
		box = local if first else box.merge(local)
		first = false
	if first:
		return
	var body := StaticBody3D.new()
	body.name = "PropCollider"
	body.collision_layer = 1
	body.collision_mask = 0
	body.add_to_group("village_prop_collider")
	var height := minf(maxf(box.size.y, 0.25), 0.70)
	_add_box_shape(body, Vector3(box.size.x, height, box.size.z),
		Vector3(box.get_center().x, height * 0.5, box.get_center().z))
	prop.add_child(body)


func _tint_cloth(root: Node3D, colour: Color) -> void:
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.mesh == null:
			continue
		for s in item.mesh.get_surface_count():
			var mat := item.mesh.surface_get_material(s)
			if mat == null or not String(mat.resource_name).contains(VillageStalls.CLOTH_SURFACE):
				continue
			var cloth := StandardMaterial3D.new()
			# The lining under the sheet is the same cloth in shadow: it gives the
			# awning a dark underside instead of a flat board.
			var name := String(mat.resource_name)
			var under := name.contains("Under")
			var alt := name.contains("Alt")
			# The alt stripe is a deeper shade of the same cloth, never a paler
			# one: lightening it washed the awning out to cream at 8 m.
			cloth.albedo_color = colour.darkened(0.12) if alt else (colour.darkened(0.46) if under else colour)
			cloth.roughness = 0.99 if under else 0.97
			cloth.metallic = 0.0
			cloth.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
			# Cloth has no back face: from the path a single-sided awning panel
			# vanished and the pale timber showed through instead.
			cloth.cull_mode = BaseMaterial3D.CULL_DISABLED
			item.set_surface_override_material(s, cloth)


func _build_pond_bridge() -> void:
	var bridge := POND_BRIDGE.instantiate() as Node3D
	bridge.name = "PondBridge"
	# On the walking line: path 4 crosses the pond corner from (-11, 10) toward
	# (-15, 5), so the bridge spans that crossing and a child walks over it.
	bridge.position = PondBridgeFrame.CENTRE
	bridge.rotation.y = PondBridgeFrame.YAW
	add_child(bridge)
	# 337: the authored GLB is the visible bridge body. The builder exported its
	# boxes with height and depth swapped until 337; with that fixed, the imported
	# mesh (identity node transform in the GLB) sits in this frame on the unchanged
	# collider. Keep the body in bridge_arch so group-based probes can hide it.
	for node in bridge.find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh != null:
			mesh.add_to_group("bridge_arch")
	# The deck collider is the same footprint the planks used, narrowed to the
	# authored deck so a child is not stopped by air beside the parapet.
	var deck := StaticBody3D.new()
	deck.name = "PondBridgeDeck"
	deck.collision_layer = 1
	deck.collision_mask = 0
	var deck_shape := CollisionShape3D.new()
	var deck_box := BoxShape3D.new()
	# Narrowed to the authored deck: 3.36 m between the parapets, and its top
	# sits at the deck ends so the crown is a small step, not a float.
	deck_box.size = Vector3(8.2, 0.18, 3.36)
	deck_shape.shape = deck_box
	# The body carries the transform and the shape sits at local zero: rotating
	# the body must not swing a world-space shape offset round the origin.
	deck_shape.position = Vector3.ZERO
	deck.position = PondBridgeFrame.CENTRE + Vector3(0, -0.08, 0)
	deck.rotation.y = PondBridgeFrame.YAW
	deck.add_child(deck_shape)
	# The child cannot climb vertical treads (CharacterBody3D has no step-up), so
	# the approach is a ramped abutment a side: a slab from the bank up to the
	# deck, in the deck body's frame so it turns with the bridge.
	for sx in [-1.0, 1.0]:
		var ramp := CollisionShape3D.new()
		var ramp_box := BoxShape3D.new()
		ramp_box.size = Vector3(2.45, 0.20, 3.30)
		ramp.shape = ramp_box
		ramp.position = Vector3(sx * 5.30, -0.18, 0)
		ramp.rotation.z = -sx * atan2(0.42, 2.25)
		deck.add_child(ramp)
	add_child(deck)
	for i in 18:
		var angle := TAU * i / 18.0
		if absf(sin(angle)) < 0.20:
			continue
		var at := Vector3(-16.0 + cos(angle) * 7.4, 0, 8.0 + sin(angle) * 5.9)
		# Two bank rocks sat in the sight line from the path; the crossing keeps
		# its own stones, so these two step aside with the corridor.
		if at.x > -12.0 and at.z > 8.0 and at.z < 12.5:
			continue
		var stone := _add_scene("res://assets/nature/Rock_1.glb", at, 0.55 + (i % 3) * 0.12, angle)
		if stone:
			_add_rock_collision(stone, 0.42)
	var rim_spots: Array[Vector3] = []
	for i in 28:
		var angle := TAU * i / 28.0
		var at := Vector3(-16.0 + cos(angle) * 7.4, WATER_LEVEL + 0.45, 8.0 + sin(angle) * 5.9)
		# Keep the rim clear along the bridge corridor in the bridge's own frame:
		# the invisible rim posts were a wall across both approaches.
		var along := PondBridgeFrame.along_of(at)
		var across := absf(PondBridgeFrame.across_of(at))
		if absf(along) < 6.5 and across < 3.0:
			continue
		rim_spots.append(at)
		var rim := StaticBody3D.new()
		rim.name = "PondRim%d" % i
		rim.collision_layer = 1
		rim.collision_mask = 0
		var rim_shape := CollisionShape3D.new()
		var rim_cylinder := CylinderShape3D.new()
		rim_cylinder.radius = 0.52
		rim_cylinder.height = 1.1
		rim_shape.shape = rim_cylinder
		rim.add_child(rim_shape)
		rim.position = at
		add_child(rim)
	_build_pond_rim_stones(rim_spots)
	# 508: the pond edge at the bridge. The rim posts used to be skipped for the
	# whole 6 m bridge corridor, which left the pond open beside both ramp ends:
	# a child stepped in there, then the rim posts inside stopped forward while
	# strafe still moved. Three short seal boxes close the rim on each side of
	# the bridge, and two rail boxes along the deck give the visible parapets a
	# collider so the child cannot step off the deck into the water either.
	var edge := StaticBody3D.new()
	edge.name = "PondEdgeGuard"
	edge.collision_layer = 1
	edge.collision_mask = 0
	edge.position = PondBridgeFrame.CENTRE
	edge.rotation.y = PondBridgeFrame.YAW
	for spec: Array in [
		[Vector3(8.2, 0.90, 0.12), Vector3(0.0, 0.50, 1.74)],
		[Vector3(8.2, 0.90, 0.12), Vector3(0.0, 0.50, -1.74)],
		[Vector3(1.20, 1.55, 2.00), Vector3(3.85, 0.34, 2.30)],
		[Vector3(1.50, 1.55, 2.00), Vector3(-4.85, 0.34, 2.30)],
		[Vector3(1.00, 1.55, 1.50), Vector3(4.95, 0.34, -2.25)],
	]:
		var box := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = spec[0]
		box.shape = shape
		box.position = spec[1]
		edge.add_child(box)
	add_child(edge)
	# 508: camera-only occluder for the bridge body (layer 8): the visible
	# parapets, the deck underside and the arch, so the chase camera pulls in
	# instead of sitting inside the planks when the child is on or beside it.
	var arch := StaticBody3D.new()
	arch.name = "PondBridgeCameraOccluder"
	arch.collision_layer = 128
	arch.collision_mask = 0
	arch.set_meta("camera_occluder", true)
	arch.position = PondBridgeFrame.CENTRE + Vector3(0, -0.08, 0)
	arch.rotation.y = PondBridgeFrame.YAW
	for spec: Array in [
		[Vector3(8.2, 0.95, 0.24), Vector3(0.0, 0.50, 1.75)],
		[Vector3(8.2, 0.95, 0.24), Vector3(0.0, 0.50, -1.75)],
		[Vector3(8.2, 1.50, 3.20), Vector3(0.0, -0.80, 0.0)],
	]:
		var box := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = spec[0]
		box.shape = shape
		box.position = spec[1]
		arch.add_child(box)
	add_child(arch)


## The rim colliders were invisible posts: a child saw a sharp water edge with
## nothing on it. The shore now carries the stone kerb those posts describe, at
## the same spots and with the same gap at the bridge. One MultiMesh, so the
## whole ring costs one draw call, and no new collider: the water stops the child
## already.
func _build_pond_rim_stones(spots: Array[Vector3]) -> void:
	if spots.is_empty():
		return
	# The rock glb is authored about 5 mm across; Scenery.rock_mesh() returns it
	# at a real 0.55 m, so the shore ring is actually on screen.
	var mesh := Scenery.rock_mesh("res://assets/nature/Rock_1.glb")
	print("POND_RIM_BUILD spots=%d mesh=%s" % [spots.size(), "yes" if mesh != null else "no"])
	if mesh == null:
		return
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mesh
	multimesh.instance_count = spots.size()
	var clamped := 0
	for i in spots.size():
		var offset := spots[i] - Vector3(-16.0, 0.0, 8.0)
		var yaw := atan2(offset.x, offset.z) + 0.21 * float(i % 3)
		# Uneven sizes and a slight lean: a ring of identical rocks reads as
		# fence posts, not as a shore.
		var scale := 0.54 + float(i % 4) * 0.07
		var basis := Basis(Vector3.UP, yaw)
		basis = basis.rotated(Vector3.RIGHT, 0.06 * float((i + 1) % 3))
		basis = basis.scaled(Vector3(scale, scale * 0.74, scale))
		# Sit each stone on the ground under it, sunk 0.05 m, so none hangs in the
		# air where the bank rises away from the water. A stone whose ground is
		# below the waterline keeps its foot at the waterline instead of going
		# under it.
		var ground := height_at(spots[i].x, spots[i].z)
		var y := ground - 0.05
		if y < WATER_LEVEL - 0.05:
			y = WATER_LEVEL - 0.05
			clamped += 1
		multimesh.set_instance_transform(i, Transform3D(basis, Vector3(spots[i].x, y, spots[i].z)))
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("#9d978b")
	stone.roughness = 0.95
	var node := MultiMeshInstance3D.new()
	node.name = "PondRimStones"
	node.multimesh = multimesh
	node.material_override = stone
	add_child(node)
	print("POND_RIM_GROUND stones=%d clamped_to_water=%d" % [spots.size(), clamped])


func _build_landmarks() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("#807c8d")
	stone.roughness = 0.92
	# The Grove gate gets a ring of standing stones so it reads as a destination.
	var gate := Vector3(-30, 0, -16)
	for i in 7:
		var angle := TAU * i / 7.0
		var at := gate + Vector3(cos(angle) * 4.3, 0, sin(angle) * 4.3)
		# 490: open the ring at the approach mouth. Stones 1 and 5 stood between
		# the load-in and the Grove arch and cut its sightline; the other five
		# still frame the gate from the sides and the far half.
		if i == 1 or i == 5:
			continue
		var rock := _add_scene("res://assets/nature/Rock_4.glb", at, 2.3 + (i % 3) * 0.35, angle)
		if rock:
			_add_rock_collision(rock, 1.2)
	var lantern := OmniLight3D.new()
	lantern.light_color = Color("#9dd8ff")
	lantern.light_energy = 1.2
	lantern.omni_range = 8.0
	lantern.position = gate + Vector3(0, 2.2, 0)
	add_child(lantern)
	# A little stone circle frames the first lesson nook.
	var nook := Vector3(-13, 0, 20)
	for i in 9:
		var angle := TAU * i / 9.0
		var at := nook + Vector3(cos(angle) * 3.8, 0, sin(angle) * 3.8)
		var rock := _add_scene("res://assets/nature/Rock_1.glb", at, 1.2 + (i % 2) * 0.3, angle)
		if rock:
			_add_rock_collision(rock, 0.55)
	# Market edge is softened by crates, flowers, and a fence, not a wall of UI.
	var market := Vector3(13, 0, 20)
	for i in 5:
		var at := market + Vector3(-3.0 + i * 1.5, 0, 4.1)
		_add_scene("res://assets/nature/WoodLog_Moss.glb", at, 0.75, i * 0.7)
	for i in 8:
		var at := Vector3(8.0 + i * 1.2, 0, 25.0)
		_add_scene("res://assets/nature/Bush_1.glb", at, 1.3 + (i % 2) * 0.3, i * 0.8)
	# Mossy boulders at the spawn overlook.
	for i in 5:
		var at := Vector3(-5.5 + i * 2.6, 0, 32.0)
		var rock := _add_scene("res://assets/nature/Rock_Moss_1.glb", at, 1.1 + (i % 3) * 0.25, i * 0.9)
		if rock:
			_add_rock_collision(rock, 0.7)


func _build_village_dressing() -> void:
	# Meadow as a village, not a field of stations: one arrival gate (built
	# above), a painted welcome sign, split-rail fences that channel the path,
	# flower barrels, a beehive nook for Honey and a woodpile. Everything keeps
	# clear of the walking line, the two lesson clearings and the pond.
	var wood := Scenery.material(Color("#6f4c36"))
	var dark := Scenery.material(Color("#4c3326"))
	var cream := Scenery.material(Color("#f6e6c4"))
	var amber := Scenery.material(Color("#d99a4e"))
	var gold := Scenery.material(Color("#ffd36e"), 0.8)
	var leaf := Scenery.material(Color("#5c9a5e"))
	var soil := Scenery.material(Color("#5a4130"))
	var petal_colors := [Scenery.material(Color("#ff9ab5")), Scenery.material(Color("#ffe08a")), Scenery.material(Color("#c9b6ff")), Scenery.material(Color("#ffc38f"))]

	# Painted arrival sign, angled toward the spawn path.
	var sign := Node3D.new()
	sign.position = Vector3(4.6, height_at(4.6, 27.4), 27.4)
	sign.rotation.y = -0.55
	add_child(sign)
	for side in [-1.0, 1.0]:
		Scenery.column(sign, 0.10, 2.15, Vector3(side * 0.82, 1.07, 0), wood, 7)
		Scenery.orb(sign, 0.12, Vector3(side * 0.82, 2.18, 0), dark)
	Scenery.box(sign, Vector3(1.98, 0.92, 0.14), Vector3(0, 1.68, 0.02), cream)
	Scenery.box(sign, Vector3(2.12, 0.10, 0.18), Vector3(0, 2.19, 0.02), wood)
	Scenery.box(sign, Vector3(2.12, 0.10, 0.18), Vector3(0, 1.17, 0.02), wood)
	Scenery.orb(sign, 0.24, Vector3(0, 1.74, 0.12), gold).scale = Vector3(1, 1, 0.3)
	for i in 8:
		var angle := TAU * i / 8.0
		Scenery.orb(sign, 0.05, Vector3(cos(angle) * 0.34, 1.74 + sin(angle) * 0.34, 0.12), gold).scale.z = 0.3
	Scenery.column(sign, 0.03, 0.34, Vector3(0, 2.05, 0.16), dark, 4)
	Scenery.orb(sign, 0.08, Vector3(0, 2.24, 0.16), Scenery.material(Color("#ffe6a6"), 1.2))
	Scenery.column(sign, 0.42, 0.04, Vector3(0, 0.02, 0.1), Scenery.material(Color("#6f9b58"))).scale.z = 0.7

	# Split-rail fences either side of the walk, with a gate gap at each branch.
	for side in [-1.0, 1.0]:
		var last := Vector3.INF
		for z in range(10, 28, 3):
			var x: float = side * 7.3
			if is_on_path(x, float(z), 1.0):
				last = Vector3.INF
				continue
			if Vector2(x + 7.2, z - 11.5).length() < 2.0 or Vector2(x - 8.5, z - 9.8).length() < 2.0:
				last = Vector3.INF
				continue
			var foot := Vector3(x, height_at(x, float(z)), float(z))
			Scenery.column(self, 0.09, 1.12, foot + Vector3.UP * 0.56, wood, 6)
			if last != Vector3.INF:
				var mid := (last + foot) * 0.5
				var span := last.distance_to(foot)
				for height in [0.48, 0.88]:
					var rail := Scenery.box(self, Vector3(0.07, 0.10, span), mid + Vector3.UP * height, dark)
					rail.rotation.y = atan2(foot.x - last.x, foot.z - last.z)
					rail.scale.x = 1.0
			last = foot

	# Flower barrels beside the walk.
	for spot: Vector2 in [Vector2(-6.4, 22.2), Vector2(6.0, 18.4)]:
		var at := Vector3(spot.x, height_at(spot.x, spot.y), spot.y)
		Scenery.column(self, 0.44, 0.52, at + Vector3.UP * 0.26, wood, 10)
		Scenery.ring(self, 0.47, 0.06, at + Vector3.UP * 0.50, dark)
		Scenery.column(self, 0.38, 0.05, at + Vector3.UP * 0.52, soil, 9)
		for i in 6:
			var angle := TAU * i / 6.0 + spot.x
			var petal: Material = petal_colors[i % petal_colors.size()]
			var root := at + Vector3(cos(angle) * 0.24, 0.55, sin(angle) * 0.22)
			Scenery.column(self, 0.014, 0.34, root + Vector3.UP * 0.17, leaf, 4)
			Scenery.orb(self, 0.085, root + Vector3.UP * 0.36, petal).scale.y = 0.6
			Scenery.orb(self, 0.032, root + Vector3.UP * 0.39, gold)

	# Honey's nook: a little skep on a stand, with flowers and a lantern.
	var nook := Vector3(8.9, height_at(8.9, 14.6), 14.6)
	for side in [-1.0, 1.0]:
		Scenery.column(self, 0.10, 0.85, nook + Vector3(side * 0.62, 0.42, 0), wood, 6)
	Scenery.box(self, Vector3(1.55, 0.12, 1.05), nook + Vector3(0, 0.87, 0), wood)
	var skep := Scenery.orb(self, 0.72, nook + Vector3(0, 1.52, 0), amber)
	skep.scale = Vector3(1.0, 0.92, 1.0)
	for i in 3:
		var band := Scenery.ring(self, 0.60 + i * 0.03, 0.045, nook + Vector3(0, 1.28 + i * 0.24, 0), cream)
		band.rotation.x = PI * 0.5
		band.scale = Vector3(1.0, 1.0, 0.95)
	Scenery.orb(self, 0.14, nook + Vector3(0, 1.25, 0.66), dark).scale.z = 0.5
	Scenery.column(self, 0.05, 0.34, nook + Vector3(0, 2.32, 0), wood, 5)
	Scenery.orb(self, 0.10, nook + Vector3(0, 2.50, 0), gold)
	var nook_light := OmniLight3D.new()
	nook_light.light_color = Color("#ffd08a")
	nook_light.light_energy = 0.5
	nook_light.omni_range = 4.5
	nook_light.position = nook + Vector3(0, 2.1, 0)
	add_child(nook_light)
	for i in 3:
		var angle := TAU * i / 3.0
		var spot := nook + Vector3(cos(angle) * 1.15, 0.10, sin(angle) * 1.0)
		Scenery.orb(self, 0.12, spot, petal_colors[i % petal_colors.size()]).scale.y = 0.6

	# A woodpile and bench make the clearing feel lived in.
	var pile := Vector3(-7.6, height_at(-7.6, 26.2), 26.2)
	for row in 2:
		for i in 2 + row:
			var log := Scenery.column(self, 0.15, 1.5, pile + Vector3((i - (1 + row) * 0.5) * 0.34, 0.16 + row * 0.30, 0), dark, 6)
			log.rotation.z = PI * 0.5
	for side in [-1.0, 1.0]:
		Scenery.box(self, Vector3(0.22, 0.48, 0.22), pile + Vector3(side * 1.1, 0.24, 0.72), wood)
	Scenery.box(self, Vector3(2.4, 0.14, 0.52), pile + Vector3(0, 0.50, 0.72), wood)
	Scenery.box(self, Vector3(2.4, 0.34, 0.12), pile + Vector3(0, 0.72, 0.94), wood)


func _build_sky_details() -> void:
	var cloud_texture := load("res://assets/nature/cloud_soft.png") as Texture2D
	if cloud_texture:
		for i in 9:
			var cloud := Sprite3D.new()
			cloud.texture = cloud_texture
			cloud.pixel_size = 0.01
			cloud.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			cloud.no_depth_test = false
			cloud.position = Vector3(rng.randf_range(-55, 55), rng.randf_range(22, 34), rng.randf_range(-50, -10))
			cloud.scale = Vector3.ONE * rng.randf_range(12.0, 22.0)
			cloud.modulate = Color(0.82, 0.89, 0.94, 0.18)
			add_child(cloud)


func _build_wildlife() -> void:
	var butterfly := CPUParticles3D.new()
	butterfly.amount = 18
	butterfly.lifetime = 7.0
	butterfly.local_coords = false
	butterfly.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	butterfly.emission_box_extents = Vector3(18, 1.5, 14)
	butterfly.position = Vector3(0, 2.0, 14)
	butterfly.direction = Vector3(1, 0.2, 0)
	butterfly.spread = 180.0
	butterfly.initial_velocity_min = 0.15
	butterfly.initial_velocity_max = 0.55
	butterfly.gravity = Vector3(0, 0, 0)
	butterfly.scale_amount_min = 0.35
	butterfly.scale_amount_max = 0.7
	var butterfly_mesh := PrismMesh.new()
	butterfly_mesh.size = Vector3(0.16, 0.03, 0.12)
	var butterfly_mat := StandardMaterial3D.new()
	butterfly_mat.albedo_color = Color("#ffe3a3")
	butterfly_mat.emission_enabled = true
	butterfly_mat.emission = Color("#ffc75e")
	butterfly_mat.emission_energy_multiplier = 0.8
	butterfly_mesh.material = butterfly_mat
	butterfly.mesh = butterfly_mesh
	add_child(butterfly)


func _build_lights() -> void:
	var glade := OmniLight3D.new()
	glade.light_color = Color("#ffd8a0")
	glade.light_energy = 0.55
	glade.omni_range = 22.0
	glade.position = Vector3(0, 3.2, 16)
	add_child(glade)
	var pond := OmniLight3D.new()
	pond.light_color = Color("#9edcff")
	pond.light_energy = 0.35
	pond.omni_range = 12.0
	pond.position = Vector3(-16, 0.2, 8)
	add_child(pond)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-22, 145, 0)
	fill.light_color = Color("#b8d8ff")
	fill.light_energy = 0.22
	fill.shadow_enabled = false
	fill.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	add_child(fill)


func _add_scene(path: String, at: Vector3, scale: float, yaw: float, grounded := true) -> Node3D:
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	node.scale = Vector3.ONE * scale
	node.rotation.y = yaw
	node.position = Vector3(at.x, 0, at.z)
	add_child(node)
	# These glbs are authored about 5 mm across in mesh space but carry a x100
	# scale on their own root node, so the drawn size is what counts. Measure the
	# node in the tree and lift only what still draws smaller than 5 cm: a
	# mesh-space check would multiply an already-correct rock by 100.
	var drawn := _bounds(node)
	var longest := maxf(drawn.size.x, maxf(drawn.size.y, drawn.size.z))
	if longest > 0.0001 and longest < 0.05:
		node.scale *= 0.55 / longest
	if grounded:
		var box := _bounds(node)
		node.position.y = height_at(at.x, at.z) - box.position.y + 0.02
	return node


func _first_mesh(path: String) -> Mesh:
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate()
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := child as MeshInstance3D
		if mesh_instance.mesh:
			return mesh_instance.mesh
	return null


func _bounds(node: Node) -> AABB:
	var out := AABB()
	var first := true
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var mesh := child as MeshInstance3D
		var box := mesh.global_transform * mesh.mesh.get_aabb()
		if first:
			out = box
			first = false
		else:
			out = out.merge(box)
	return out


func _add_tree_collision(node: Node3D, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	# The body inherits the visual scale; keep the authored world size.
	var inverse := 1.0 / maxf(node.scale.x, 0.001)
	cylinder.radius = radius * inverse
	cylinder.height = height * inverse
	shape.shape = cylinder
	shape.position.y = height * inverse * 0.5
	body.add_child(shape)
	node.add_child(body)


func _add_rock_collision(node: Node3D, radius: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	var inverse := 1.0 / maxf(node.scale.x, 0.001)
	sphere.radius = radius * inverse
	shape.shape = sphere
	shape.position.y = radius * inverse * 0.5
	body.add_child(shape)
	node.add_child(body)




## 370: the Meadow hub is the first place a child stands after the opening, and
## it read as a busy village around a big tree with no one landmark framing the
## skyline. This adds the Sun Gate, a pale stone and gold arch on the main
## walk's shoulders that frames the existing Star Tree from the arrival, plus
## one hub-only decoration family of golden sun daisies in pale stone collars.
## Both are single-surface vertex-colour models built by
## tools/blender/build_meadow_sun_gate.py: one draw for the gate, one MultiMesh
## draw for the daisies. No collider, shadow, light, script or ZapTarget is
## added, nothing existing moves, and the daisies sit off the lanes and outside
## every pad bed. Placement and scale are fixed: origin (0.55, 14.2), scale 1.0.
func _build_meadow_read_370() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40
	var gate_at := Vector3(0.55, 0.0, 14.2)
	gate_at.y = height_at(gate_at.x, gate_at.z)
	var gate_ok := false
	var gate_scene := load("res://assets/models/meadow-sun-gate.glb") as PackedScene
	if gate_scene != null:
		var gate := gate_scene.instantiate() as Node3D
		gate.name = "MeadowSunGate"
		gate.position = gate_at
		gate.scale = Vector3.ONE
		gate.rotation.y = 0.0
		var gate_meshes: Array = []
		if gate is MeshInstance3D:
			gate_meshes.append(gate)
		for item in gate.find_children("*", "MeshInstance3D", true, false):
			gate_meshes.append(item)
		for item in gate_meshes:
			var gm := item as MeshInstance3D
			if gm == null:
				continue
			gm.material_override = mat
			gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(gate)
		gate_ok = true
	else:
		push_error("Meadow read: missing meadow-sun-gate.glb")
	var daisy_mesh: Mesh = null
	var daisy_scene := load("res://assets/models/meadow-sun-daisy.glb") as PackedScene
	if daisy_scene != null:
		var probe := daisy_scene.instantiate()
		if probe is MeshInstance3D and (probe as MeshInstance3D).mesh != null:
			daisy_mesh = (probe as MeshInstance3D).mesh
		else:
			for item in probe.find_children("*", "MeshInstance3D", true, false):
				var dm := item as MeshInstance3D
				if dm != null and dm.mesh != null:
					daisy_mesh = dm.mesh
					break
		probe.free()
	var spots: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x3701
	# (x, z, scale). Every spot is on open grass off the main lanes and outside
	# every pad bed (1.6 m), pickups, finds, pots, puffs, colliders, the pond,
	# the market, the garden, the stone circle and the Sun Gate's own footprint.
	for spot: Array in [
		[-18.0, 23.5, 0.95], [-24.5, 23.5, 0.95],
		[-6.5, 6.0, 0.90], [17.5, 7.0, 1.00], [6.5, -4.5, 0.95], [-7.0, -4.0, 0.90],
		[-10.0, -12.0, 1.00], [9.5, -12.5, 0.95], [-8.5, -27.0, 0.95], [9.0, -27.5, 1.00],
	]:
		var dx: float = float(spot[0])
		var dz: float = float(spot[1])
		var sc: float = float(spot[2])
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.94, 1.06), sc))
		spots.append(Transform3D(basis, Vector3(dx, height_at(dx, dz) - 0.02, dz)))
	if daisy_mesh != null and not spots.is_empty():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = daisy_mesh
		batch.instance_count = spots.size()
		for i in spots.size():
			batch.set_instance_transform(i, spots[i])
		var node := MultiMeshInstance3D.new()
		node.name = "MeadowSunDaisies"
		node.multimesh = batch
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	else:
		push_error("Meadow read: missing meadow-sun-daisy.glb")
	print("MEADOW_READ_370 gate=%s at=(%.3f,%.3f,%.3f) scale=1.000 daisies=%d" % [
		str(gate_ok), gate_at.x, gate_at.y, gate_at.z, spots.size()])


## 372: the market square already had stalls, cloth, goods and a worked-earth
## aisle, but no one silhouette a child could aim at from the arrival. This
## adds the Market Lantern Spire in the gap between the Cove and Grove plates
## at (4.6, height_at, -1.4) (623b/623c; pinned origin, scale 1.0, yaw 0), plus one Market-only decoration
## family of teal spice jars at 16 fixed grass spots from seed 0x3721. Both
## are single-surface vertex-colour models built by
## tools/blender/build_market_lantern.py: one draw for the spire, one MultiMesh
## draw for the jars. No collider, shadow, light, script or ZapTarget is added,
## nothing existing moves, and the jars sit off every lane and outside every
## pad bed. Placement and scale are fixed: origin SPIRE_AT (4.6, -1.4), scale 1.0.
## 627b: a play collider on the layer the child already walks against (layer 1,
## mask 0). A round cylinder that stands on the base a child can see, so the
## child stops at the decor instead of standing inside it. One shape, no script.
func _add_foot_collider_627b(parent: Node3D, body_name: String, at: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.name = body_name
	body.collision_layer = 1
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	cs.name = "Foot"
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	cs.shape = shape
	body.add_child(cs)
	body.position = at
	parent.add_child(body)


func _build_market_read_372() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40
	# 623b/623c: origin is SPIRE_AT (4.6, -1.4). Measured (qa_372, PATH5 and hub
	# arrival cameras, PATHS, jars, colliders): at this spot the Cove and Grove
	# titles both read whole in 170-06, the spire hides only pickup27 from the
	# PATH5 arrival camera (pickup27 is visible from the worn path at 1.5 m
	# and from the south leg of the path, see 623c stills), and no other
	# pickup, path point or jar
	# conflicts. (4.6,-1.9), (5.5,-1.05), (2.5,-1.75) and (3.5,-1.6) each hit a
	# pickup, PATHS line 4 or a jar; (4.6,-2.9) covers the Grove title.
	var spire_at := SPIRE_AT
	spire_at.y = height_at(spire_at.x, spire_at.z)
	var spire_ok := false
	var spire_scene := load("res://assets/models/market-lantern-spire.glb") as PackedScene
	if spire_scene != null:
		var spire := spire_scene.instantiate() as Node3D
		spire.name = "MarketLanternSpire"
		spire.position = spire_at
		spire.scale = Vector3.ONE
		spire.rotation.y = 0.0
		var spire_meshes: Array = []
		if spire is MeshInstance3D:
			spire_meshes.append(spire)
		for item in spire.find_children("*", "MeshInstance3D", true, false):
			spire_meshes.append(item)
		for item in spire_meshes:
			var sm := item as MeshInstance3D
			if sm == null:
				continue
			sm.material_override = mat
			sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(spire)
		# 627b: play collider for the planter drum the child can see (was: none).
		_add_foot_collider_627b(spire, "SpireFoot", Vector3(0.0, SPIRE_FOOT_HEIGHT_627B * 0.5, 0.0), SPIRE_FOOT_RADIUS_627B, SPIRE_FOOT_HEIGHT_627B)
		spire_ok = true
	else:
		push_error("Market read: missing market-lantern-spire.glb")
	var jar_mesh: Mesh = null
	var jar_scene := load("res://assets/models/market-spice-jar.glb") as PackedScene
	if jar_scene != null:
		var probe := jar_scene.instantiate()
		if probe is MeshInstance3D and (probe as MeshInstance3D).mesh != null:
			jar_mesh = (probe as MeshInstance3D).mesh
		else:
			for item in probe.find_children("*", "MeshInstance3D", true, false):
				var jm := item as MeshInstance3D
				if jm != null and jm.mesh != null:
					jar_mesh = jm.mesh
					break
		probe.free()
	var spots: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x3721
	# (x, z, scale). Every spot is on open grass around the market square, off
	# the worked-earth lane and every PATHS route, outside every 1.6 m pad bed,
	# and clear of stalls, props, pickups, finds, puffs, pots, colliders, the
	# Sun Gate, the Star Tree and the new spire. Scale 0.58-0.66 makes a jar
	# about 0.65-0.74 m tall, a small accent family beside the lane.
	for spot: Array in [
		[5.5, -2.0, 0.66], [8.5, -2.0, 0.62], [3.5, -1.5, 0.64], [10.0, -3.5, 0.66],
		[3.0, 2.0, 0.60], [13.0, 1.5, 0.66], [12.5, 3.5, 0.60], [14.2, 5.5, 0.64],
		[14.5, 7.6, 0.62], [15.2, 10.0, 0.66], [14.6, 12.2, 0.60], [11.5, 16.2, 0.64],
		[9.5, 13.8, 0.66], [8.0, 14.5, 0.62], [16.5, 5.8, 0.62], [10.5, 15.6, 0.64],
	]:
		var dx: float = float(spot[0])
		var dz: float = float(spot[1])
		var sc: float = float(spot[2])
		var yaw := rng.randf() * TAU
		var y_scale := rng.randf_range(0.92, 1.08)
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc * y_scale, sc))
		spots.append(Transform3D(basis, Vector3(dx, height_at(dx, dz) - 0.02, dz)))
	if jar_mesh != null and not spots.is_empty():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = jar_mesh
		batch.instance_count = spots.size()
		for i in spots.size():
			batch.set_instance_transform(i, spots[i])
		var node := MultiMeshInstance3D.new()
		node.name = "MarketSpiceJars"
		node.multimesh = batch
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	else:
		push_error("Market read: missing market-spice-jar.glb")
	print("MARKET_READ_372 spire=%s at=(%.3f,%.3f,%.3f) scale=1.000 jars=%d" % [
		str(spire_ok), spire_at.x, spire_at.y, spire_at.z, spots.size()])


## 374: the Pond bridge already reads as a crossing after 347/349 (stone arch
## bridge with open balustrade, four lantern posts, a near-bank threshold mouth
## with flags, and the tall far gate with banner, crest flags and orb). No
## second landmark is added; this pass adds one Pond-only decoration family,
## golden moon-lilies floating on the pond water beside the bridge. Fourteen
## fixed spots from seed 0x3741 (yaw then Y scale 0.92-1.08), one single-surface
## vertex-colour model built by tools/blender/build_pond_lily.py: one
## MultiMesh draw. No collider, shadow, light, script or ZapTarget is added,
## nothing existing moves, and every lily keeps clear of the real PATHS
## centrelines, the bridge body and its approaches, every collider, pad bed,
## pickup, find and lantern.
func _build_pond_read_374() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40
	var lily_mesh: Mesh = null
	var lily_scene := load("res://assets/models/pond-moon-lily.glb") as PackedScene
	if lily_scene != null:
		var probe := lily_scene.instantiate()
		if probe is MeshInstance3D and (probe as MeshInstance3D).mesh != null:
			lily_mesh = (probe as MeshInstance3D).mesh
		else:
			for item in probe.find_children("*", "MeshInstance3D", true, false):
				var lm := item as MeshInstance3D
				if lm != null and lm.mesh != null:
					lily_mesh = lm.mesh
					break
		probe.free()
	var spots: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x3741
	# The visible pond water is the disc at WATER_LEVEL + 0.03 (water mesh
	# centre WATER_LEVEL, height 0.06). (x, z, scale). Every spot is on open
	# water on the pond side of the bridge; measured clearances: nearest real
	# PATHS centreline 2.997 m, nearest bridge body bounds 0.617 m, 0 vertices
	# in the deck/ramp/parapet corridor (nearest across 2.997 m), nearest
	# collider 0.395 m, nearest BridgeLantern ZapTarget box 0.596 m.
	var water_top := WATER_LEVEL + 0.03
	for spot: Array in [
		[-18.7, 8.9, 0.96], [-19.6, 7.1, 0.98], [-17.8, 8.0, 1.04], [-16.9, 8.9, 0.94],
		[-17.8, 9.8, 1.02], [-19.6, 9.8, 1.10], [-16.0, 9.8, 1.12], [-16.9, 10.7, 0.96],
		[-15.1, 10.7, 1.08], [-17.8, 11.6, 1.00], [-16.0, 11.6, 0.92], [-14.2, 11.6, 1.04],
		[-16.9, 12.5, 0.96], [-15.1, 12.5, 1.02],
	]:
		var dx: float = float(spot[0])
		var dz: float = float(spot[1])
		var sc: float = float(spot[2])
		var yaw := rng.randf() * TAU
		var y_scale := rng.randf_range(0.92, 1.08)
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc * y_scale, sc))
		spots.append(Transform3D(basis, Vector3(dx, water_top, dz)))
	if lily_mesh != null and not spots.is_empty():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = lily_mesh
		batch.instance_count = spots.size()
		for i in spots.size():
			batch.set_instance_transform(i, spots[i])
		var node := MultiMeshInstance3D.new()
		node.name = "PondMoonLilies"
		node.multimesh = batch
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	else:
		push_error("Pond read: missing pond-moon-lily.glb")
	print("POND_READ_374 lilies=%d seed=0x3741 water_top=%.3f" % [spots.size(), water_top])


## 376: the far gate already reads as a strong storybook gateway after 347/349
## and 374 (pale stone posts with warm orb heads, 4.25 m beam, ochre banner with
## cream band, crest mast with flags and streamers, orb with halo and finial,
## hanging lantern and warm ground pool on the far bank). No second landmark
## is added; this pass adds one Far-gate-only decoration family, small
## storybook waystars on the shoulders of the far-bank path beyond the gate so
## the onward path reads as a place to keep walking. Ten fixed spots from
## seed 0x3761 (yaw then Y scale 0.94-1.06), one single-surface vertex-colour
## model built by tools/blender/build_far_gate_waystar.py: one MultiMesh draw.
## No collider, shadow, light, script or ZapTarget is added, nothing existing
## moves, and every waystar keeps clear of the real PATHS centrelines, the
## gateway walk-through, every collider, pad bed, pickup, find, lantern and
## portal.
func _build_far_read_376() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.88
	mat.metallic_specular = 0.10
	mat.rim_enabled = true
	mat.rim = 0.10
	mat.rim_tint = 0.40
	var star_mesh: Mesh = null
	var star_scene := load("res://assets/models/far-gate-waystar.glb") as PackedScene
	if star_scene != null:
		var probe := star_scene.instantiate()
		if probe is MeshInstance3D and (probe as MeshInstance3D).mesh != null:
			star_mesh = (probe as MeshInstance3D).mesh
		else:
			for item in probe.find_children("*", "MeshInstance3D", true, false):
				var sm := item as MeshInstance3D
				if sm != null and sm.mesh != null:
					star_mesh = sm.mesh
					break
		probe.free()
	var spots: Array[Transform3D] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 0x3761
	# (x, z, scale). Five pairs along the shoulders of the far-bank path from
	# just beyond the gate toward the ZoneLantern and Grove portal. Fixed
	# before measurement and never moved after; the check probe measures the
	# final clearances.
	for spot: Array in [
		[-18.45, -1.96, 1.00], [-21.83, 0.45, 0.96], [-19.11, -2.97, 1.04], [-22.59, -0.48, 1.00],
		[-19.85, -3.92, 1.00], [-23.35, -1.42, 1.03], [-20.59, -4.86, 1.05], [-24.00, -2.42, 0.97],
		[-21.28, -5.84, 0.95], [-24.66, -3.43, 0.98],
	]:
		var dx: float = float(spot[0])
		var dz: float = float(spot[1])
		var sc: float = float(spot[2])
		var yaw := rng.randf() * TAU
		var y_scale := rng.randf_range(0.94, 1.06)
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc * y_scale, sc))
		spots.append(Transform3D(basis, Vector3(dx, height_at(dx, dz) - 0.015, dz)))
	if star_mesh != null and not spots.is_empty():
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.mesh = star_mesh
		batch.instance_count = spots.size()
		for i in spots.size():
			batch.set_instance_transform(i, spots[i])
		var node := MultiMeshInstance3D.new()
		node.name = "FarGateWaystars"
		node.multimesh = batch
		node.material_override = mat
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
	else:
		push_error("Far gate read: missing far-gate-waystar.glb")
	print("FAR_READ_376 waystars=%d seed=0x3761" % [spots.size()])
