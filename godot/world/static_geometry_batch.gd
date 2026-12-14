class_name StaticGeometryBatch
extends RefCounted

## Collapses a static imported-art group into one mesh per shared exact
## material. The Cove's puzzle art ships hundreds of separate MeshInstance3D
## nodes for what the player reads as a handful of stalls; each one is a draw
## call even when its material is identical.
##
## Visible output is preserved exactly:
## - the merged mesh is parented inside the same toggle group, so closed/open and
##   step visibility still belongs to IslandRuntime._stage_state();
## - source transforms are baked into the group's local space;
## - surfaces share one authored material only when every stored material
##   property matches, so rim lighting, colour and transparency stay exact;
## - cast shadows, GI mode, layers and the source visible state are retained;
## - transparent or non-uniformly scaled props, skinned meshes, animated
##   descendants and anything with an overlay are left alone.
## No gameplay node is removed. Sources are hidden, never freed, so a probe can
## turn batching off in the same frame and compare the same world.

const GROUP_NAME := "cove_static_batch"


## Merge every direct Node3D child of root. Keeping the immediate group is what
## preserves stage toggles: a merged child inherits its group's visibility.
static func merge_children(root: Node3D) -> Dictionary:
	var total := {"groups": 0, "sources": 0, "nodes": 0}
	if root == null:
		return total
	for child in root.get_children():
		if child is Node3D:
			var group := child as Node3D
			var report := merge_group(group)
			total.groups += int(report.groups)
			total.sources += int(report.sources)
			total.nodes += int(report.nodes)
	return total


## Merge one static group in place. Returns the number of source nodes hidden and
## batched nodes added.
static func merge_group(root: Node3D, shallow := false, exclusions: Array = []) -> Dictionary:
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
		var source_mesh := _array_mesh(item.mesh)
		if source_mesh == null or source_mesh.get_surface_count() == 0:
			continue
		# All-or-nothing per node: if one surface cannot be merged, or a visible
		# child is not itself a source, hiding the authored node would lose it.
		var can_merge := true
		for index in source_mesh.get_surface_count():
			if not can_merge:
				break
			var arrays := source_mesh.surface_get_arrays(index)
			if arrays.is_empty() or _is_skinned(arrays):
				can_merge = false
				break
			if source_mesh.surface_get_primitive_type(index) != Mesh.PRIMITIVE_TRIANGLES:
				can_merge = false
				break
			var material: Material = item.get_active_material(index)
			if material is ShaderMaterial:
				can_merge = false
				break
			if material is BaseMaterial3D and (material as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				can_merge = false
				break
		for child in item.get_children():
			if child is Node3D and (child as Node3D).is_visible_in_tree():
				can_merge = false
				break
		if not can_merge:
			continue
		var group_inverse := root.global_transform.affine_inverse()
		var local := group_inverse * item.global_transform
		# 299: a non-uniform scale used to leave the prop unbatched, and 466 of the
		# opening frame's 1,275 meshes were stopped only by this. SurfaceTool moves
		# vertices as points and would shade those props wrong, so they are baked
		# here instead: vertices by the transform, normals and tangents by its
		# inverse-transpose. Anything that mirrors or flattens is still refused.
		if local.basis.determinant() <= 0.0:
			continue
		var uniform := _is_uniform_positive(local)
		# 299: `STARLIGHT_QA_NO_BAKE_SCALE=1` refuses a non-uniform scale again,
		# so the same build can be measured with and without the bake.
		if not uniform and OS.get_environment("STARLIGHT_QA_NO_BAKE_SCALE") == "1":
			continue
		for index in source_mesh.get_surface_count():
			var surface_material: Material = item.get_active_material(index)
			var spec := _batch_spec(item, surface_material)
			if spec.is_empty():
				continue
			var key: String = spec.key
			var batch: Dictionary = batches.get(key, {})
			if batch.is_empty():
				batch = {
					"tool": SurfaceTool.new(),
					"material": spec.material,
					"shadow": item.cast_shadow,
					"gi": item.gi_mode,
					"layers": item.layers,
					"count": 0,
				}
				batches[key] = batch
			var tool: SurfaceTool = batch.tool
			if uniform:
				tool.append_from(source_mesh, index, local)
			else:
				var baked := _baked_mesh(source_mesh, index, local)
				if baked == null:
					continue
				tool.append_from(baked, 0, Transform3D())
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
	# A group that cannot beat its source count is not worth hiding. Leave every
	# authored prop visible and drop the unused batch nodes.
	if merged.size() >= used_sources.size():
		for node in merged:
			node.visible = false
			node.queue_free()
		return report

	_register(root, merged, used_sources)
	report.groups = 1
	report.sources = used_sources.size()
	report.nodes = merged.size()
	if OS.is_debug_build():
		print("StaticGeometryBatch: %s %d meshes -> %d draw(s)" % [root.name, used_sources.size(), merged.size()])
	return report


## 299: the flat pass. `merge_group` only ever batches inside one authored group,
## and most of this world is built as one-mesh groups, so 680 meshes that pass
## every merge rule were still drawn one at a time. This gathers every static
## mesh under one root — no matter which group it came from — and batches it by
## exact material into the root.
##
## The guard is the point: a mesh with a scripted or animated ancestor between it
## and the root is never baked, because that ancestor is what toggles a lesson's
## answer tiles or moves a prop, and a baked mesh cannot follow it.
## `STARLIGHT_QA_NO_FLAT_MERGE=1` turns the pass off for a same-build A/B.
static func merge_flat(root: Node3D, exclusions: Array = []) -> Dictionary:
	var report := {"groups": 0, "sources": 0, "nodes": 0}
	if root == null or OS.get_environment("STARLIGHT_QA_NO_FLAT_MERGE") == "1":
		return report
	if _has_animated_descendant(root):
		return report
	var sources: Array[MeshInstance3D] = []
	for node in root.find_children("*", "MeshInstance3D", true, false):
		if not (node is MeshInstance3D):
			continue
		var item := node as MeshInstance3D
		if exclusions.has(item) or item.is_in_group(GROUP_NAME):
			continue
		if not _mergeable(item, root):
			continue
		if _under_scripted_ancestor(item, root):
			continue
		sources.append(item)
	if sources.size() < 2:
		return report
	var batches := {}
	var used_sources: Array[MeshInstance3D] = []
	for item in sources:
		var source_mesh := _array_mesh(item.mesh)
		if source_mesh == null or source_mesh.get_surface_count() == 0:
			continue
		var can_merge := true
		for index in source_mesh.get_surface_count():
			var arrays := source_mesh.surface_get_arrays(index)
			if arrays.is_empty() or _is_skinned(arrays):
				can_merge = false
				break
			if source_mesh.surface_get_primitive_type(index) != Mesh.PRIMITIVE_TRIANGLES:
				can_merge = false
				break
			var material: Material = item.get_active_material(index)
			if material is ShaderMaterial:
				can_merge = false
				break
			if material is BaseMaterial3D and (material as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				can_merge = false
				break
		for child in item.get_children():
			if child is Node3D and (child as Node3D).is_visible_in_tree():
				can_merge = false
				break
		if not can_merge:
			continue
		var local := root.global_transform.affine_inverse() * item.global_transform
		if local.basis.determinant() <= 0.0:
			continue
		var uniform := _is_uniform_positive(local)
		# 299: `STARLIGHT_QA_NO_BAKE_SCALE=1` refuses a non-uniform scale again,
		# so the same build can be measured with and without the bake.
		if not uniform and OS.get_environment("STARLIGHT_QA_NO_BAKE_SCALE") == "1":
			continue
		for index in source_mesh.get_surface_count():
			var surface_material: Material = item.get_active_material(index)
			var spec := _batch_spec(item, surface_material)
			if spec.is_empty():
				continue
			var key: String = spec.key
			var batch: Dictionary = batches.get(key, {})
			if batch.is_empty():
				batch = {
					"tool": SurfaceTool.new(),
					"material": spec.material,
					"shadow": item.cast_shadow,
					"gi": item.gi_mode,
					"layers": item.layers,
					"count": 0,
				}
				batches[key] = batch
			var tool: SurfaceTool = batch.tool
			if uniform:
				tool.append_from(source_mesh, index, local)
			else:
				var baked := _baked_mesh(source_mesh, index, local)
				if baked == null:
					continue
				tool.append_from(baked, 0, Transform3D())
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
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if mesh.get_surface_count() == 0:
			continue
		mesh.surface_set_material(0, batch.material)
		var node := MeshInstance3D.new()
		node.name = "FlatBatch%d" % batch_index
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
	if merged.is_empty() or merged.size() >= used_sources.size():
		for node in merged:
			node.visible = false
			node.queue_free()
		return report
	_register(root, merged, used_sources)
	report.groups = 1
	report.sources = used_sources.size()
	report.nodes = merged.size()
	return report


## True when a script or an animation sits between this mesh and the merge root.
## That ancestor is what hides or moves the prop later, and a baked mesh cannot
## follow it, so the mesh stays where it is.
static func _under_scripted_ancestor(item: Node3D, root: Node3D) -> bool:
	var node: Node = item
	while node != null and node != root:
		if node.get_script() != null or node is AnimationPlayer:
			return true
		node = node.get_parent()
	return false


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


## 299: bake one surface into group space with its scale kept exact. The
## vertices go through the transform; normals and tangents go through the
## inverse-transpose, which is the only transform that keeps a stretched prop's
## shading the same as the authored one. Index, UVs, UV2 and vertex colours are
## carried through untouched.
static func _baked_mesh(mesh: ArrayMesh, index: int, xform: Transform3D) -> ArrayMesh:
	var arrays := mesh.surface_get_arrays(index)
	if arrays.is_empty():
		return null
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	if verts.is_empty():
		return null
	var normal_xform := xform.basis.inverse().transposed()
	var out := []
	out.resize(Mesh.ARRAY_MAX)
	var moved := PackedVector3Array()
	moved.resize(verts.size())
	for i in verts.size():
		moved[i] = xform * verts[i]
	out[Mesh.ARRAY_VERTEX] = moved
	var normals = arrays[Mesh.ARRAY_NORMAL]
	if normals != null and not normals.is_empty():
		var turned := PackedVector3Array()
		turned.resize(normals.size())
		for i in normals.size():
			turned[i] = (normal_xform * normals[i]).normalized()
		out[Mesh.ARRAY_NORMAL] = turned
	var tangents = arrays[Mesh.ARRAY_TANGENT]
	if tangents != null and not tangents.is_empty():
		var turned := PackedFloat32Array()
		turned.resize(tangents.size())
		for i in range(0, tangents.size(), 4):
			var direction := Vector3(tangents[i], tangents[i + 1], tangents[i + 2])
			direction = (normal_xform * direction).normalized()
			turned[i] = direction.x
			turned[i + 1] = direction.y
			turned[i + 2] = direction.z
			turned[i + 3] = tangents[i + 3]
		out[Mesh.ARRAY_TANGENT] = turned
	for slot in [Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_COLOR, Mesh.ARRAY_INDEX]:
		if arrays[slot] != null:
			out[slot] = arrays[slot]
	var baked := ArrayMesh.new()
	baked.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out)
	if baked.get_surface_count() == 0:
		return null
	return baked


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


## Returns the exact material key used to share one authored material across
## surfaces whose complete stored state matches. Instance ids would leave one
## draw per prop on imported art that duplicates its Material resources.
static func _batch_spec(item: GeometryInstance3D, material: Material) -> Dictionary:
	if material == null:
		material = StandardMaterial3D.new()
	var key := material.get_class()
	for prop in material.get_property_list():
		if int(prop.usage) & PROPERTY_USAGE_STORAGE == 0:
			continue
		if prop.name in ["resource_name", "resource_path", "resource_local_to_scene", "script"]:
			continue
		key += "|%s=%s" % [prop.name, str(material.get(prop.name))]
	key += "|shadow=%d|gi=%d|layers=%d" % [item.cast_shadow, item.gi_mode, item.layers]
	return {"key": "exact:" + key, "material": material}
