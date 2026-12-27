
## Measurement-only helpers for the cold-start probes. Nothing in play touches
## this file; `Meadow` loads it only when a `--qa-*` switch asks for it.
##
## `--qa-hide=<group,...>` hides draw groups so a group's cost can be compared.
## It fails loudly: an unknown group quits the run instead of measuring nothing.
##
## `--qa-cold` / `--qa-warm` record the shader and AMD pipeline cache state the
## run started with, and `--qa-cold` also clears both so the *next* launch is
## cold. The cache the current process already loaded into memory cannot be
## unloaded, so a run is only honestly cold when the harness cleared before
## launching; the probe writes the `found` counts it actually saw.

const GROUPS: Array[String] = ["primitives", "props", "labels", "emitters", "sprites", "hud"]

const MAX_FILES := 40000


## Returns the number of nodes hidden, or -1 for an unknown group.
static func apply(root: Node, spec: String, hud: Node = null) -> int:
	if spec.strip_edges().is_empty():
		return 0
	var requested := spec.split(",", false)
	for group in requested:
		if not GROUPS.has(group):
			push_error("QaDrawGroups: unknown hide group '%s' (known: %s)" % [group, ", ".join(GROUPS)])
			return -1
	var hidden := 0
	if "primitives" in requested or "props" in requested:
		for node: Node in root.find_children("*", "MeshInstance3D", true, false):
			var item := node as MeshInstance3D
			if item == null or item.mesh == null:
				continue
			var primitive := item.mesh is BoxMesh or item.mesh is SphereMesh or item.mesh is CylinderMesh \
				or item.mesh is TorusMesh or item.mesh is PrismMesh or item.mesh is PlaneMesh or item.mesh is QuadMesh
			if (primitive and "primitives" in requested) or (not primitive and "props" in requested):
				item.visible = false
				hidden += 1
	for node: Node in root.find_children("*", "MultiMeshInstance3D", true, false):
		if "props" in requested:
			(node as MultiMeshInstance3D).visible = false
			hidden += 1
	for pair: Array in [["labels", "Label3D"], ["emitters", "CPUParticles3D"], ["sprites", "Sprite3D"]]:
		if not requested.has(pair[0]):
			continue
		for node: Node in root.find_children("*", pair[1], true, false):
			(node as Node3D).visible = false
			hidden += 1
	if "hud" in requested and hud != null:
		(hud as CanvasItem).visible = false
		hidden += 1
	return hidden


## Counts the distinct *material keys* the warm frame submits, not meshes and not
## draw calls: two boxes sharing one material are one key. A key is what the
## renderer turns into a shader variant (shader program + feature defines +
## vertex format), so this is the closest count to "variants built during the
## veil" that can be read from inside the game without a driver profiler.
static func variant_report(root: Node, camera: Camera3D) -> Dictionary:
	var keys := {}
	var meshes := 0
	for node: Node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or not item.is_visible_in_tree() or item.mesh == null:
			continue
		if camera != null and not camera.is_position_in_frustum(item.global_position):
			continue
		meshes += 1
		var key := _variant_key(item)
		keys[key] = int(keys.get(key, 0)) + 1
	var ranked: Array = []
	for key: String in keys:
		ranked.append([int(keys[key]), key])
	ranked.sort_custom(func(a: Array, b: Array) -> bool: return int(a[0]) > int(b[0]))
	return {"keys": keys.size(), "meshes": meshes, "ranked": ranked}


static func _variant_key(item: MeshInstance3D) -> String:
	var material: Material = item.material_override
	if material == null and item.mesh.get_surface_count() > 0:
		material = item.mesh.surface_get_material(0)
	var format: int = 0
	if item.mesh is ArrayMesh and item.mesh.get_surface_count() > 0:
		format = item.mesh.surface_get_format(0)
	if material is ShaderMaterial:
		var shader: Shader = (material as ShaderMaterial).shader
		return "shader:" + (shader.resource_path.get_file() if shader != null else "?") + ":fmt" + str(format)
	if material is StandardMaterial3D:
		var m := material as StandardMaterial3D
		var flags: Array[String] = []
		flags.append("shade%d" % m.shading_mode)
		flags.append("trans%d" % m.transparency)
		flags.append("cull%d" % m.cull_mode)
		flags.append("depth%d" % m.depth_draw_mode)
		if m.emission_enabled:
			flags.append("emit")
		if m.albedo_texture != null:
			flags.append("albedo")
		if m.normal_enabled:
			flags.append("normal")
		if m.orm_texture != null:
			flags.append("orm")
		if m.vertex_color_use_as_albedo:
			flags.append("vcol")
		if m.billboard_mode != BaseMaterial3D.BILLBOARD_DISABLED:
			flags.append("billboard%d" % m.billboard_mode)
		if m.rim_enabled:
			flags.append("rim")
		if m.clearcoat_enabled:
			flags.append("coat")
		if m.anisotropy_enabled:
			flags.append("aniso")
		if m.backlight_enabled:
			flags.append("back")
		return "std:" + ",".join(flags) + ":fmt" + str(format)
	return "other:%s" % (material.get_class() if material != null else "none")


static func cache_paths() -> Dictionary:
	var godot := OS.get_user_data_dir().path_join("shader_cache")
	var local := OS.get_environment("LOCALAPPDATA")
	var amd := ""
	if not local.is_empty():
		amd = local.path_join("AMD").path_join("OglCache")
	return {"godot": godot, "amd": amd}


static func cache_state() -> Dictionary:
	var paths := cache_paths()
	var state := {}
	for key in ["godot", "amd"]:
		var path: String = str(paths[key])
		state[key] = {"path": path, "exists": not path.is_empty() and DirAccess.dir_exists_absolute(path), "files": _count(path)}
	return state


static func clear_caches() -> void:
	var paths := cache_paths()
	for key in ["godot", "amd"]:
		var path: String = str(paths[key])
		if not path.is_empty() and DirAccess.dir_exists_absolute(path):
			_clear(path)


static func _count(path: String) -> int:
	if path.is_empty() or not DirAccess.dir_exists_absolute(path):
		return 0
	var total := 0
	for name in DirAccess.get_directories_at(path):
		total += _count(path.path_join(name))
		if total > MAX_FILES:
			return total
	total += DirAccess.get_files_at(path).size()
	return total


static func _clear(path: String) -> void:
	for name in DirAccess.get_directories_at(path):
		var child := path.path_join(name)
		_clear(child)
		DirAccess.remove_absolute(child)
	for name in DirAccess.get_files_at(path):
		DirAccess.remove_absolute(path.path_join(name))
