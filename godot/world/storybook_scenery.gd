class_name StorybookScenery
extends Node3D

## Adds the soft, readable scenery layer that the imported blockout does not carry:
## rounded trees, instanced grass and flowers, shrubs, stones, mushrooms and fireflies.
## Everything is deterministic per zone and avoids authored stations, portals and secrets.

var zone_id: String
var definition: Dictionary
var terrain: Node3D
var exclusions: Array[Vector4] = []
var rng := RandomNumberGenerator.new()


func setup(id: String, data: Dictionary, landscape: Node3D, blockers: Array[Vector4]) -> void:
	zone_id = id
	definition = data
	terrain = landscape
	exclusions = blockers
	rng.seed = hash(id)


func _ready() -> void:
	await get_tree().physics_frame
	_hide_flat_scatter()
	_build_grass()
	_build_flowers()
	_build_shrubs()
	_build_rocks()
	_build_mushrooms()
	_build_trees()
	_build_petals()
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


func _ground(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else INF


func _blocked(x: float, z: float) -> bool:
	for area in exclusions:
		if Vector2(x - area.x, z - area.y).length() < area.z:
			return true
	return false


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
	var mesh := _grass_mesh()
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color("#9bd96b")
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 0.92
	surface.cull_mode = BaseMaterial3D.CULL_DISABLED
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = 2600
	var placed := 0
	for i in 2600:
		var at := _spot(36.0, 2.6)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.55, 1.35)
		multi.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(scale, scale, scale)), at))
		multi.set_instance_color(placed, Color("#8fd36b").lerp(Color("#d6f59b"), rng.randf()))
		placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = surface
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _grass_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in 7:
		var angle := TAU * blade / 7.0
		var direction := Vector3(cos(angle), 0, sin(angle))
		var side := Vector3(-sin(angle), 0, cos(angle)) * 0.035
		var height := rng.randf_range(0.26, 0.44)
		var base := direction * 0.06
		var mid := direction * 0.14 + Vector3.UP * height * 0.55 + side * 0.025
		var tip := direction * 0.23 + Vector3.UP * height
		tool.set_color(Color("#b9e39c"))
		tool.add_vertex(base - side)
		tool.set_color(Color("#b9e39c"))
		tool.add_vertex(base + side)
		tool.set_color(Color("#e8ffd2"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#b9e39c"))
		tool.add_vertex(base - side)
		tool.set_color(Color("#e8ffd2"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#e8ffd2"))
		tool.add_vertex(mid - side)
		tool.set_color(Color("#e8ffd2"))
		tool.add_vertex(mid - side)
		tool.set_color(Color("#ffffff"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#ffffff"))
		tool.add_vertex(tip)
	tool.generate_normals()
	return tool.commit()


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
	heads.mesh = _flower_head_mesh()
	heads.instance_count = 1200
	var placed := 0
	for i in 720:
		var at := _spot(30.0, 3.6)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(1.2, 1.7)
		var yaw := rng.randf_range(0, TAU)
		stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
		heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale * 0.72, scale)), at + Vector3.UP * 0.33 * scale))
		var petal_palette := [Color("#fff2c7"), Color("#ffb7cf"), Color("#cbb6ff"), Color("#ffd28b"), Color("#b9e7ff")]
		heads.set_instance_color(placed, petal_palette[rng.randi_range(0, petal_palette.size() - 1)])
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
			var scale := rng.randf_range(1.8, 2.6)
			var yaw := rng.randf_range(0, TAU)
			stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
			heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale * 0.72, scale)), at + Vector3.UP * 0.33 * scale))
			var petal_palette := [Color("#fff2c7"), Color("#ffb7cf"), Color("#cbb6ff"), Color("#ffd28b"), Color("#b9e7ff"), Color("#ff9fb2")]
			heads.set_instance_color(placed, petal_palette[rng.randi_range(0, petal_palette.size() - 1)])
			placed += 1
	var hero_offsets: Array[Vector2] = [
		Vector2(5.2, 4.4), Vector2(-5.4, 5.0), Vector2(6.4, -4.8),
		Vector2(-6.2, -4.2), Vector2(1.2, 7.6), Vector2(-1.4, -7.8),
	]
	for offset in hero_offsets:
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
			var scale := rng.randf_range(1.8, 2.4)
			var yaw := rng.randf_range(0, TAU)
			stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
			heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale * 0.72, scale)), at + Vector3.UP * 0.33 * scale))
			var hero_palette := [Color("#fff2c7"), Color("#ff9fc2"), Color("#c9b4ff"), Color("#ffd18a"), Color("#a9e7ff")]
			heads.set_instance_color(placed, hero_palette[rng.randi_range(0, hero_palette.size() - 1)])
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
				var scale := rng.randf_range(1.4, 2.0)
				var yaw := rng.randf_range(0, TAU)
				stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
				heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale * 0.72, scale)), at + Vector3.UP * 0.33 * scale))
				var station_palette := [Color("#fff2c7"), Color("#ff9fc2"), Color("#c9b4ff"), Color("#ffd18a"), Color("#a9e7ff")]
				heads.set_instance_color(placed, station_palette[rng.randi_range(0, station_palette.size() - 1)])
				placed += 1
	stems.visible_instance_count = placed
	heads.visible_instance_count = placed
	var stem_node := MultiMeshInstance3D.new()
	stem_node.multimesh = stems
	stem_node.material_override = Scenery.material(Color("#5f9e4b"))
	stem_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(stem_node)
	var head_node := MultiMeshInstance3D.new()
	head_node.multimesh = heads
	head_node.material_override = _petal_material()
	head_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(head_node)


func _flower_head_mesh() -> SphereMesh:
	var head := SphereMesh.new()
	head.radius = 0.16
	head.height = 0.22
	head.radial_segments = 10
	head.rings = 5
	return head


func _flower_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for petal in 5:
		var angle := TAU * petal / 5.0
		var direction := Vector3(cos(angle), 0, sin(angle))
		var side := Vector3(-sin(angle), 0, cos(angle)) * 0.055
		var center := direction * 0.085 + Vector3.UP * 0.33
		tool.set_color(Color.WHITE)
		tool.add_vertex(center - side + direction * 0.035)
		tool.set_color(Color.WHITE)
		tool.add_vertex(center + side + direction * 0.035)
		tool.set_color(Color.WHITE)
		tool.add_vertex(center + direction * 0.13)
	tool.generate_normals()
	return tool.commit()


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
	multi.use_colors = true
	var mesh := SphereMesh.new()
	mesh.radius = 0.55
	mesh.height = 0.92
	mesh.radial_segments = 9
	mesh.rings = 5
	multi.mesh = mesh
	multi.instance_count = 32
	var placed := 0
	for i in 32:
		var at := _spot(48.0, 8.0)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.7, 1.5)
		multi.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(scale * 1.2, scale, scale * 1.2)), at + Vector3.UP * 0.35 * scale))
		multi.set_instance_color(placed, Color("#4f9b57").lerp(Color("#9bd36a"), rng.randf()))
		placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = _petal_material()
	add_child(node)


func _build_rocks() -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	var mesh := SphereMesh.new()
	mesh.radius = 0.45
	mesh.height = 0.7
	mesh.radial_segments = 6
	mesh.rings = 3
	multi.mesh = mesh
	multi.instance_count = 34
	var placed := 0
	for i in 34:
		var at := _spot(50.0, 7.0)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.5, 1.6)
		multi.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(scale, scale * 0.7, scale)), at + Vector3.UP * 0.12 * scale))
		multi.set_instance_color(placed, Color("#7d789b").lerp(Color("#c4b9d6"), rng.randf()))
		placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = _petal_material()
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
		stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.12 * scale))
		caps.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(scale, scale * 0.55, scale)), at + Vector3.UP * 0.25 * scale))
		caps.set_instance_color(placed, Color("#e46c74").lerp(Color("#ffd3a3"), rng.randf()))
		placed += 1
	stems.visible_instance_count = placed
	caps.visible_instance_count = placed
	var stem_node := MultiMeshInstance3D.new()
	stem_node.multimesh = stems
	stem_node.material_override = Scenery.material(Color("#f4dfbd"))
	add_child(stem_node)
	var cap_node := MultiMeshInstance3D.new()
	cap_node.multimesh = caps
	cap_node.material_override = _petal_material()
	add_child(cap_node)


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
		multi.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * 0.012))
		multi.set_instance_color(placed, palette[rng.randi_range(0, palette.size() - 1)])
		placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = surface
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _build_horizon() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	mesh.radial_segments = 10
	mesh.rings = 5
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = mesh
	multi.instance_count = 26
	var placed := 0
	var base := AdventureContent.color(int(definition.palette.leaf)).darkened(0.30)
	for i in 26:
		var angle := TAU * i / 26.0 + rng.randf_range(-0.08, 0.08)
		var distance := rng.randf_range(56.0, 82.0)
		var at := Vector3(cos(angle) * distance, rng.randf_range(-10.0, -2.0), sin(angle) * distance)
		var scale := rng.randf_range(7.0, 15.0)
		multi.set_instance_transform(placed, Transform3D(
			Basis(Vector3.UP, angle).scaled(Vector3(scale, rng.randf_range(3.5, 8.0), scale * 0.8)), at))
		multi.set_instance_color(placed, base.lerp(AdventureContent.color(int(definition.palette.grassB)), rng.randf_range(0.0, 0.55)))
		placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 1.0
	node.material_override = surface
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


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
	multi.instance_count = 78
	var placed := 0
	var shade := Color("#fff7e8")
	for i in 26:
		var angle := rng.randf_range(0, TAU)
		var distance := rng.randf_range(52.0, 78.0)
		var at := Vector3(cos(angle) * distance, rng.randf_range(21.0, 32.0), sin(angle) * distance)
		var width := rng.randf_range(3.0, 6.2)
		var yaw := rng.randf_range(0, TAU)
		for lobe in 3:
			var offset := Vector3(cos(yaw + lobe * 2.1) * width * 0.45, 0.0, sin(yaw + lobe * 2.1) * width * 0.35)
			multi.set_instance_transform(placed, Transform3D(
				Basis(Vector3.UP, yaw).scaled(Vector3(width * (0.75 if lobe else 1.0), rng.randf_range(0.65, 1.15), width * 0.62)), at + offset))
			multi.set_instance_color(placed, shade.lerp(AdventureContent.color(int(definition.palette.skyBottom)), rng.randf_range(0.0, 0.18)))
			placed += 1
	multi.visible_instance_count = placed
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 1.0
	surface.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	surface.emission_enabled = true
	surface.emission = Color("#fff1d8")
	surface.emission_energy_multiplier = 0.12
	node.material_override = surface
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _build_trees() -> void:
	var specs: Array[Dictionary] = []
	for i in 16:
		var at := _spot(44.0, 11.0)
		if at == Vector3(INF, INF, INF):
			continue
		specs.append({"at": at, "hero": false})
	for i in 10:
		var at := _spot(29.0, 11.5)
		if at == Vector3(INF, INF, INF):
			continue
		specs.append({"at": at, "hero": true})

	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.20
	trunk_mesh.bottom_radius = 0.33
	trunk_mesh.height = 3.2
	trunk_mesh.radial_segments = 8
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.0
	crown_mesh.height = 2.0
	crown_mesh.radial_segments = 14
	crown_mesh.rings = 7
	var trunk_multi := MultiMesh.new()
	trunk_multi.transform_format = MultiMesh.TRANSFORM_3D
	trunk_multi.use_colors = true
	trunk_multi.mesh = trunk_mesh
	trunk_multi.instance_count = specs.size()
	var crown_multi := MultiMesh.new()
	crown_multi.transform_format = MultiMesh.TRANSFORM_3D
	crown_multi.use_colors = true
	crown_multi.mesh = crown_mesh
	crown_multi.instance_count = specs.size() * 3
	var trunk_color := AdventureContent.color(int(definition.palette.trunk))
	var leaf := AdventureContent.color(int(definition.palette.leaf))
	var leaf_alt := AdventureContent.color(int(definition.palette.leafAlt))
	var blossom := AdventureContent.color(int(definition.palette.accent)).lerp(Color("#ffc5d9"), 0.45)
	var crown_at := 0
	for index in specs.size():
		var spec: Dictionary = specs[index]
		var at: Vector3 = spec.at
		var scale := rng.randf_range(0.82, 1.22)
		var height := rng.randf_range(2.5, 4.2)
		var yaw := rng.randf_range(0, TAU)
		var trunk_basis := Basis(Vector3.UP, yaw).scaled(Vector3(scale, height / 3.2, scale))
		trunk_multi.set_instance_transform(index, Transform3D(trunk_basis, at + Vector3.UP * height * 0.5))
		trunk_multi.set_instance_color(index, trunk_color.lerp(Color("#6f4a3d"), rng.randf_range(0.0, 0.3)))
		var crown := at + Vector3.UP * (height + 0.45 * scale)
		var colors: Array[Color] = [leaf, leaf_alt, leaf.lerp(Color("#ffe3a0"), 0.12)]
		var offsets: Array[Vector3] = [
			Vector3.ZERO,
			Vector3(0.72, 0.05, 0.30) * scale,
			Vector3(-0.58, -0.04, -0.30) * scale,
		]
		var radii: Array[float] = [1.25, 0.86, 0.74]
		for j in 3:
			var basis := Basis(Vector3.UP, yaw + j * 1.7).scaled(Vector3(radii[j] * scale, radii[j] * scale * 0.78, radii[j] * scale))
			crown_multi.set_instance_transform(crown_at, Transform3D(basis, crown + offsets[j]))
			crown_multi.set_instance_color(crown_at, colors[j].lerp(blossom, 0.12 if spec.hero and j == 0 else 0.0))
			crown_at += 1
		if spec.hero:
			var body := StaticBody3D.new()
			body.collision_layer = 1
			body.collision_mask = 0
			var shape := CollisionShape3D.new()
			var cylinder := CylinderShape3D.new()
			cylinder.radius = 0.38 * scale
			cylinder.height = height
			shape.shape = cylinder
			shape.position.y = height * 0.5
			body.add_child(shape)
			add_child(body)
			body.position = at
	var trunk_node := MultiMeshInstance3D.new()
	trunk_node.multimesh = trunk_multi
	trunk_node.material_override = _tree_material()
	add_child(trunk_node)
	var crown_node := MultiMeshInstance3D.new()
	crown_node.multimesh = crown_multi
	crown_node.material_override = _tree_material()
	add_child(crown_node)
	for i in 8:
		var at := _spot(34.0, 12.0)
		if at == Vector3(INF, INF, INF):
			continue
		Scenery.orb(self, rng.randf_range(0.08, 0.16), at + Vector3.UP * 0.08, Scenery.material(blossom, 0.15))


func _tree_material() -> StandardMaterial3D:
	var surface := StandardMaterial3D.new()
	surface.albedo_color = Color.WHITE
	surface.vertex_color_use_as_albedo = true
	surface.roughness = 0.78
	return surface


func _build_fireflies() -> void:
	var at := Vector3(0, 1.2, 3.0)
	if zone_id == "meadow":
		at = Vector3(0, 1.2, 4.0)
	var flies := CPUParticles3D.new()
	flies.amount = 30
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
