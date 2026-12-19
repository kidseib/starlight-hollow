extends "res://tools/qa/qa_base.gd"

## Piece 458 geometry dump for the z-fight scanner (tools/zfight_scan_458.py).
## Opens every zone in turn and writes the real live geometry of each mesh node
## (world transform, surfaces, material state, vertices, indices), including
## MultiMesh instances (grass, flowers, pebbles, batching). Evidence tool only;
## not in the suite. The Python analyser does the geometry tests.
##
## Run: godot --headless --audio-driver Dummy --path godot \
##   --script res://tools/qa/dump_458_geometry.gd -- <out dir>

const ZONES := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	for zone in ZONES:
		if not await _go(zone):
			print("D458 FAIL zone=", zone)
			continue
		await _seconds(0.8)
		_dump_zone(zone)
	print("D458_DONE")
	_complete()


func _mat_info(mat: Material) -> Dictionary:
	var d := {"class": "none", "name": "", "path": ""}
	if mat == null:
		return d
	d["class"] = mat.get_class()
	d["name"] = mat.resource_name
	d["path"] = mat.resource_path
	if mat is BaseMaterial3D:
		var b := mat as BaseMaterial3D
		d["transparency"] = int(b.transparency)
		d["cull_mode"] = int(b.cull_mode)
		d["no_depth_test"] = b.no_depth_test
		d["shading_mode"] = int(b.shading_mode)
		d["albedo"] = [b.albedo_color.r, b.albedo_color.g, b.albedo_color.b, b.albedo_color.a]
		d["albedo_tex"] = b.albedo_texture.resource_path if b.albedo_texture != null else ""
		d["vertex_color"] = b.vertex_color_use_as_albedo
		d["alpha_scissor"] = b.alpha_scissor_threshold
		d["billboard"] = int(b.billboard_mode)
		d["shadows_disabled"] = b.disable_receive_shadows
	elif mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		d["shader"] = sm.shader.resource_path if sm.shader != null else ""
	return d


func _write_arrays(file: FileAccess, mesh: Mesh, s: int) -> Dictionary:
	var arrays: Array = mesh.surface_get_arrays(s)
	var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	# PrimitiveMesh subclasses (PlaneMesh, CylinderMesh, ...) have no
	# surface_get_primitive_type; their arrays are always triangles.
	var prim := 3
	if mesh is ArrayMesh:
		prim = int((mesh as ArrayMesh).surface_get_primitive_type(s))
	var entry := {"v_off": file.get_position(), "v_count": verts.size(), "i_count": idx.size(), "prim": prim}
	if verts.size() > 0:
		var vb: PackedByteArray = verts.to_byte_array()
		file.store_buffer(vb)
	entry["i_off"] = file.get_position()
	if idx.size() > 0:
		file.store_buffer(idx.to_byte_array())
	return entry


func _dump_zone(zone: String) -> void:
	var island: Node3D = game.island
	var bin_path: String = out_dir.path_join(zone + ".bin")
	var file := FileAccess.open(bin_path, FileAccess.WRITE)
	var nodes: Array = []
	for raw in island.find_children("*", "GeometryInstance3D", true, false):
		var node := raw as GeometryInstance3D
		if not (node is MeshInstance3D) and not (node is MultiMeshInstance3D):
			continue
		var mesh: Mesh = null
		var kind := "mesh"
		var instances: Array = []
		if node is MultiMeshInstance3D:
			var mm := (node as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null:
				continue
			mesh = mm.mesh
			kind = "multimesh"
			for i in mm.instance_count:
				var t: Transform3D = node.global_transform * mm.get_instance_transform(i)
				instances.append([t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z])
		else:
			mesh = (node as MeshInstance3D).mesh
		if mesh == null or mesh.get_surface_count() == 0:
			continue
		var t0: Transform3D = node.global_transform
		var entry := {
			"name": String(node.name),
			"path": String(island.get_path_to(node)),
			"class": node.get_class(),
			"kind": kind,
			"visible": node.is_visible_in_tree(),
			"groups": node.get_groups().map(func(g): return String(g)),
			"cast_shadow": int(node.cast_shadow),
			"xform": [t0.basis.x.x, t0.basis.x.y, t0.basis.x.z, t0.basis.y.x, t0.basis.y.y, t0.basis.y.z, t0.basis.z.x, t0.basis.z.y, t0.basis.z.z, t0.origin.x, t0.origin.y, t0.origin.z],
		}
		if kind == "multimesh":
			entry["instances"] = instances
		var surfaces: Array = []
		for s in mesh.get_surface_count():
			var arrays: Array = mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			if verts.is_empty():
				continue
			var mat: Material = null
			if node is MeshInstance3D:
				mat = node.get_active_material(s)
			else:
				mat = mesh.surface_get_material(s)
			var se: Dictionary = _write_arrays(file, mesh, s)
			se["mat"] = _mat_info(mat)
			var col = arrays[Mesh.ARRAY_COLOR]
			se["has_color"] = col != null and not (col as PackedColorArray).is_empty()
			surfaces.append(se)
		entry["surfaces"] = surfaces
		entry["mesh_path"] = mesh.resource_path
		entry["aabb"] = [mesh.get_aabb().position.x, mesh.get_aabb().position.y, mesh.get_aabb().position.z, mesh.get_aabb().size.x, mesh.get_aabb().size.y, mesh.get_aabb().size.z]
		nodes.append(entry)
	file.close()
	var manifest := {"zone": zone, "nodes": nodes}
	var jf := FileAccess.open(out_dir.path_join(zone + ".json"), FileAccess.WRITE)
	jf.store_string(JSON.stringify(manifest))
	jf.close()
	var tris := 0
	for n in nodes:
		for s in n["surfaces"]:
			tris += int(s["i_count"]) / 3
	print("D458 zone=%s nodes=%d tris=%d multimesh=%d" % [zone, nodes.size(), tris, nodes.filter(func(n): return n["kind"] == "multimesh").size()])
