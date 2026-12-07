extends SceneTree

## W-09 guard: the Lantern Hollow moon landmark and every repeated portal arch
## use the authored set pieces, not the old procedural fallback. The authored
## model is required, its seven moon / six arch material joins are exact, the moon base is solid,
## and the moon is a registered warmup target. The missing-model helper itself
## returns null; the builders' loud fallbacks are the owner of that path.

const GAME := preload("res://world/meadow.tscn")
const LANDMARK_ART := preload("res://world/adventure/landmark_art.gd")

var game
var errors := 0
var base := "user://w09-setpieces-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(8)
	game._enter()
	await _frames(5)
	game.hud.visible = false
	for id in ["grove", "falls", "peaks", "words", "cove", "hollow"]:
		game.progress.stars[id] = true
	game.island.unlock_hollow()
	for id in ["grove", "falls", "peaks", "words", "cove", "hollow"]:
		game._travel(id)
		await _frames(12)
		_check(game.island.id == id, "Reached %s" % id)
		if game.island.id != id:
			continue
		_check(game.island.landmark != null, "%s has a landmark" % id)
		for portal: Node3D in game.island.portals:
			var arch: Node3D = portal.find_child("IslandArch", true, false) as Node3D
			_check(arch != null, "Portal %s uses the authored arch" % str(portal.get_meta("destination")))
			if arch != null:
				var arch_surfaces := _material_surfaces(arch)
				_check(arch_surfaces == 6,
					"Portal %s keeps its six material joins (%d)" % [str(portal.get_meta("destination")), arch_surfaces])
		if id == "hollow":
			_check_moon()

	_check(LANDMARK_ART._model("res://assets/models/definitely-missing.glb") == null,
		"The missing-model helper returns null instead of a broken scene")
	var preview: Node3D = LANDMARK_ART.warm_preview(game)
	_check(preview != null and preview.get_child_count() > 0,
		"The authored moon preview builds for the loading-veil warmup")
	if preview != null:
		preview.free()
		await process_frame

	await _stop()
	print("W-09 set pieces smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check_moon() -> void:
	var landmark: Node3D = game.island.landmark
	var moon: Node3D = landmark.find_child("MoonObservatory", true, false) as Node3D
	_check(moon != null, "The moon landmark uses the authored observatory")
	if moon != null:
		var meshes: Array = moon.find_children("*", "MeshInstance3D", true, false)
		if moon is MeshInstance3D:
			meshes.push_front(moon)
		_check(meshes.size() > 0, "The moon observatory has visible geometry (%s)" % moon.get_class())
		_check(_material_surfaces(moon) == 7,
			"The moon observatory keeps its seven material joins (%d)" % _material_surfaces(moon))
	_check(landmark.find_child("MoonBase", true, false) is StaticBody3D,
		"The moon observatory base is solid on the authored path")
	var point := landmark.global_position
	var warmed := false
	for warm_point: Vector3 in game._warmup_points():
		if warm_point.distance_to(point) < 0.01:
			warmed = true
			break
	_check(warmed, "The moon landmark is a loading-veil warmup point")


func _material_surfaces(root: Node3D) -> int:
	var meshes: Array = root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		meshes.push_front(root)
	var materials := {}
	for node in meshes:
		var mesh := (node as MeshInstance3D).mesh
		if mesh == null:
			continue
		for surface in mesh.get_surface_count():
			materials[mesh.surface_get_material(surface)] = true
	return materials.size()


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, message: String) -> void:
	if ok:
		return
	errors += 1
	printerr("FAIL: " + message)


func _stop() -> void:
	if is_instance_valid(game):
		game.queue_free()
	await process_frame
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
