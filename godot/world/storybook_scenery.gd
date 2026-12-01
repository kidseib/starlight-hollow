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
	multi.instance_count = 900
	var placed := 0
	for i in 900:
		var at := _spot(54.0)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.55, 1.35)
		multi.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, rng.randf_range(0, TAU)).scaled(Vector3(scale, scale, scale)), at))
		multi.set_instance_color(placed, Color("#8fd36b").lerp(Color("#d6f59b"), rng.randf()))
		placed += 1
	multi.instance_count = placed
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
		var height := rng.randf_range(0.18, 0.30)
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
	stems.instance_count = 220
	var heads := MultiMesh.new()
	heads.transform_format = MultiMesh.TRANSFORM_3D
	heads.use_colors = true
	heads.mesh = _flower_mesh()
	heads.instance_count = 220
	var placed := 0
	for i in 220:
		var at := _spot(52.0, 5.0)
		if at == Vector3(INF, INF, INF):
			continue
		var scale := rng.randf_range(0.75, 1.35)
		var yaw := rng.randf_range(0, TAU)
		stems.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at + Vector3.UP * 0.15 * scale))
		heads.set_instance_transform(placed, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(scale, scale, scale)), at))
		var palette := [Color("#fff2c7"), Color("#ffb7cf"), Color("#cbb6ff"), Color("#ffd28b"), Color("#b9e7ff")]
		heads.set_instance_color(placed, palette[rng.randi_range(0, palette.size() - 1)])
		placed += 1
	stems.instance_count = placed
	heads.instance_count = placed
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
	multi.instance_count = placed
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
	multi.instance_count = placed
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
	stems.instance_count = placed
	caps.instance_count = placed
	var stem_node := MultiMeshInstance3D.new()
	stem_node.multimesh = stems
	stem_node.material_override = Scenery.material(Color("#f4dfbd"))
	add_child(stem_node)
	var cap_node := MultiMeshInstance3D.new()
	cap_node.multimesh = caps
	cap_node.material_override = _petal_material()
	add_child(cap_node)


func _build_trees() -> void:
	var trunk := Scenery.material(Color("#8b624f"))
	var leaf := Scenery.material(Color("#79c878"))
	var leaf_alt := Scenery.material(Color("#a9dc87"))
	var blossom := Scenery.material(Color("#ffc5d9"))
	for i in 12:
		var at := _spot(48.0, 11.0)
		if at == Vector3(INF, INF, INF):
			continue
		var tree := Node3D.new()
		add_child(tree)
		tree.position = at
		var height := rng.randf_range(2.3, 3.5)
		Scenery.column(tree, 0.24, height, Vector3(0, height * 0.5, 0), trunk, 8)
		var crown := Vector3(0, height + 0.55, 0)
		Scenery.orb(tree, rng.randf_range(1.05, 1.5), crown, leaf).scale.y = 0.82
		Scenery.orb(tree, rng.randf_range(0.72, 1.0), crown + Vector3(0.8, 0.15, 0.35), leaf_alt).scale.y = 0.78
		Scenery.orb(tree, rng.randf_range(0.62, 0.9), crown + Vector3(-0.62, -0.05, -0.35), leaf).scale.y = 0.8
		if i % 3 == 0:
			Scenery.orb(tree, 0.34, crown + Vector3(0.2, 0.7, 0.1), blossom)
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = 0.38
		cylinder.height = height
		shape.shape = cylinder
		shape.position.y = height * 0.5
		body.add_child(shape)
		tree.add_child(body)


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
