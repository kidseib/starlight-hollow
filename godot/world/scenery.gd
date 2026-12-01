class_name Scenery
extends RefCounted


static func material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.65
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
