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

const PATHS := [
	[Vector2(0, 34), Vector2(1.2, 31), Vector2(0.2, 28), Vector2(-2.2, 25), Vector2(-3.2, 22), Vector2(-2.4, 19), Vector2(0.8, 17), Vector2(1.8, 14), Vector2(1.1, 11), Vector2(0, 8), Vector2(0, 5)],
	[Vector2(-3.2, 22), Vector2(-7, 22), Vector2(-10.5, 20.5), Vector2(-13, 20)],
	[Vector2(-2.4, 19), Vector2(2.5, 20), Vector2(6.5, 20.5), Vector2(10, 20), Vector2(13, 20)],
	[Vector2(-3, 19), Vector2(-7, 15), Vector2(-11, 10), Vector2(-15, 5), Vector2(-20, 0), Vector2(-25, -7), Vector2(-30, -16)],
	[Vector2(0, 5), Vector2(1.5, 0), Vector2(0.5, -7), Vector2(0, -16), Vector2(0, -25), Vector2(0, -36), Vector2(0, -42)],
	[Vector2(2, 5), Vector2(7, 2), Vector2(13, -3), Vector2(19, -8), Vector2(25, -12), Vector2(30, -16)],
	[Vector2(13, 20), Vector2(19, 18), Vector2(25, 16), Vector2(31, 15), Vector2(40, 14)],
	[Vector2(-13, 20), Vector2(-20, 17), Vector2(-28, 15), Vector2(-35, 14), Vector2(-40, 14)],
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
	_scatter_grass()
	_scatter_flowers()
	_plant_trees()
	_build_star_tree()
	_build_pond_bridge()
	_build_landmarks()
	# Sky is kept clean; cloud cards read as smudges in this painterly palette.
	_build_wildlife()
	_build_lights()


func set_active(active: bool) -> void:
	visible = active
	for body in find_children("*", "StaticBody3D", true, false):
		body.collision_layer = 1 if active else 0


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
		var pad := _add_scene("res://assets/nature/Lilypad.glb", at, 1.2 + rng.randf() * 0.8, rng.randf() * TAU, false)
		pad.scale.y = 0.2
	for i in 24:
		var angle := rng.randf() * TAU
		var radius := 6.4 + rng.randf() * 2.0
		var at := Vector3(-16.0 + cos(angle) * radius, 0, 8.0 + sin(angle) * radius * 0.75)
		var reed := _add_scene("res://assets/nature/Plant_4.glb", at, 1.0 + rng.randf() * 1.1, rng.randf() * TAU)
		reed.scale.y *= 1.8


func _scatter_grass() -> void:
	var mesh := _first_mesh("res://assets/nature/Grass.glb")
	if mesh == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	for i in 5200:
		var x := rng.randf_range(-52, 52)
		var z := rng.randf_range(-52, 52)
		if is_on_path(x, z, 0.3):
			continue
		if Vector2(x + 16, (z - 8) / 0.74).length() < 8.0:
			continue
		if Vector2(x, z).length() > 56.0:
			continue
		var s := rng.randf_range(0.55, 1.3)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s * rng.randf_range(0.8, 1.4), s))
		transforms.append(Transform3D(basis, Vector3(x, height_at(x, z) + 0.02, z)))
		colors.append(Color(0.72 + rng.randf() * 0.2, 0.85 + rng.randf() * 0.12, 0.54 + rng.randf() * 0.15))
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
	var mesh := _first_mesh("res://assets/nature/Flowers.glb")
	if mesh == null:
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = mesh
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	var palette := [Color("#ffd86c"), Color("#ff9eb5"), Color("#a8d8ff"), Color("#f3e7ff"), Color("#ffb86e")]
	for i in 420:
		var x := rng.randf_range(-38, 38)
		var z := rng.randf_range(-28, 36)
		if is_on_path(x, z, 0.8) or Vector2(x + 16, (z - 8) / 0.74).length() < 8.0:
			continue
		var s := rng.randf_range(0.5, 1.05)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s))
		transforms.append(Transform3D(basis, Vector3(x, height_at(x, z) + 0.02, z)))
		colors.append(palette[rng.randi() % palette.size()])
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
		[-7.2, 11.5, "willow", 1.6, 0.6], [8.5, 9.8, "common3", 1.35, 2.4],
		[-22.0, 19.5, "common5", 1.8, 1.4], [24.0, 20.5, "birch", 1.5, 2.8],
		[-27.0, 7.0, "pine", 1.7, 0.5], [28.5, 5.5, "pine4", 1.55, 1.8],
		[-36.0, -4.0, "willow3", 1.7, 2.3], [36.0, -2.0, "common2", 1.8, 0.9],
		[-14.0, -15.0, "birch3", 1.5, 1.7], [14.0, -18.0, "common5", 1.6, 2.0],
		[-25.0, -25.0, "pine", 1.9, 0.2], [25.0, -27.0, "willow", 1.7, 1.3],
		[-42.0, 24.0, "common", 2.0, 2.5], [42.0, 22.0, "birch", 1.8, 1.0],
		[-44.0, -20.0, "pine4", 2.1, 0.4], [44.0, -22.0, "common3", 1.9, 2.1],
		[-6.0, 42.0, "birch", 1.9, 1.2], [8.0, 43.0, "common2", 1.8, 2.7],
		[-30.0, 34.0, "common5", 2.1, 0.8], [30.0, 35.0, "birch3", 2.0, 1.9],
		[-48.0, 6.0, "willow3", 2.0, 2.1], [48.0, 8.0, "pine", 2.0, 0.3],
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


func _build_star_tree() -> void:
	star_tree = _add_scene("res://assets/nature/Willow_2.glb", Vector3(0, 0, 4), 5.1, 0.18)
	if star_tree == null:
		return
	_add_tree_collision(star_tree, 1.45, 5.0)
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color("#6b4632")
	bark.roughness = 0.95
	var leaf := StandardMaterial3D.new()
	leaf.albedo_color = Color("#3e7d4f")
	leaf.roughness = 0.9
	# Root buttresses give the landmark a grounded, ancient silhouette.
	for i in 7:
		var angle := TAU * i / 7.0
		var root := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.18
		mesh.bottom_radius = 0.52
		mesh.height = 2.5
		mesh.radial_segments = 12
		root.mesh = mesh
		root.material_override = bark
		root.position = Vector3(cos(angle) * 1.05, 0.55, 4.0 + sin(angle) * 1.05)
		root.rotation = Vector3(sin(angle) * 0.28, angle, -cos(angle) * 0.28)
		add_child(root)
	var knot := MeshInstance3D.new()
	var knot_mesh := SphereMesh.new()
	knot_mesh.radius = 0.65
	knot_mesh.height = 1.2
	knot_mesh.radial_segments = 24
	knot_mesh.rings = 12
	knot.mesh = knot_mesh
	knot.material_override = StandardMaterial3D.new()
	knot.material_override.albedo_color = Color("#3a2a2a")
	knot.position = Vector3(0, 3.2, 5.45)
	knot.scale = Vector3(1.0, 1.2, 0.38)
	add_child(knot)
	var glow := MeshInstance3D.new()
	var glow_mesh := SphereMesh.new()
	glow_mesh.radius = 0.34
	glow_mesh.height = 0.68
	glow_mesh.radial_segments = 20
	glow_mesh.rings = 10
	glow.mesh = glow_mesh
	var glow_mat := StandardMaterial3D.new()
	glow_mat.albedo_color = Color("#ffd88a")
	glow_mat.emission_enabled = true
	glow_mat.emission = Color("#ffbd62")
	glow_mat.emission_energy_multiplier = 2.4
	glow.material_override = glow_mat
	glow.position = Vector3(0, 3.2, 5.8)
	add_child(glow)
	var rune := TorusMesh.new()
	rune.inner_radius = 1.65
	rune.outer_radius = 1.75
	rune.rings = 48
	rune.ring_segments = 12
	var rune_node := MeshInstance3D.new()
	rune_node.mesh = rune
	var rune_mat := StandardMaterial3D.new()
	rune_mat.albedo_color = Color("#ffe6a3")
	rune_mat.emission_enabled = true
	rune_mat.emission = Color("#ffcb6f")
	rune_mat.emission_energy_multiplier = 1.1
	rune_node.material_override = rune_mat
	rune_node.position = Vector3(0, 4.9, 4.0)
	rune_node.rotation.x = PI / 2
	add_child(rune_node)
	# A quiet breathing light around the base makes the landmark readable at distance.
	tree_light = OmniLight3D.new()
	tree_light.light_color = Color("#ffd18a")
	tree_light.light_energy = 1.4
	tree_light.omni_range = 16.0
	tree_light.position = Vector3(0, 3.0, 6.0)
	add_child(tree_light)


func _build_pond_bridge() -> void:
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color("#8f5c3e")
	wood.roughness = 0.9
	for i in 13:
		var plank := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.58, 0.14, 4.6)
		plank.mesh = box
		plank.material_override = wood
		plank.position = Vector3(-22.0 + i * 0.62, WATER_LEVEL + 0.38, 8.0)
		add_child(plank)
	for side in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(8.0, 0.16, 0.16)
		rail.mesh = box
		rail.material_override = wood
		rail.position = Vector3(-18.2, WATER_LEVEL + 1.1, 8.0 + side * 1.85)
		add_child(rail)
		for i in 5:
			var post := MeshInstance3D.new()
			var p := BoxMesh.new()
			p.size = Vector3(0.18, 1.25, 0.18)
			post.mesh = p
			post.material_override = wood
			post.position = Vector3(-22.0 + i * 1.9, WATER_LEVEL + 0.62, 8.0 + side * 1.85)
			add_child(post)


func _build_landmarks() -> void:
	var stone := StandardMaterial3D.new()
	stone.albedo_color = Color("#807c8d")
	stone.roughness = 0.92
	# The Grove gate gets a ring of standing stones so it reads as a destination.
	var gate := Vector3(-30, 0, -16)
	for i in 7:
		var angle := TAU * i / 7.0
		var at := gate + Vector3(cos(angle) * 4.3, 0, sin(angle) * 4.3)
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
			cloud.modulate = Color(1, 1, 1, 0.32)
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
	glade.light_energy = 1.0
	glade.omni_range = 22.0
	glade.position = Vector3(0, 3.2, 16)
	add_child(glade)
	var pond := OmniLight3D.new()
	pond.light_color = Color("#9edcff")
	pond.light_energy = 0.8
	pond.omni_range = 12.0
	pond.position = Vector3(-16, 0.2, 8)
	add_child(pond)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-22, 145, 0)
	fill.light_color = Color("#b8d8ff")
	fill.light_energy = 0.22
	fill.shadow_enabled = false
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
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	shape.position.y = height * 0.5
	body.add_child(shape)
	node.add_child(body)


func _add_rock_collision(node: Node3D, radius: float) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	shape.shape = sphere
	shape.position.y = radius * 0.5
	body.add_child(shape)
	node.add_child(body)
