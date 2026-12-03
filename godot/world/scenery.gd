class_name Scenery
extends RefCounted


static func material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.90
	result.metallic = 0.0
	result.metallic_specular = 0.06
	result.rim_enabled = true
	result.rim = 0.10
	result.rim_tint = 0.40
	if glow > 0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = glow
	return result


static func place(parent: Node3D, mesh: Mesh, at: Vector3, surface: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = surface
	parent.add_child(item)
	item.position = at
	return item


static func box(parent: Node3D, size: Vector3, at: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return place(parent, mesh, at, surface)


static func orb(parent: Node3D, radius: float, at: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	return place(parent, mesh, at, surface)


static func column(parent: Node3D, radius: float, height: float, at: Vector3, surface: Material, sides := 12) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = sides
	return place(parent, mesh, at, surface)


static func ring(parent: Node3D, radius: float, thickness: float, at: Vector3, surface: Material) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - thickness
	mesh.outer_radius = radius
	mesh.rings = 24
	mesh.ring_segments = 8
	return place(parent, mesh, at, surface)


static func picture(parent: Node3D, texture: Texture2D, width: float, at: Vector3, billboard := true) -> Sprite3D:
	var icon := Sprite3D.new()
	icon.texture = texture
	icon.pixel_size = width / texture.get_width()
	icon.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y if billboard else BaseMaterial3D.BILLBOARD_DISABLED
	icon.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	parent.add_child(icon)
	icon.position = at
	return icon


static func grass_clump_mesh(rng: RandomNumberGenerator) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in 11:
		var angle := TAU * blade / 11.0
		var direction := Vector3(cos(angle), 0, sin(angle))
		var side := Vector3(-sin(angle), 0, cos(angle)) * 0.022
		var height := rng.randf_range(0.20, 0.36)
		var base := direction * 0.05
		var mid := direction * 0.12 + Vector3.UP * height * 0.55 + side * 0.015
		var tip := direction * 0.26 + Vector3.UP * height
		tool.set_color(Color("#91b979"))
		tool.add_vertex(base - side)
		tool.set_color(Color("#91b979"))
		tool.add_vertex(base + side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#91b979"))
		tool.add_vertex(base - side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid - side)
		tool.set_color(Color("#c2dc9f"))
		tool.add_vertex(mid - side)
		tool.set_color(Color("#e1eac7"))
		tool.add_vertex(mid + side)
		tool.set_color(Color("#e1eac7"))
		tool.add_vertex(tip)
	tool.generate_normals()
	return tool.commit()


static func flower_clump_mesh() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for petal in 5:
		var angle := TAU * petal / 5.0
		var direction := Vector3(cos(angle), 0.0, sin(angle))
		var side := Vector3(-sin(angle), 0.0, cos(angle))
		var root := direction * 0.018
		var left := root + side * 0.050 + direction * 0.035
		var right := root - side * 0.050 + direction * 0.035
		var tip := direction * 0.108 + Vector3.UP * 0.014
		for vertex in [root, left, tip, root, tip, right]:
			tool.set_color(Color.WHITE)
			tool.add_vertex(vertex)
	var heart := Vector3.UP * 0.006
	for step in 6:
		var a := TAU * step / 6.0
		var b := TAU * (step + 1) / 6.0
		for vertex in [heart, Vector3(cos(b) * 0.026, 0.006, sin(b) * 0.026), Vector3(cos(a) * 0.026, 0.006, sin(a) * 0.026)]:
			tool.set_color(Color("#ffd76a"))
			tool.add_vertex(vertex)
	tool.generate_normals()
	return tool.commit()


static func restore_vertex_colors(root: Node) -> void:
	# glTF keeps the original terrain colors. Some importers omit the material flag.
	for item: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for index in item.mesh.get_surface_count():
			var surface := item.mesh.surface_get_material(index) as StandardMaterial3D
			if surface and not surface.vertex_color_use_as_albedo and item.mesh.surface_get_format(index) & Mesh.ARRAY_FORMAT_COLOR:
				var colored := surface.duplicate() as StandardMaterial3D
				colored.vertex_color_use_as_albedo = true
				item.set_surface_override_material(index, colored)

static func pastel_imported_art(root: Node, palette := {}) -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 grass_a : source_color = vec3(0.51, 0.66, 0.43);
uniform vec3 grass_b : source_color = vec3(0.35, 0.53, 0.34);
uniform vec3 grass_c : source_color = vec3(0.68, 0.78, 0.52);
uniform float brightness : hint_range(0.7, 1.15) = 1.0;
uniform sampler2D detail_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float detail_strength = 0.085;
varying vec3 color_at_vertex;
varying vec3 color_at_world;
void vertex() {
	color_at_vertex = COLOR.rgb;
	color_at_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float luma = dot(color_at_vertex, vec3(0.299, 0.587, 0.114));
	vec3 base = mix(grass_a, grass_b, smoothstep(0.16, 0.58, luma));
	base = mix(base, grass_c, smoothstep(0.52, 0.90, luma) * 0.42);
	float mottle = sin(color_at_world.x * 0.07 + 1.2) * sin(color_at_world.z * 0.055);
	mottle += sin((color_at_world.x + color_at_world.z) * 0.031) * 0.55;
	base *= 1.0 + mottle * 0.016;
	float grain = texture(detail_tex, color_at_world.xz * 0.045).r - 0.5;
	base *= 1.0 + grain * detail_strength;
	ALBEDO = base * brightness;
	ROUGHNESS = 0.98;
	SPECULAR = 0.04;
}
"""
	var terrain := ShaderMaterial.new()
	terrain.shader = shader
	terrain.set_shader_parameter("grass_a", palette.get("grassA", Color("#82a96e")))
	terrain.set_shader_parameter("grass_b", palette.get("grassB", Color("#527d60")))
	terrain.set_shader_parameter("grass_c", palette.get("grassC", Color("#b8c78a")))
	terrain.set_shader_parameter("detail_tex", load("res://assets/nature/meadow_detail.png"))
	var cache := {}
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		for index in item.mesh.get_surface_count():
			var source := item.get_active_material(index) as StandardMaterial3D
			if source == null:
				continue
			if source.vertex_color_use_as_albedo:
				item.set_surface_override_material(index, terrain)
				continue
			var key := source.get_instance_id()
			var soft: StandardMaterial3D = cache.get(key)
			if soft == null:
				soft = source.duplicate() as StandardMaterial3D
				soft.albedo_color = _quiet_color(soft.albedo_color)
				soft.roughness = maxf(soft.roughness, 0.82)
				soft.metallic_specular = minf(soft.metallic_specular, 0.18)
				if soft.emission_enabled:
					soft.emission_energy_multiplier *= 0.45
				cache[key] = soft
			item.set_surface_override_material(index, soft)


static func _quiet_color(color: Color) -> Color:
	var light := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	var quiet := color.lerp(Color(light, light, light), 0.12)
	quiet = quiet.lerp(Color(0.96, 0.95, 0.88), 0.03)
	return Color(quiet.r, quiet.g, quiet.b, color.a)
