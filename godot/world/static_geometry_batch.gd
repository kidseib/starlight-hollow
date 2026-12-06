class_name StaticGeometryBatch
extends RefCounted

## Collapses a static imported-art group into one mesh per shared shading
## material. The Cove's puzzle art ships hundreds of separate flat-coloured
## MeshInstance3D nodes for what the player reads as a handful of stalls; each
## one is a draw call even when its material is identical.
##
## Visible output is preserved exactly:
## - the merged mesh is parented inside the same toggle group, so closed/open and
##   step visibility still belongs to IslandRuntime._stage_state();
## - source transforms are baked into the group's local space;
## - surfaces share one authored material only when every stored material
##   property matches, so rim lighting, colour and transparency stay exact;
## - cast shadows, GI mode, layers and the source visible state are retained;
## - transparent, textured or non-uniformly scaled props, skinned meshes and
##   anything with an overlay are left alone.
## No gameplay node is removed. Sources are hidden, never freed, so a probe can
## turn batching off in the same frame and compare the same world.

const GROUP_NAME := "cove_static_batch"


## Merge every direct Node3D child of root. Keeping the immediate group is what
## preserves stage toggles: a merged child inherits its group's visibility.
static func merge_children(root: Node3D, bake_colors := false) -> Dictionary:
	var total := {"groups": 0, "sources": 0, "nodes": 0}
	if root == null:
		return total
	for child in root.get_children():
		if child is Node3D:
			var group := child as Node3D
			var report := merge_group(group, false, [], bake_colors)
			report = _combine(report, merge_multimesh_geometry(group, bake_colors))
			total.groups += int(report.groups)
			total.sources += int(report.sources)
			total.nodes += int(report.nodes)
	return total


## Merge one static group in place. Returns the number of source nodes hidden and
## batched nodes added.
static func merge_group(root: Node3D, shallow := false, exclusions: Array = [], bake_colors := false) -> Dictionary:
	var report := {"groups": 0, "sources": 0, "nodes": 0}
	if root == null or root.has_meta("static_batch_nodes"):
		return report
	if _has_animated_descendant(root):
		return report
	var sources: Array[MeshInstance3D] = []
	var all_meshes := root.get_children() if shallow else root.find_children("*", "MeshInstance3D", true, false)
	for node in all_meshes:
		if not (node is MeshInstance3D):
			continue
		var item := node as MeshInstance3D
		if exclusions.has(item):
			continue
		if _mergeable(item, root):
			sources.append(item)
	if sources.size() < 2:
		return report

	var batches := {}
	var used_sources: Array[MeshInstance3D] = []
	for item in sources:
		var group_inverse := root.global_transform.affine_inverse()
		var local := group_inverse * item.global_transform
		# SurfaceTool transforms vertices as points; a non-uniform scale needs the
		# inverse-transpose on normals or thin leaves turn black. Leave those
		# authored meshes in place instead of shading them wrong.
		if not _is_uniform_positive(local):
			continue
		var source_mesh := _array_mesh(item.mesh)
		if source_mesh == null:
			continue
		for index in source_mesh.get_surface_count():
			var arrays := source_mesh.surface_get_arrays(index)
			if arrays.is_empty() or _is_skinned(arrays):
				continue
			if source_mesh.surface_get_primitive_type(index) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var material: Material = item.get_active_material(index)
			var spec := _batch_spec(item, material, bake_colors)
			if spec.is_empty():
				continue
			var key: String = spec.key
			var batch: Dictionary = batches.get(key, {})
			if batch.is_empty():
				batch = {
					"tool": SurfaceTool.new(),
					"material": spec.material,
					"bake": spec.bake,
					"paint": spec.paint if spec.bake else Color.WHITE,
					"colors_used": spec.colors_used if spec.bake else false,
					"shadow": item.cast_shadow,
					"gi": item.gi_mode,
					"layers": item.layers,
					"count": 0,
				}
				batches[key] = batch
			var tool: SurfaceTool = batch.tool
			tool.append_from(source_mesh, index, local)
			batch.count += 1
			if not used_sources.has(item):
				used_sources.append(item)
	if used_sources.size() < 2:
		return report

	var merged: Array[MeshInstance3D] = []
	var batch_index := 0
	for key: String in batches:
		var batch: Dictionary = batches[key]
		var tool: SurfaceTool = batch.tool
		var arrays: Array = tool.commit_to_arrays()
		if arrays.is_empty():
			continue
		if batch.bake:
			_bake_albedo(arrays, batch.paint, batch.colors_used)
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mesh.get_surface_count() == 0:
			continue
		mesh.surface_set_material(0, batch.material)
		var node := MeshInstance3D.new()
		node.name = "StaticBatch%d" % batch_index
		node.mesh = mesh
		node.cast_shadow = batch.shadow
		node.gi_mode = batch.gi
		node.layers = batch.layers
		node.add_to_group(GROUP_NAME)
		node.set_meta("batch_source_group", String(root.name))
		node.set_meta("batch_source_count", int(batch.count))
		root.add_child(node)
		merged.append(node)
		batch_index += 1
	if merged.is_empty():
		return report

	_register(root, merged, used_sources)
	report.groups = 1
	report.sources = used_sources.size()
	report.nodes = merged.size()
	if OS.is_debug_build():
		print("StaticGeometryBatch: %s %d meshes -> %d draw(s)" % [root.name, used_sources.size(), merged.size()])
	return report


## Many stage MultiMeshes carry a different tiny mesh each (nine rim stones per
## plate, several pebble variants), so sharing one MultiMesh cannot merge them.
## Their instance geometry can still share a draw: bake every instance transform
## and instance colour into a single mesh per shading material.
static func merge_multimesh_geometry(root: Node3D, bake_colors := false) -> Dictionary:
	var report := {"groups": 0, "sources": 0, "nodes": 0}
	if root == null or _has_animated_descendant(root):
		return report
	var prepared: Array[Dictionary] = []
	var sources: Array[MultiMeshInstance3D] = []
	for node in root.find_children("*", "MultiMeshInstance3D", true, false):
		var item := node as MultiMeshInstance3D
		if item == null or item.multimesh == null or not item.visible or not _visible_to_group(item, root):
			continue
		var multimesh := item.multimesh
		if multimesh.use_custom_data or multimesh.mesh == null:
			continue
		var source_mesh := _array_mesh(multimesh.mesh)
		if source_mesh == null:
			continue
		var material: Material = item.material_override
		if material == null and source_mesh.get_surface_count() > 0:
			material = source_mesh.surface_get_material(0)
		var spec := _batch_spec(item, material, bake_colors)
		if not spec.bake:
			continue
		var valid := true
		for surface in source_mesh.get_surface_count():
			if source_mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
				valid = false
				break
			if _is_skinned(source_mesh.surface_get_arrays(surface)):
				valid = false
				break
		if not valid:
			continue
		prepared.append({"item": item, "spec": spec, "mesh": source_mesh})
		sources.append(item)
	if prepared.size() < 2:
		return report
	var keys := {}
	for entry in prepared:
		keys[String(entry.spec.key)] = true
	if keys.size() >= prepared.size():
		return report
	var batches := {}
	var used: Array[MultiMeshInstance3D] = []
	var group_inverse := root.global_transform.affine_inverse()
	for entry in prepared:
		var item: MultiMeshInstance3D = entry.item
		var spec: Dictionary = entry.spec
		var mesh: ArrayMesh = entry.mesh
		var multimesh := item.multimesh
		var count := multimesh.visible_instance_count if multimesh.visible_instance_count >= 0 else multimesh.instance_count
		if count <= 0:
			continue
		var key: String = spec.key
		var batch: Dictionary = batches.get(key, {})
		if batch.is_empty():
			batch = {"tool": SurfaceTool.new(), "material": spec.material, "shadow": item.cast_shadow,
				"gi": item.gi_mode, "layers": item.layers}
			batches[key] = batch
		var tool: SurfaceTool = batch.tool
		var base := group_inverse * item.global_transform
		for i in count:
			var xform := base * multimesh.get_instance_transform(i)
			var paint: Color = spec.paint
			if multimesh.use_colors and bool(spec.colors_used):
				paint *= multimesh.get_instance_color(i)
			for surface in mesh.get_surface_count():
				var one := SurfaceTool.new()
				one.append_from(mesh, surface, xform)
				var arrays: Array = one.commit_to_arrays()
				_bake_albedo(arrays, paint, bool(spec.colors_used))
				var temp := ArrayMesh.new()
				temp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
				tool.append_from(temp, 0, Transform3D.IDENTITY)
		used.append(item)
	if used.size() < 2 or batches.size() >= used.size():
		return report
	var merged: Array[MeshInstance3D] = []
	var index := 0
	for key: String in batches:
		var batch: Dictionary = batches[key]
		var tool: SurfaceTool = batch.tool
		var arrays: Array = tool.commit_to_arrays()
		if arrays.is_empty():
			continue
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mesh.get_surface_count() == 0:
			continue
		mesh.surface_set_material(0, batch.material)
		var node := MeshInstance3D.new()
		node.name = "StaticMultiGeometry%d" % index
		node.mesh = mesh
		node.cast_shadow = batch.shadow
		node.gi_mode = batch.gi
		node.layers = batch.layers
		node.add_to_group(GROUP_NAME)
		node.set_meta("batch_source_group", String(root.name))
		node.set_meta("batch_source_count", used.size())
		root.add_child(node)
		merged.append(node)
		index += 1
	if merged.is_empty():
		return report
	_register(root, merged, used)
	report.groups = 1
	report.sources = used.size()
	report.nodes = merged.size()
	if OS.is_debug_build():
		print("StaticGeometryBatch: %s %d multi-meshes -> %d draw(s)" % [root.name, used.size(), merged.size()])
	return report


## Turn one merged group back into authored meshes, or batching back on, without
## rebuilding the island. Used by the evidence capture for a same-world comparison.
static func set_group_enabled(root: Node3D, enabled: bool) -> void:
	if root == null or not root.has_meta("static_batch_nodes"):
		return
	for node in root.get_meta("static_batch_nodes"):
		if is_instance_valid(node):
			(node as Node3D).visible = enabled
	for item in root.get_meta("static_batch_sources"):
		if is_instance_valid(item):
			var source := item as Node3D
			if source:
				source.visible = bool(source.get_meta("static_batch_original_visible", true)) if not enabled else false


## Toggle every batch under a scene root, including actor-local batches. Used to
## measure and photograph the authored tree in the same world.
static func set_tree_enabled(root: Node3D, enabled: bool) -> void:
	if root == null:
		return
	set_group_enabled(root, enabled)
	for node in root.find_children("*", "Node3D", true, false):
		if node.has_meta("static_batch_nodes"):
			set_group_enabled(node as Node3D, enabled)


static func _is_uniform_positive(xform: Transform3D) -> bool:
	var basis := xform.basis
	var sx := basis.x.length()
	var sy := basis.y.length()
	var sz := basis.z.length()
	return basis.determinant() > 0.0 and is_equal_approx(sx, sy) and is_equal_approx(sx, sz)


static func _register(root: Node3D, nodes: Array, sources: Array) -> void:
	var old_nodes: Array = []
	var old_sources: Array = []
	if root.has_meta("static_batch_nodes"):
		old_nodes = root.get_meta("static_batch_nodes")
	if root.has_meta("static_batch_sources"):
		old_sources = root.get_meta("static_batch_sources")
	for item in sources:
		if not item.has_meta("static_batch_original_visible"):
			item.set_meta("static_batch_source", true)
			item.set_meta("static_batch_original_visible", item.visible)
		item.visible = false
		if not old_sources.has(item):
			old_sources.append(item)
	for node in nodes:
		if not old_nodes.has(node):
			old_nodes.append(node)
	root.set_meta("static_batch_nodes", old_nodes)
	root.set_meta("static_batch_sources", old_sources)


static func _combine(a: Dictionary, b: Dictionary) -> Dictionary:
	return {
		"groups": int(a.get("groups", 0)) + int(b.get("groups", 0)),
		"sources": int(a.get("sources", 0)) + int(b.get("sources", 0)),
		"nodes": int(a.get("nodes", 0)) + int(b.get("nodes", 0)),
	}


static func _has_animated_descendant(root: Node3D) -> bool:
	if root.find_children("*", "AnimationPlayer", true, false).size() > 0:
		return true
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if node.get_script() != null:
			return true
	return false


static func _mergeable(item: MeshInstance3D, root: Node3D) -> bool:
	if item == null or item.mesh == null or not item.visible:
		return false
	if item.is_queued_for_deletion() or item.skin != null:
		return false
	if item.get_script() != null or item.material_overlay != null:
		return false
	if item.top_level:
		return false
	if not _visible_to_group(item, root):
		return false
	if item.visibility_range_begin != 0.0 or item.visibility_range_end != 0.0:
		return false
	return true


static func _visible_to_group(item: Node3D, root: Node3D) -> bool:
	var node: Node = item
	while node != null and node != root:
		if node is Node3D and not (node as Node3D).visible:
			return false
		node = node.get_parent()
	return node == root


## PrimitiveMesh subclasses expose their geometry through get_mesh_arrays() and
## cannot answer ArrayMesh's surface queries. Convert them once so procedural
## wood, stone and decorative pieces batch alongside imported art.
static func _array_mesh(mesh: Mesh) -> ArrayMesh:
	if mesh is ArrayMesh:
		return mesh as ArrayMesh
	if mesh is PrimitiveMesh:
		var arrays: Array = (mesh as PrimitiveMesh).get_mesh_arrays()
		if arrays.is_empty():
			return null
		var out := ArrayMesh.new()
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		return out
	return null


static func _is_skinned(arrays: Array) -> bool:
	var bones = arrays[Mesh.ARRAY_BONES]
	return bones != null and not bones.is_empty()


## Returns {key, material, bake, paint, colors_used} for a surface, or {} when it
## cannot be merged faithfully. Flat opaque art is baked to vertex colour; every
## other material is batched only against the exact same material instance.
static func _batch_spec(item: GeometryInstance3D, material: Material, bake_colors := false) -> Dictionary:
	if material == null:
		material = StandardMaterial3D.new()
	if not bake_colors:
		# Share one authored material across every surface whose complete stored
		# state matches. Imported props often carry duplicate Material resources,
		# so instance-id keys would leave one draw per prop. Transparent surfaces
		# keep their own draw so authored sorting is unchanged.
		var exact_sm := material as StandardMaterial3D
		if exact_sm != null and exact_sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
			return {"key": "mat:" + str(material.get_instance_id()), "material": material, "bake": false}
		var exact_key := material.get_class()
		for prop in material.get_property_list():
			if int(prop.usage) & PROPERTY_USAGE_STORAGE == 0:
				continue
			if prop.name in ["resource_name", "resource_path", "resource_local_to_scene", "script"]:
				continue
			exact_key += "|%s=%s" % [prop.name, str(material.get(prop.name))]
		exact_key += "|shadow=%d|gi=%d|layers=%d" % [item.cast_shadow, item.gi_mode, item.layers]
		return {"key": "exact:" + exact_key, "material": material, "bake": false}
	var sm := material as StandardMaterial3D
	if sm == null:
		return {"key": "mat:" + str(material.get_instance_id()), "material": material, "bake": false}
	if sm.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		return {"key": "mat:" + str(sm.get_instance_id()), "material": sm, "bake": false}
	if _uses_texture(sm):
		return {"key": "mat:" + str(sm.get_instance_id()), "material": sm, "bake": false}
	if sm.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
		return {"key": "mat:" + str(sm.get_instance_id()), "material": sm, "bake": false}
	var state := {
		"shading": sm.shading_mode,
		"cull": sm.cull_mode,
		"diffuse": sm.diffuse_mode,
		"specular": sm.specular_mode,
		"roughness": sm.roughness,
		"metallic": sm.metallic,
		"metallic_specular": sm.metallic_specular,
		"emission": sm.emission_enabled,
		"emission_color": sm.emission,
		"emission_energy": sm.emission_energy_multiplier,
		"rim": sm.rim_enabled,
		"rim_amount": sm.rim,
		"rim_tint": sm.rim_tint,
		"clearcoat": sm.clearcoat_enabled,
		"clearcoat_amount": sm.clearcoat,
		"clearcoat_roughness": sm.clearcoat_roughness,
		"anisotropy": sm.anisotropy_enabled,
		"anisotropy_amount": sm.anisotropy,
		"ao": sm.ao_enabled,
		"heightmap": sm.heightmap_enabled,
		"depth_draw": sm.depth_draw_mode,
		"no_depth_test": sm.no_depth_test,
		"no_shadow_receive": sm.disable_receive_shadows,
		"vertex_srgb": sm.vertex_color_is_srgb,
		"shadow": item.cast_shadow,
		"gi": item.gi_mode,
		"layers": item.layers,
		"priority": sm.render_priority,
		"alpha_scissor": sm.alpha_scissor_threshold,
		"alpha_aa": sm.alpha_antialiasing_mode,
	}
	var out := sm.duplicate() as StandardMaterial3D
	out.albedo_color = Color.WHITE
	out.albedo_texture = null
	out.vertex_color_use_as_albedo = true
	# The authored albedo is already the linear value the shader wants; treating
	# the baked colour as sRGB would darken every merged leaf and post.
	out.vertex_color_is_srgb = false
	return {
		"key": "bake:" + str(state),
		"material": out,
		"bake": true,
		"paint": sm.albedo_color,
		"colors_used": sm.vertex_color_use_as_albedo,
	}


static func _uses_texture(sm: StandardMaterial3D) -> bool:
	if sm.albedo_texture != null or sm.emission_texture != null:
		return true
	if sm.normal_enabled or sm.ao_enabled or sm.heightmap_enabled:
		return true
	if sm.rim_texture != null or sm.clearcoat_texture != null or sm.anisotropy_flowmap != null:
		return true
	return false


## Multiply the authored albedo into vertex colours so one white material can
## draw every flat surface exactly as it was.
static func _bake_albedo(arrays: Array, paint: Color, colors_used: bool) -> void:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var count := vertices.size()
	if count == 0:
		return
	var colors := PackedColorArray()
	if arrays[Mesh.ARRAY_COLOR] != null:
		colors = arrays[Mesh.ARRAY_COLOR]
	if colors.size() == count and colors_used:
		for i in count:
			colors[i] = paint * colors[i]
	elif colors.size() == 0:
		colors.resize(count)
		colors.fill(paint)
	else:
		for i in count:
			colors[i] = paint
	arrays[Mesh.ARRAY_COLOR] = colors
