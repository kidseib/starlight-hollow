## QA-only measurement helpers. Kept under `world/` rather than `tools/qa/`
## because the export preset excludes `tools/*`, and a switch the packaged build
## cannot load is not a switch: this file must exist inside the shipped pack for
## `--qa-hide` and `--qa-cold` to be re-runnable against the EXE.
extends RefCounted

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
	for pair: Array in [["labels", "Label3D"], ["emitters", "CPUParticles3D"], ["sprites", "Sprite3D"]]:
		if not requested.has(pair[0]):
			continue
		for node: Node in root.find_children("*", pair[1], true, false):
			(node as Node3D).visible = false
			hidden += 1
	if "hud" in requested and hud != null:
		(hud as CanvasLayer).visible = false
		hidden += 1
	return hidden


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
