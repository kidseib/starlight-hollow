class_name StorybookScenery
extends Node3D

## Adds the soft, readable scenery layer that the imported blockout does not carry:
## rounded trees, instanced grass and flowers, shrubs, stones, mushrooms and fireflies.
## Everything is deterministic per zone and avoids authored stations, portals and secrets.

var zone_id: String
var definition: Dictionary
var terrain: Node3D
var exclusions: Array[Vector4] = []
## Ground clutter may grow inside the camera bubbles; large props may not.
var clutter_scale := 1.0
## 353: when true the mushroom and petal builders still draw from the shared
## random stream but add no nodes. The Grove uses this so skipping its repeated
## layers cannot re-roll anything built after them.
var _discard_layers := false
## 445/727: Hollow carries no dress pass of its own (727 adds one, HollowDress727),
## so the shared scatter is thinned hardest here and 727 cuts it to the 445 floor.
var _hollow := false
var rng := RandomNumberGenerator.new()
## 493: per-zone flow pass. Scatter keeps its random stream (every skipped spot
## still draws its numbers) but thins each family, clears a corridor along the
## spawn -> landmark -> station routes, and cuts the flower beds at stations.
## Hollow is pinned by the 445 guard and has no entry here, so it is unchanged.
var _flow_cfg: Dictionary = {}
var _routes: Array = []

const ZONE_FLOW := {
	# 719: Grove opened up like Meadow (717): grass and flowers thinned hard on the
	# same RNG stream so trees, rocks and their colliders keep their exact places.
	# Shrubs, rocks, trees, blossoms and fireflies stay: they make the Grove read as Grove.
	"grove": {"grass": 0.16, "flowers": 0.16, "shrubs": 0.50, "rocks": 0.55, "mushrooms": 0.45, "trees": 0.65, "petals": 0.55, "blossoms": 0.60, "fireflies": 20, "route_margin": 2.8, "low_clear": 1.5, "bed_leaves": 3},
	# 713: Falls opened up like Words (709): thin shared scatter hard, widen the
	# route corridor and the low clear band, two leaves per station bed.
	"falls": {"grass": 0.16, "flowers": 0.16, "shrubs": 0.25, "rocks": 0.50, "mushrooms": 0.18, "trees": 0.60, "petals": 0.14, "blossoms": 0.22, "fireflies": 8, "route_margin": 4.2, "low_clear": 2.2, "bed_leaves": 2},
	"peaks": {"grass": 0.16, "flowers": 0.18, "shrubs": 0.25, "rocks": 0.50, "mushrooms": 0.20, "trees": 0.60, "petals": 0.16, "blossoms": 0.25, "fireflies": 8, "route_margin": 4.0, "low_clear": 2.0, "bed_leaves": 3},
	"words": {"grass": 0.16, "flowers": 0.16, "shrubs": 0.25, "rocks": 0.50, "mushrooms": 0.18, "trees": 0.60, "petals": 0.14, "blossoms": 0.22, "fireflies": 8, "route_margin": 4.2, "low_clear": 2.2, "bed_leaves": 2},
	# 725: Cove opened up like Grove (719): the shared scatter was never hard-thinned
	# here (grass 0.65, flowers 0.48), so the same RNG stream is cut hard now. Rocks
	# and trees stay on their 493 values so every scatter boulder and tree keeps its
	# place and its collider, and route_margin stays 2.8 for the same reason.
	"cove": {"grass": 0.16, "flowers": 0.16, "shrubs": 0.25, "rocks": 0.50, "mushrooms": 0.18, "trees": 0.60, "petals": 0.14, "blossoms": 0.22, "fireflies": 8, "route_margin": 2.8, "low_clear": 2.2, "bed_leaves": 2},
}

## 499: solid edge frame. 493's thinning of the tree and boulder scatter left
## 17/16/16/15/16 solid bodies in the five cut zones against the 24 the collision
## guard needs. Each cut zone gets this many extra trees on its outer rings,
## appended to the zone's own tree multi-meshes and solid like every other tree.
## They stand clear of the 2.8 m route corridor (plus 0.9 m), outside the padded
## camera/station bubbles and at least 4.0 m from every other tree and boulder,
## so the open centre and the 493 crowd feel stay as they were.
const EDGE_SOLID_TREES := 12

const TREE_FILES := {
"grove": ["CommonTree_1.glb", "BirchTree_1.glb"],
"falls": ["CommonTree_2.glb", "CommonTree_3.glb"],
"peaks": ["PineTree_3.glb", "PineTree_4.glb"],
"words": ["BirchTree_3.glb", "CommonTree_5.glb"],
"cove": ["BirchTree_1.glb", "CommonTree_3.glb"],
"hollow": ["PineTree_3.glb", "CommonTree_1.glb"],
}
const ROCK_FILES := ["Rock_1.glb", "Rock_4.glb", "Rock_Moss_1.glb"]
const BUSH_FILES := ["Bush_1.glb", "Bush_2.glb"]


func setup(id: String, data: Dictionary, landscape: Node3D, blockers: Array[Vector4]) -> void:
	zone_id = id
	definition = data
	terrain = landscape
	exclusions = blockers
	_hollow = id == "hollow"
	rng.seed = hash(id)
	_flow_cfg = ZONE_FLOW.get(id, {})
	_routes.clear()
	var spawn_row: Array = definition.get("spawn", [0, 0, 0])
	var spawn2 := Vector2(float(spawn_row[0]), float(spawn_row[2]))
	var goal2 := spawn2
	if definition.has("center"):
		var center_row: Array = definition.center
		goal2 = Vector2(float(center_row[0]), float(center_row[2]))
	var landmark: Dictionary = definition.get("landmark", {})
	if landmark.has("at"):
		var mark_row: Array = landmark.at
		goal2 = Vector2(float(mark_row[0]), float(mark_row[2]))
	_routes.append([spawn2, goal2])
	for spec: Dictionary in definition.get("stations", []):
		var row: Array = spec.get("at", [0, 0, 0])
		_routes.append([goal2, Vector2(float(row[0]), float(row[2]))])


func _ready() -> void:
	await get_tree().physics_frame
	_hide_flat_scatter()
	_build_grass()
	_build_flowers()
	_build_shrubs()
	_build_rocks()
	# 351/353: tiny red-cap mushrooms and petal scatter repeated in every zone.
	# The Grove grows its own giant storycap family beside the storybook shrine
	# instead, so its shared layers are left out. Both builders still run in
	# their original places with the nodes discarded, so the shared random
	# stream lands exactly where it did before 351 and every zone's trees, ridge
	# rings and clouds keep their pre-351 places.
	_discard_layers = zone_id == "grove"
	_build_mushrooms()
	_build_trees()
	_build_petals()
	_discard_layers = false
	_build_horizon()
	_build_clouds()
	_build_fireflies()


func _hide_flat_scatter() -> void:
	for node in terrain.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null:
			continue
		var mesh: Mesh = item.mesh
		if mesh == null or mesh.get_surface_count() != 1:
			continue
		var box := mesh.get_aabb()
		var arrays := mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		if item.name.begins_with("scatter-static") or (box.size.x > 80.0 and vertices.size() > 15000) or (box.size.y < 2.0 and box.size.x > 30.0 and vertices.size() > 5000):
			item.visible = false


## The terrain height under a point, and only the terrain. The first hit can be
## a rock, a trunk or the child's own body, and a flower placed on it floats at
## eye height. `GroundProbe` skips all but ground; INF still means no ground.
func _ground(x: float, z: float) -> float:
	return GroundProbe.height(self, x, z, INF)


func _blocked(x: float, z: float) -> bool:
	for area in exclusions:
		if Vector2(x - area.x, z - area.y).length() < area.z * clutter_scale:
			return true
	return false


func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _route_near(x: float, z: float, margin_key: String, extra := 0.0) -> bool:
	if _flow_cfg.is_empty():
		return false
	var margin: float = float(_flow_cfg.get(margin_key, 0.0))
	if margin <= 0.0:
		return false
	var p := Vector2(x, z)
	for seg: Array in _routes:
		if _seg_dist(p, seg[0], seg[1]) <= margin + extra:
			return true
	return false


## 499: like `_blocked`, with extra clearance for the solid edge trees so they
## never crowd a station, landmark, portal, friend, secret or quest prop.
func _blocked_padded(x: float, z: float, pad: float) -> bool:
	for area in exclusions:
		if Vector2(x - area.x, z - area.y).length() < area.z + pad:
			return true
	return false


## 499: frame each cut zone's outer rings with solid trees from its own palette.
func _edge_trees(groups: Dictionary, variants: Array, taken: Array[Vector2]) -> void:
	var placed := 0
	var radii := [44.0, 40.0, 36.0, 32.0, 28.0]
	for ring in radii.size():
		var radius: float = radii[ring]
		for i in 48:
			if placed >= EDGE_SOLID_TREES:
				break
			var angle := TAU * (float(i) + 0.5 * float(ring % 2)) / 48.0 + float(ring) * 0.37
			var x := cos(angle) * radius
			var z := sin(angle) * radius
			if _blocked_padded(x, z, 2.0) or _route_near(x, z, "route_margin", 0.9):
				continue
			var p := Vector2(x, z)
			var clear := true
			for other in taken:
				if p.distance_to(other) < 4.0:
					clear = false
					break
			if not clear:
				continue
			var y := _ground(x, z)
			if y == INF or y < -30.0 or y > 30.0:
				continue
			var key: String = variants[placed % variants.size()]
			if not groups.has(key):
				groups[key] = []
			var tree_scale := 1.25 + 0.06 * float(placed % 4)
			groups[key].append([Vector3(x, y, z), tree_scale, angle * 1.7 + float(placed)])
			taken.append(p)
			placed += 1


## Deterministic spread: four of every five kept at 0.8, every other at 0.5.
func _keep_index(i: int, key: String) -> bool:
	if _flow_cfg.is_empty():
		return true
	var keep: float = float(_flow_cfg.get(key, 1.0))
	if keep >= 0.999:
		return true
	return (i * 37 + 11) % 100 < int(round(keep * 100.0))


func _flow_skip(i: int, x: float, z: float, keep_key: String, margin_key: String) -> bool:
	if _flow_cfg.is_empty():
		return false
	if not _keep_index(i, keep_key):
		return true
	return _route_near(x, z, margin_key)


func _spot(radius: float, minimum := 7.0) -> Vector3:
	for attempt in 24:
		var angle := rng.randf_range(0, TAU)
		var distance := sqrt(rng.randf()) * radius
		if distance < minimum:
			continue
		var x := cos(angle) * distance
		var z := sin(angle) * distance
		if _blocked(x, z):
			continue
		var y := _ground(x, z)
		if y == INF or y < -30.0 or y > 30.0:
			continue
		return Vector3(x, y, z)
	return Vector3(INF, INF, INF)


func _build_grass() -> void:
	clutter_scale = 0.4
	var mesh := _grass_mesh()
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color("#9ebc83")
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 0.92
	surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = 16000
	var placed := 0
	for i in 16000:
		var at := _spot(42.0, 2.2)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.26, 0.52)
		var grass_yaw := rng.randf_range(0, TAU)
		var grass_tint := Color("#7fa66a").lerp(Color("#c6dfaa"), rng.randf())
		if _hollow and (i % 5 != 0 or i % 85 == 0):
			continue
		if _flow_skip(i, at.x, at.z, "grass", "low_clear"):
			continue
		multi.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, grass_yaw).scaled(Vector3(scale, scale, scale)), at))
		multi.set_instance_color(placed, grass_tint)
		placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.name = "ScatterGrass"
	node.multimesh = multi
	node.material_override = surface
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	clutter_scale = 1.0


func _grass_mesh() -> ArrayMesh:
	return Scenery.grass_clump_mesh(rng)


func _build_flowers() -> void:
	var stems := MultiMesh.new()
	stems.transform_format = MultiMesh.TRANSFORM_3D
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.012
	stem_mesh.bottom_radius = 0.018
	stem_mesh.height = 0.30
	stem_mesh.radial_segments = 5
	stems.mesh = stem_mesh
	stems.instance_count = 1200
	var heads := MultiMesh.new()
	heads.transform_format = MultiMesh.TRANSFORM_3D
	heads.use_colors = true
	heads.mesh = _flower_mesh()
	heads.instance_count = 1200
	var placed := 0
	for i in 720:
		var at := _spot(30.0, 3.6)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.9, 1.3)
		var yaw := rng.randf_range(0, TAU)
		var petal_palette := [Color("#fff2c7"), Color("#ffb7cf"), Color("#cbb6ff"), Color("#ffd28b"), Color("#b9e7ff")]
		var petal_col: Color = petal_palette[rng.randi_range(0, petal_palette.size() - 1)]
		if _hollow and i % 3 != 0:
			continue
		if _flow_skip(i, at.x, at.z, "flowers", "low_clear"):
			continue
		stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
		heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.33 * scale))
		heads.set_instance_color(placed, petal_col)
		placed += 1
	for cluster in 32:
		var center := _spot(24.0, 5.5)
		if center == Vector3(INF, INF, INF):
			continue
		for leaf in 8:
			var angle := rng.randf_range(0, TAU)
			var spread := rng.randf_range(0.18, 1.05)
			var x := center.x + cos(angle) * spread
			var z := center.z + sin(angle) * spread
			var y := _ground(x, z)
			if y == INF:
				continue
			var at := Vector3(x, y, z)
			var scale := rng.randf_range(1.15, 1.6)
			var yaw := rng.randf_range(0, TAU)
			var petal_palette := [Color("#fff2c7"), Color("#ffb7cf"), Color("#cbb6ff"), Color("#ffd28b"), Color("#b9e7ff"), Color("#ff9fb2")]
			var petal_col: Color = petal_palette[rng.randi_range(0, petal_palette.size() - 1)]
			if _hollow and leaf % 2 != 0:
				continue
			stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
			heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.33 * scale))
			heads.set_instance_color(placed, petal_col)
			placed += 1
	var hero_offsets: Array[Vector2] = [
		Vector2(5.2, 4.4), Vector2(-5.4, 5.0), Vector2(6.4, -4.8),
		Vector2(-6.2, -4.2), Vector2(1.2, 7.6), Vector2(-1.4, -7.8),
	]
	for offset_i in hero_offsets.size():
		var offset: Vector2 = hero_offsets[offset_i]
		var y := _ground(offset.x, offset.y)
		if y == INF:
			continue
		for leaf in 9:
			var angle := TAU * leaf / 9.0 + rng.randf_range(-0.2, 0.2)
			var spread := rng.randf_range(0.12, 0.85)
			var x := offset.x + cos(angle) * spread
			var z := offset.y + sin(angle) * spread
			var sy := _ground(x, z)
			if sy == INF:
				continue
			var at := Vector3(x, sy, z)
			var scale := rng.randf_range(1.25, 1.7)
			var yaw := rng.randf_range(0, TAU)
			var hero_palette := [Color("#fff2c7"), Color("#ff9fc2"), Color("#c9b4ff"), Color("#ffd18a"), Color("#a9e7ff")]
			var hero_col: Color = hero_palette[rng.randi_range(0, hero_palette.size() - 1)]
			if _hollow and leaf % 3 != 0:
				continue
			if _flow_skip(offset_i * 9 + leaf, x, z, "flowers", "low_clear"):
				continue
			stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
			heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.33 * scale))
			heads.set_instance_color(placed, hero_col)
			placed += 1
	for spec: Dictionary in definition.stations + definition.puzzles:
		if not spec.has("at"):
			continue
		var anchor := AdventureContent.vec(spec.at)
		var bed_angles: Array[float] = [PI, 0.0]
		for bed_angle in bed_angles:
			var bed_center := Vector2(anchor.x + cos(bed_angle) * 4.9, anchor.z + sin(bed_angle) * 4.9)
			for leaf in 5:
				var angle := rng.randf_range(0, TAU)
				var spread := rng.randf_range(0.15, 0.9)
				var x := bed_center.x + cos(angle) * spread
				var z := bed_center.y + sin(angle) * spread
				var sy := _ground(x, z)
				if sy == INF:
					continue
				var at := Vector3(x, sy, z)
				var scale := rng.randf_range(1.0, 1.4)
				var yaw := rng.randf_range(0, TAU)
				var station_palette := [Color("#fff2c7"), Color("#ff9fc2"), Color("#c9b4ff"), Color("#ffd18a"), Color("#a9e7ff")]
				var station_col: Color = station_palette[rng.randi_range(0, station_palette.size() - 1)]
				if _hollow and leaf % 4 != 0:
					continue
				if not _flow_cfg.is_empty() and (leaf >= int(_flow_cfg.get("bed_leaves", 5)) or _route_near(x, z, "low_clear")):
					continue
				stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
				heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.33 * scale))
				heads.set_instance_color(placed, station_col)
				placed += 1
	stems.visible_instance_count = placed
	heads.visible_instance_count = placed
	var stem_node := MultiMeshInstance3D.new()
	stem_node.name = "ScatterFlowerStems"
	stem_node.multimesh = stems
	stem_node.material_override = Scenery.material(Color("#5f9e4b"))
	stem_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stem_node)
	var head_node := MultiMeshInstance3D.new()
	head_node.name = "ScatterFlowerHeads"
	head_node.multimesh = heads
	head_node.material_override = _petal_material()
	head_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(head_node)


func _flower_mesh() -> ArrayMesh:
	return Scenery.flower_clump_mesh()


func _petal_material() -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 0.8
	surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	return surface


func _build_shrubs() -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = _authored_mesh("res://assets/nature/" + BUSH_FILES[rng.randi_range(0, BUSH_FILES.size() - 1)])
	multi.instance_count = 32
	var placed := 0
	for i in 32:
		var at := _spot(48.0, 8.0)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.35, 0.75)
		var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis().scaled(Vector3.ONE * scale * 100.0)
		if _hollow and (i % 3 != 0 or i >= 27):
			continue
		if _flow_skip(i, at.x, at.z, "shrubs", "route_margin"):
			continue
		multi.set_instance_transform(placed, Transform3D(basis, at + Vector3.UP * 0.02))
		placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.name = "ScatterShrubs"
	node.multimesh = multi
	add_child(node)


func _build_rocks() -> void:
	# Ground stone is authored here rather than imported: the old path laid a rock
	# GLB flat at 100x and it read as a pale grey disc repeated across every
	# island (QA-020). Boulders now stand upright, carry the island palette in
	# their vertex colours and are bedded into the ground.
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = Scenery.boulder_mesh(rng)
	multi.instance_count = 44
	var placed := 0
	for i in 30:
		var at := _spot(48.0, 6.0)
		if at == Vector3(INF, INF, INF):
			continue
		var size := rng.randf_range(0.42, 1.05)
		var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)) \
			* Basis(Vector3.RIGHT, rng.randf_range(-0.08, 0.08)) \
			* Basis(Vector3.FORWARD, rng.randf_range(-0.08, 0.08)) \
			* Basis().scaled(Vector3(size * rng.randf_range(0.92, 1.3), size * rng.randf_range(0.76, 1.05), size))
		if _hollow and i % 2 != 0:
			continue
		if _flow_skip(i, at.x, at.z, "rocks", "route_margin"):
			continue
		multi.set_instance_transform(placed, Transform3D(basis, at + Vector3.DOWN * 0.07))
		if size > 0.82:
			_add_rock_collision(at, 0.5 * size)
		placed += 1
	# Pebbles break the silhouette of the big stones and fill the bare ground.
	for i in 14:
		var at := _spot(40.0, 4.0)
		if at == Vector3(INF, INF, INF):
			continue
		var size := rng.randf_range(0.14, 0.28)
		var basis := Basis(Vector3.UP, rng.randf_range(0, TAU)) \
			* Basis().scaled(Vector3(size, size * rng.randf_range(0.6, 0.9), size * rng.randf_range(0.9, 1.2)))
		if _hollow and (i % 3 != 0 or i == 3 or i == 9):
			continue
		if _flow_skip(i, at.x, at.z, "rocks", "low_clear"):
			continue
		multi.set_instance_transform(placed, Transform3D(basis, at + Vector3.DOWN * 0.05))
		placed += 1
	multi.visible_instance_count = placed
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 0.94
	surface.metallic_specular = 0.08
	var node := MultiMeshInstance3D.new()
	node.name = "ScatterRocks"
	node.multimesh = multi
	node.material_override = surface
	add_child(node)


func _build_mushrooms() -> void:
	var stems := MultiMesh.new()
	stems.transform_format = MultiMesh.TRANSFORM_3D
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.035
	stem_mesh.bottom_radius = 0.055
	stem_mesh.height = 0.24
	stem_mesh.radial_segments = 6
	stems.mesh = stem_mesh
	stems.instance_count = 22
	var caps := MultiMesh.new()
	caps.transform_format = MultiMesh.TRANSFORM_3D
	caps.use_colors = true
	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 0.17
	cap_mesh.height = 0.16
	cap_mesh.radial_segments = 8
	cap_mesh.rings = 4
	caps.mesh = cap_mesh
	caps.instance_count = 22
	var placed := 0
	for i in 22:
		var at := _spot(46.0, 8.0)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.7, 1.5)
		var cap_yaw := rng.randf_range(0, TAU)
		var cap_col := Color("#e46c74").lerp(Color("#ffd3a3"), rng.randf())
		var stem_yaw := rng.randf_range(0, TAU)
		if _hollow and (i % 3 != 0 or i == 21):
			continue
		if _flow_skip(i, at.x, at.z, "mushrooms", "low_clear"):
			continue
		stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, stem_yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.12 * scale))
		caps.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, cap_yaw).scaled(Vector3(scale, scale * 0.55, scale)), at + Vector3.UP * 0.25 * scale))
		caps.set_instance_color(placed, cap_col)
		placed += 1
	stems.visible_instance_count = placed
	caps.visible_instance_count = placed
	if _discard_layers:
		return
	var stem_node := MultiMeshInstance3D.new()
	stem_node.name = "ScatterMushroomStems"
	stem_node.multimesh = stems
	stem_node.material_override = Scenery.material(Color("#f4dfbd"))
	add_child(stem_node)
	var cap_node := MultiMeshInstance3D.new()
	cap_node.name = "ScatterMushroomCaps"
	cap_node.multimesh = caps
	cap_node.material_override = _petal_material()
	add_child(cap_node)


func _build_trees() -> void:
	var variants: Array = TREE_FILES.get(zone_id, ["CommonTree_1.glb", "BirchTree_1.glb"])
	var groups := {}
	for i in 16:
		var at := _spot(44.0, 9.5)
		if at == Vector3(INF, INF, INF):
			continue
		var key: String = variants[i % variants.size()]
		var tree_scale := rng.randf_range(0.82, 1.32)
		var tree_yaw := rng.randf_range(0, TAU)
		if _flow_skip(i, at.x, at.z, "trees", "route_margin"):
			continue
		# 526: no scatter tree in the Grove's south aisle to the Sun Arch, so the
		# arch and its sockets read from the path in.
		if zone_id == "grove" and absf(at.x) < 5.6 and at.z > 16.5 and at.z < 33.5:
			continue
		if not groups.has(key):
			groups[key] = []
		groups[key].append([at, tree_scale, tree_yaw])
	# Frame the Sun Arch from the landing path. Keep its central aisle and
	# the left and right branches to the rescues clear.
	if zone_id == "grove":
		# 526: the four frame trees stand wider out so their crowns no longer sit
		# between the south path and the Sun Arch; the arch keeps its frame.
		# 700: the right-hand landing frame tree moves 2.0 m along the default
		# arrival lateral axis (0.7776, 0.6287) from (8.80, 26.00) to
		# (10.355, 27.257). At the real fresh arrival camera (cam y 3.17) it hid
		# the stand ring (0 visible px); +1.5 m still left 3 px, +1.75 m 204 px,
		# and +2.0 m reveals the full ring (325 px unlit). The -1.5/-1.75 m side
		# overlaps the 1.35 m box collider at (7.07, 25.63). This same point builds
		# the tree's trunk collider, so the collider moves with it.
		for point in [Vector2(-8.6, 26.2), Vector2(10.355, 27.257), Vector2(-8.4, 15.2), Vector2(8.9, 15.0)]:
			var key: String = variants[0]
			if not groups.has(key):
				groups[key] = []
			var y := _ground(point.x, point.y)
			if not is_finite(y):
				continue
			var at := Vector3(point.x, y, point.y)
			groups[key].append([at, 1.55, point.x * 0.23])
	# 499: solid edge frame for the five zones 493 thinned.
	if not _flow_cfg.is_empty():
		var taken: Array[Vector2] = []
		for key: String in groups:
			for entry: Array in groups[key]:
				var placed_at: Vector3 = entry[0]
				taken.append(Vector2(placed_at.x, placed_at.z))
		for child in get_children():
			var multi_node := child as MultiMeshInstance3D
			if multi_node != null and multi_node.name == "ScatterRocks" and multi_node.multimesh != null:
				for i in multi_node.multimesh.visible_instance_count:
					var origin: Vector3 = multi_node.multimesh.get_instance_transform(i).origin
					taken.append(Vector2(origin.x, origin.z))
		_edge_trees(groups, variants, taken)
	for key: String in groups:
		var entries: Array = groups[key]
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = _authored_mesh("res://assets/nature/" + key)
		multi.instance_count = entries.size()
		for i in entries.size():
			var entry: Array = entries[i]
			var at: Vector3 = entry[0]
			var scale: float = entry[1]
			var yaw: float = entry[2]
			var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI * 0.5) * Basis().scaled(Vector3.ONE * scale * 100.0)
			multi.set_instance_transform(i, Transform3D(basis, at + Vector3.UP * 0.02))
			_add_tree_collision(at, 0.34 * scale, 3.4 * scale)
		var node := MultiMeshInstance3D.new()
		node.name = "ScatterTrees_" + key.get_basename()
		node.multimesh = multi
		add_child(node)
	for i in 8:
		var at := _spot(34.0, 12.0)
		if at == Vector3(INF, INF, INF):
			continue
		var blossom := AdventureContent.color(int(definition.palette.accent)).lerp(Color("#ffc5d9"), 0.45)
		var blossom_size := rng.randf_range(0.08, 0.16)
		if _hollow and (i % 2 != 0 or i == 0):
			continue
		if _flow_skip(i, at.x, at.z, "blossoms", "route_margin"):
			continue
		var blossom_node := Scenery.orb(self, blossom_size, at + Vector3.UP * 0.08, Scenery.material(blossom, 0.15))
		blossom_node.name = "ScatterBlossom"


func _authored_mesh(path: String) -> Mesh:
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate()
	var result: Mesh = null
	for child in node.find_children("*", "MeshInstance3D", true, false):
		var item := child as MeshInstance3D
		if item.mesh:
			result = item.mesh
			break
	node.queue_free()
	return result


func _add_tree_collision(at: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	shape.position.y = height * 0.5
	body.add_child(shape)
	body.position = at
	add_child(body)
	body.add_to_group("island_solid")


func _add_rock_collision(at: Vector3, radius: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	shape.position.y = radius * 0.55
	body.add_child(shape)
	body.position = at
	add_child(body)
	body.add_to_group("island_solid")


func _build_petals() -> void:
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(0.10, 0.055)
	mesh.orientation = PlaneMesh.FACE_Y
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	surface.roughness = 0.9
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = 180
	var placed := 0
	var palette: Array[Color] = [
		AdventureContent.color(int(definition.palette.accent)),
		AdventureContent.color(int(definition.palette.leafAlt)),
		Color("#fff0c8"),
	]
	for i in 180:
		var at := _spot(34.0, 4.0)
		if at == Vector3(INF, INF, INF):
			continue
		var yaw := rng.randf_range(0, TAU)
		var petal_tint := palette[rng.randi_range(0, palette.size() - 1)]
		if _hollow and (i % 4 != 0 or i == 0 or i == 100):
			continue
		if _flow_skip(i, at.x, at.z, "petals", "low_clear"):
			continue
		multi.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * 0.012))
		multi.set_instance_color(placed, petal_tint)
		placed += 1
	multi.visible_instance_count = placed
	if _discard_layers:
		return
	var node := MultiMeshInstance3D.new()
	node.name = "ScatterPetals"
	node.multimesh = multi
	node.material_override = surface
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _build_horizon() -> void:
	var sky := AdventureContent.color(int(definition.palette.skyBottom))
	var leaf := AdventureContent.color(int(definition.palette.leaf))
	var grass := AdventureContent.color(int(definition.palette.grassB))
	# Two rings instead of one: a pale far ridge and a slightly deeper near
	# ridge. A single flat ring read as a washed band against the sky.
	# Keep the far hills in the island's own greens. Blending them halfway to the
	# sky produced the washed grey band that sat across every horizon (QA-011).
	_build_ridge_ring(24, 82.0, 104.0, -15.0, -6.0, leaf.lerp(grass, 0.16), sky, grass)
	_build_ridge_ring(20, 56.0, 74.0, -11.0, -2.5, leaf.lerp(grass, 0.34), sky, grass)


## Distant hills fade toward haze, not toward the bright sky bottom colour: a
## full blend made every ridge crown a pale grey-white band on the horizon.
func _haze_color(sky: Color, grass: Color) -> Color:
	return sky.darkened(0.16).lerp(grass, 0.22)


func _build_ridge_ring(count: int, near: float, far: float, low_y: float, high_y: float, base: Color, sky: Color, grass: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 10
	mesh.rings = 5
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = count
	for i in count:
		var angle := TAU * i / count + rng.randf_range(-0.09, 0.09)
		var distance := rng.randf_range(near, far)
		var at := Vector3(cos(angle) * distance, rng.randf_range(low_y, high_y), sin(angle) * distance)
		var scale := rng.randf_range(9.0, 17.0)
		multi.set_instance_transform(i, Transform3D(
			Basis(Vector3.UP, angle).scaled(Vector3(scale, rng.randf_range(5.0, 12.0), scale * 0.8)), at))
		multi.set_instance_color(i, base.lerp(grass, rng.randf_range(0.0, 0.3)))
	var node := MultiMeshInstance3D.new()
	node.name = "ScatterRidgeNear" if is_equal_approx(near, 56.0) else "ScatterRidgeFar"
	node.multimesh = multi
	node.material_override = _ridge_material(_haze_color(sky, grass))
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


## Fades each ridge from its palette colour at the base toward the sky colour at
## the crown so the distant silhouette reads as depth instead of a flat wall.
func _ridge_material(sky: Color) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform vec3 sky_color = vec3(0.8, 0.9, 1.0);
uniform float fade_height = 14.0;
varying vec3 tint;
varying float height;
void vertex() {
	tint = COLOR.rgb;
	height = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}
void fragment() {
	float k = clamp((height + 12.0) / fade_height, 0.0, 1.0);
			ALBEDO = mix(tint, sky_color, k * k * 0.42);
}
"""
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("sky_color", sky)
	return material


func _build_clouds() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 12
	mesh.rings = 6
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = 56
	var placed := 0
	var shade := Color("#fffdf6")
	for i in 14:
		var angle := rng.randf_range(0, TAU)
		var distance := rng.randf_range(62.0, 88.0)
		var at := Vector3(cos(angle) * distance, rng.randf_range(23.0, 34.0), sin(angle) * distance)
		var width := rng.randf_range(2.6, 4.2)
		var yaw := rng.randf_range(0, TAU)
		for lobe in 4:
			var offset := Vector3(cos(yaw + lobe * 1.7) * width * 0.42, rng.randf_range(-0.3, 0.35), sin(yaw + lobe * 1.7) * width * 0.32)
			multi.set_instance_transform(placed, Transform3D(
				Basis(Vector3.UP, yaw).scaled(Vector3(width * (0.8 if lobe else 1.0), width * rng.randf_range(0.5, 0.72), width * 0.8)), at + offset))
			multi.set_instance_color(placed, shade.lerp(AdventureContent.color(int(definition.palette.skyBottom)), rng.randf_range(0.02, 0.10)))
			placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.name = "ScatterClouds"
	node.multimesh = multi
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color(0.94, 0.89, 0.80, 0.62)
	surface.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 1.0
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override = surface
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _tree_material() -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 0.78
	return surface


func _build_fireflies() -> void:
	var at := Vector3(0, 1.2, 3.0)
	if zone_id == "meadow":
		at = Vector3(MeadowWorld.STAR_TREE_X, 1.2, MeadowWorld.STAR_TREE_Z)
	var flies := CPUParticles3D.new()
	flies.name = "ScatterFireflies"
	flies.amount = 11 if _hollow else int(_flow_cfg.get("fireflies", 30))
	flies.lifetime = 6.0
	flies.preprocess = 6.0
	flies.emitting = true
	flies.local_coords = false
	flies.position = at
	flies.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	flies.emission_sphere_radius = 5.5
	flies.direction = Vector3.UP
	flies.spread = 180.0
	flies.initial_velocity_min = 0.04
	flies.initial_velocity_max = 0.18
	flies.gravity = Vector3.ZERO
	flies.scale_amount_min = 0.5
	flies.scale_amount_max = 1.2
	flies.color = Color("#fff0a8")
	var mesh := SphereMesh.new()
	mesh.radius = 0.035
	mesh.height = 0.07
	mesh.radial_segments = 6
	mesh.rings = 3
	mesh.material = Scenery.material(Color("#fff1a6"), 2.5)
	flies.mesh = mesh
	add_child(flies)
