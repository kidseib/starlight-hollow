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


static func restore_vertex_colors(root: Node) -> void:
	# glTF keeps the original terrain colors. Some importers omit the material flag.
	for item: MeshInstance3D in root.find_children("*", "MeshInstance3D", true, false):
		for index in item.mesh.get_surface_count():
			var surface := item.mesh.surface_get_material(index) as StandardMaterial3D
			if surface and not surface.vertex_color_use_as_albedo and item.mesh.surface_get_format(index) & Mesh.ARRAY_FORMAT_COLOR:
				var colored := surface.duplicate() as StandardMaterial3D
				colored.vertex_color_use_as_albedo = true
				item.set_surface_override_material(index, colored)

static func pastel_imported_art(root: Node) -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform float saturation : hint_range(0.0, 1.0) = 0.72;
uniform float brightness : hint_range(0.6, 1.2) = 0.91;
uniform vec4 tint : source_color = vec4(0.95, 0.98, 0.88, 1.0);
uniform sampler2D detail_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform float detail_strength = 0.16;
varying vec3 color_at_vertex;
varying vec3 color_at_world;
void vertex() {
	color_at_vertex = COLOR.rgb;
	color_at_world = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec3 base = max(color_at_vertex * tint.rgb, vec3(0.0));
	float light = dot(base, vec3(0.299, 0.587, 0.114));
	base = mix(vec3(light), base, saturation) * brightness;
	float mottle = sin(color_at_world.x * 0.21) * sin(color_at_world.z * 0.17);
	ALBEDO = base * (0.965 + mottle * 0.035);
	ROUGHNESS = 0.94;
	SPECULAR = 0.14;
}
"""
	var terrain := ShaderMaterial.new()
	terrain.shader = shader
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
				soft.roughness = maxf(soft.roughness, 0.78)
				soft.metallic_specular = minf(soft.metallic_specular, 0.25)
				if soft.emission_enabled:
					soft.emission_energy_multiplier *= 0.55
				cache[key] = soft
			item.set_surface_override_material(index, soft)


static func _quiet_color(color: Color) -> Color:
	var light := color.r * 0.299 + color.g * 0.587 + color.b * 0.114
	var quiet := color.lerp(Color(light, light, light), 0.12)
	quiet = quiet.lerp(Color(0.96, 0.95, 0.88), 0.03)
	return Color(quiet.r, quiet.g, quiet.b, color.a)
