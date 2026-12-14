extends "res://tools/qa/qa_base.gd"

## 263: which subtree owns the geometry, with the static merge on and off in the
## same booted world, plus one still of the same three views from a free camera.
##
##   powershell -File tools/qa/windows/qa.ps1 -Out build/qa/263-census \
##     -Scenario tools/qa/qa_263_census.gd

const VIEWS: Array[Dictionary] = [
	{"name": "star-tree", "stand": Vector3(0.6, 2.2, 18.0), "look": Vector3(0.0, 4.6, 4.0)},
	# 265: the old stand (4.0, 2.2, 12.0) was inside a boulder cluster, so every
	# market still since 263 showed grey rock. Moved to the open path south of the
	# stalls and raised, looking along the counters.
	{"name": "market", "stand": Vector3(-1.5, 3.4, 7.0), "look": Vector3(10.0, 1.5, 22.0)},
	{"name": "lesson", "stand": Vector3(-1.0, 2.2, 26.0), "look": Vector3(-11.0, 1.2, 20.0)},
]


func _scenario() -> void:
	await _press_play()
	await _frames(14)
	await _skip_cinematic()
	await _frames(10)
	var rows := {}
	rows["merged"] = _report("merged")
	for view: Dictionary in VIEWS:
		await _still(view, "merged")
	StaticGeometryBatch.set_tree_enabled(game, false)
	await _frames(8)
	rows["authored"] = _report("authored")
	for view: Dictionary in VIEWS:
		await _still(view, "authored")
	StaticGeometryBatch.set_tree_enabled(game, true)
	await _frames(4)
	var out := out_dir.path_join("263-census.json")
	var file := FileAccess.open(out, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(rows, "  "))
		file.close()
	_note("wrote %s" % out)


func _still(view: Dictionary, state: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 70.0
	game.add_child(cam)
	cam.global_position = view["stand"]
	cam.look_at(view["look"], Vector3.UP)
	cam.current = true
	await _frames(4)
	await _capture("263-%s-%s" % [String(view.name), state])
	cam.queue_free()
	await _frames(2)


func _report(state: String) -> Dictionary:
	var rows := {"TOTAL": _count(game)}
	var ranked: Array = []
	for child: Node in game.world.get_children() if is_instance_valid(game.world) else []:
		if child is Node3D:
			var row := _count(child)
			if int(row["visible"]) > 0:
				ranked.append([String(child.name), row])
	if is_instance_valid(game.island):
		for child: Node in (game.island as Node).get_children():
			if child is Node3D:
				var row := _count(child)
				if int(row["visible"]) > 0:
					ranked.append(["island/" + String(child.name), row])
	ranked.sort_custom(func(a: Array, b: Array) -> bool: return int(a[1]["visible"]) > int(b[1]["visible"]))
	for i in mini(ranked.size(), 12):
		rows[String(ranked[i][0])] = ranked[i][1]
	print("CENSUS263 state=%s %s" % [state, JSON.stringify(rows)])
	return rows


## Every visible MeshInstance3D and the distinct material resources they use.
## `hidden` counts the authored nodes the static merge has parked.
func _count(root: Node) -> Dictionary:
	var camera: Camera3D = explorer.camera if is_instance_valid(explorer) else null
	var meshes := 0
	var visible := 0
	var in_view := 0
	var hidden := 0
	var keys := {}
	for node in root.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or item.mesh == null:
			continue
		meshes += 1
		if not item.is_visible_in_tree():
			hidden += 1
			continue
		visible += 1
		if camera != null and camera.is_position_in_frustum(item.global_position):
			in_view += 1
		for index in item.mesh.get_surface_count():
			var material: Material = item.get_active_material(index)
			if material != null:
				keys[str(material.get_instance_id())] = true
	return {"meshes": meshes, "visible": visible, "in_view": in_view, "hidden": hidden, "materials": keys.size()}
