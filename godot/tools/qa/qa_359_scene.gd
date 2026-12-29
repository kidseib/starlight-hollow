extends "res://tools/qa/qa_base.gd"

## Piece 359 audit: dump live Cove scene facts (new nodes, geometry classes,
## cast_shadow, lighthouse/new-prop tops, pre-existing tall meshes, sea shader
## mode/hash, environment fog/exposure). Read-only probe.

const NEW_NODES := ["CoveSea", "CoveRockShelves", "CoveSeaRocks", "CoveStrandDriftwood", "CoveStrandWeed", "CoveStrandShells", "CoveRowboat", "CoveNetPoles", "CoveJetty"]
const PROP_MM := ["CoveRockShelves", "CoveSeaRocks", "CoveStrandDriftwood", "CoveStrandWeed", "CoveStrandShells", "CoveNetPoles"]
const PROP_MESH := ["CoveRowboat", "CoveJetty"]


func _mesh_nodes(root: Node) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		out.append(root as MeshInstance3D)
	for node in root.find_children("*", "MeshInstance3D", true, false):
		out.append(node as MeshInstance3D)
	return out


func _geometry_nodes(root: Node) -> Array[GeometryInstance3D]:
	var out: Array[GeometryInstance3D] = []
	if root is GeometryInstance3D:
		out.append(root as GeometryInstance3D)
	for node in root.find_children("*", "GeometryInstance3D", true, false):
		out.append(node as GeometryInstance3D)
	return out


func _top_box(aabb: AABB, xf: Transform3D) -> float:
	var best := -INF
	for i in 8:
		var p := aabb.position + Vector3(
			aabb.size.x if (i & 1) != 0 else 0.0,
			aabb.size.y if (i & 2) != 0 else 0.0,
			aabb.size.z if (i & 4) != 0 else 0.0)
		best = maxf(best, (xf * p).y)
	return best


func _gi_top(item: GeometryInstance3D) -> float:
	if item is MeshInstance3D:
		var mi := item as MeshInstance3D
		if mi.mesh == null:
			return -INF
		return _top_box(mi.get_aabb(), mi.global_transform)
	if item is MultiMeshInstance3D:
		var mmi := item as MultiMeshInstance3D
		if mmi.multimesh == null or mmi.multimesh.mesh == null:
			return -INF
		var aabb := mmi.multimesh.mesh.get_aabb()
		var best := -INF
		for k in mmi.multimesh.instance_count:
			var xf := mmi.global_transform * mmi.multimesh.get_instance_transform(k)
			best = maxf(best, _top_box(aabb, xf))
		return best
	return -INF


func _env() -> Environment:
	var air := game.get_node_or_null("Air")
	if air is WorldEnvironment:
		return (air as WorldEnvironment).environment
	for node in game.find_children("*", "WorldEnvironment", true, false):
		if node is WorldEnvironment:
			return (node as WorldEnvironment).environment
	return null


func _sha256(path: String) -> String:
	var bytes := FileAccess.get_file_as_bytes(path)
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.5)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	if not await _go("cove"):
		_check(false, "the probe reaches the Cove")
		_allow_early_exit()
		return
	await _seconds(1.2)
	var island = game.island
	var env := _env()
	if env != null:
		print("AUD359_ENV fog_enabled=%s fog_density=%.7f fog_color=%s fog_sky=%.3f tonemap_mode=%d exposure=%.4f ambient=%.4f glow=%s ssao=%s volumetric=%s renderer=%s driver=%s" % [
			str(env.fog_enabled), env.fog_density, str(env.fog_light_color), env.fog_sky_affect,
			env.tonemap_mode, env.tonemap_exposure, env.ambient_light_energy,
			str(env.glow_enabled), str(env.ssao_enabled), str(env.volumetric_fog_enabled),
			str(RenderingServer.get_current_rendering_method()), str(RenderingServer.get_current_rendering_driver_name()),
		])
	else:
		_check(false, "WorldEnvironment found")
	print("AUD359_STORY " + str(game.hud.quality))

	var shadow_geom := 0
	var shadow_mesh := 0
	var shadow_mm := 0
	var shadow_all_off := true
	for node_name: String in NEW_NODES:
		var node := island.find_child(node_name, true, false) as Node3D
		_check(node != null, node_name + " exists")
		if node == null:
			continue
		var geom := _geometry_nodes(node)
		var local_off := not geom.is_empty()
		var instances := ""
		if node is MultiMeshInstance3D and (node as MultiMeshInstance3D).multimesh != null:
			instances = str((node as MultiMeshInstance3D).multimesh.instance_count)
		for item in geom:
			shadow_geom += 1
			if item is MultiMeshInstance3D:
				shadow_mm += 1
			elif item is MeshInstance3D:
				shadow_mesh += 1
			if item.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
				local_off = false
				shadow_all_off = false
		print("AUD359_NODE name=%s class=%s children=%d geometry=%d shadow_off=%s instances=%s" % [
			node_name, node.get_class(), node.get_child_count(), geom.size(), str(local_off), instances,
		])
		_check(local_off, node_name + " geometry cast_shadow is off")
	print("AUD359_SHADOW geometry_nodes=%d mesh_nodes=%d multimesh_nodes=%d all_shadow_off=%s" % [
		shadow_geom, shadow_mesh, shadow_mm, str(shadow_all_off),
	])
	_check(shadow_geom == 9 and shadow_mesh == 3 and shadow_mm == 6 and shadow_all_off,
		"nine new geometry nodes = 3 meshes + 6 multimeshes, all shadow off")

	var sea := island.find_child("CoveSea", true, false) as Node3D
	if sea != null:
		var sea_meshes := _mesh_nodes(sea)
		if not sea_meshes.is_empty():
			var mi := sea_meshes[0]
			var mesh := mi.mesh
			var verts := 0
			var tris := 0
			if mesh != null and mesh.get_surface_count() > 0:
				var arrays := mesh.surface_get_arrays(0)
				var v: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				verts = v.size()
				var idx = arrays[Mesh.ARRAY_INDEX]
				if idx != null and idx.size() > 0:
					tris = int(idx.size()) / 3
				else:
					tris = verts / 3
			var mat := mi.material_override
			var code := ""
			var shader_path := ""
			if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null:
				var sh := (mat as ShaderMaterial).shader
				code = sh.code
				shader_path = sh.resource_path
			elif mi.mesh != null and mesh.get_surface_count() > 0:
				var surf_mat := mesh.surface_get_material(0)
				if surf_mat is ShaderMaterial and (surf_mat as ShaderMaterial).shader != null:
					code = (surf_mat as ShaderMaterial).shader.code
					shader_path = (surf_mat as ShaderMaterial).shader.resource_path
			print("AUD359_SEA y=%.4f verts=%d tris=%d aabb=%s material=%s shader_path=%s unshaded=%s cull_disabled=%s depth_mode=%s fog_disabled=%s blend=%s alpha_code=%s discard_code=%s sin_count=%d smoothstep_count=%d shader_sha256=%s" % [
				sea.global_position.y, verts, tris, str(mesh.get_aabb() if mesh != null else AABB()),
				mat.get_class() if mat != null else "none", shader_path,
				str(code.contains("unshaded")), str(code.contains("cull_disabled")),
				str(code.contains("depth_draw_never") or code.contains("depth_test_disabled")),
				str(code.contains("fog_disabled")), str(code.contains("blend_")),
				str(code.contains("ALPHA")), str(code.contains("discard")),
				code.count("sin("), code.count("smoothstep"),
				_sha256("res://world/cove_sea.gdshader"),
			])
		else:
			_check(false, "CoveSea has a mesh node")
	else:
		_check(false, "CoveSea exists")

	var lighthouse := island.find_child("CoveLighthouse", true, false) as Node3D
	var lh_top := -INF
	if lighthouse != null:
		for item in _mesh_nodes(lighthouse):
			lh_top = maxf(lh_top, _gi_top(item))
		print("AUD359_LIGHTHOUSE pos=%.6f,%.6f,%.6f top=%.6f foot=%.6f above_foot=%.6f terrain=%.6f" % [
			lighthouse.global_position.x, lighthouse.global_position.y, lighthouse.global_position.z,
			lh_top, lighthouse.global_position.y, lh_top - lighthouse.global_position.y,
			float(island._terrain_height(lighthouse.global_position.x, lighthouse.global_position.z)),
		])
	_check(lh_top > 7.0, "lighthouse top above 7 m")

	var max_new_top := -INF
	var max_new_name := ""
	for node_name: String in PROP_MM:
		var node := island.find_child(node_name, true, false) as MultiMeshInstance3D
		if node == null:
			continue
		var t := _gi_top(node)
		if t > max_new_top:
			max_new_top = t
			max_new_name = node_name
		print("AUD359_PROP name=%s top=%.6f instances=%d" % [node_name, t, node.multimesh.instance_count if node.multimesh != null else -1])
	for node_name: String in PROP_MESH:
		var node := island.find_child(node_name, true, false) as Node3D
		if node == null:
			continue
		var t := -INF
		for item in _geometry_nodes(node):
			t = maxf(t, _gi_top(item))
		if t > max_new_top:
			max_new_top = t
			max_new_name = node_name
		print("AUD359_PROP name=%s top=%.6f" % [node_name, t])
	print("AUD359_NEWTOP max=%.6f name=%s margin=%.6f" % [max_new_top, max_new_name, lh_top - max_new_top])
	var beam = island.get("landmark_beam")
	if beam != null and beam is GeometryInstance3D:
		print("AUD359_BEAM path=%s top=%.6f visible=%s beacon_active=%s" % [
			str((beam as Node).get_path()), _gi_top(beam as GeometryInstance3D),
			str((beam as Node3D).is_visible_in_tree()), str(bool(island.get("beacon_active"))),
		])
	_check(lh_top > max_new_top + 2.0, "lighthouse taller than every new prop")

	# Pre-existing geometry above the lighthouse top (upper bound by AABB corners).
	var taller: Array = []
	for item in game.find_children("*", "GeometryInstance3D", true, false):
		if item is MeshInstance3D or item is MultiMeshInstance3D:
			var t := _gi_top(item as GeometryInstance3D)
			if t > lh_top:
				taller.append({"name": String(item.name), "cls": item.get_class(), "top": t, "vis": (item as Node3D).is_visible_in_tree()})
	taller.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a.top) > float(b.top))
	print("AUD359_TALLER count=%d" % taller.size())
	for i in taller.size():
		var e: Dictionary = taller[i]
		print("AUD359_TALLER_ITEM i=%d name=%s class=%s top=%.4f visible=%s" % [i, e.name, e.cls, e.top, str(e.vis)])
	_check(lh_top > max_new_top + 2.0, "new props below lighthouse")
	print("AUD359_SCENE_DONE")
	_complete()
