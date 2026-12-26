extends "res://tools/qa/qa_base.gd"

## Piece 616 block five: Cove stage mesh audit. Uses the same method as
## tests/island_hours_smoke.gd (stage_art children with meta
## "static_batch_sources" plus authored MeshInstance3D nodes minus batch
## nodes). Prints one line per authored source and per authored mesh so two
## trees can be compared line by line. Headless; evidence only, not a guard.
##
## Run: godot --headless --audio-driver Dummy --qa-no-focus-pause --path godot \
##   --script res://docs/qa/616/suite/probe_cove_mesh_audit.gd


const SB := preload("res://world/static_geometry_batch.gd")

func _mk(item: MeshInstance3D) -> String:
	var tris := 0
	if item.mesh != null:
		for s in item.mesh.get_surface_count():
			var arrays: Array = item.mesh.surface_get_arrays(s)
			if arrays.size() > Mesh.ARRAY_INDEX and arrays[Mesh.ARRAY_INDEX] != null:
				tris += (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3
	var p := item.global_position
	var par := item.get_parent()
	var pname := String(par.name) if par != null else ""
	var gname := String(par.get_parent().name) if par != null and par.get_parent() != null else ""
	return "%s|%s|%s|tris=%d|pos=(%.2f,%.2f,%.2f)" % [item.name, gname, pname, tris, p.x, p.y, p.z]


func _scenario() -> void:
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if not await _go("cove"):
		print("CMESH_FAIL zone")
		_complete()
		return
	await _seconds(1.5)
	var stage = game.island.stage_art
	var batches: Array[MeshInstance3D] = []
	for node in stage.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item.is_in_group(SB.GROUP_NAME):
			batches.append(item)
	var sources: Array = []
	for child in stage.get_children():
		if child.has_meta("static_batch_sources"):
			for s in (child.get_meta("static_batch_sources") as Array):
				sources.append(s)
	var all_meshes: int = stage.find_children("*", "MeshInstance3D", true, false).size()
	print("CMESH_COUNTS stage_sources=%d batch_nodes=%d all_meshes=%d authored=%d files=%d" % [
		sources.size(), batches.size(), all_meshes, all_meshes - batches.size(), 0])
	for s in sources:
		if is_instance_valid(s) and s is MeshInstance3D:
			print("CMESH_SRC " + _mk(s))
		else:
			print("CMESH_SRC invalid")
	for node in stage.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		print("CMESH_NODE batch=%d %s" % [1 if item.is_in_group(SB.GROUP_NAME) else 0, _mk(item)])
	print("CMESH_LIST_END")
	print("CMESH_DONE")
	_complete()
