extends SceneTree

## W-09 guard: the Lantern Hollow moon landmark and every repeated portal arch
## use the authored set pieces, not the old procedural fallback. A missing GLB
## falls back loudly; this test fails if that fallback is the live path.

const GAME := preload("res://world/meadow.tscn")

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
	game._travel("hollow")
	await _frames(20)
	_check(game.island.id == "hollow", "Reached Lantern Hollow")
	var moon: Node3D = game.island.landmark.find_child("MoonObservatory", true, false) as Node3D
	_check(moon != null, "The moon landmark uses the authored observatory")
	if moon != null:
		var meshes: Array = moon.find_children("*", "MeshInstance3D", true, false)
		if moon is MeshInstance3D:
			meshes.push_front(moon)
		_check(meshes.size() > 0, "The moon observatory has visible geometry (%s)" % moon.get_class())
		var materials := {}
		for node in meshes:
			var mesh := (node as MeshInstance3D).mesh
			if mesh != null:
				for surface in mesh.get_surface_count():
					materials[mesh.surface_get_material(surface)] = true
		_check(materials.size() >= 3, "The moon observatory keeps its material joins (%d)" % materials.size())
	for portal: Node3D in game.island.portals:
		var arch: Node3D = portal.find_child("IslandArch", true, false) as Node3D
		_check(arch != null, "Portal %s uses the authored arch" % str(portal.get_meta("destination")))
		if arch != null:
			var arch_meshes: Array = arch.find_children("*", "MeshInstance3D", true, false)
			if arch is MeshInstance3D:
				arch_meshes.push_front(arch)
			_check(not arch_meshes.is_empty(),
				"Portal %s has visible arch geometry" % str(portal.get_meta("destination")))
	await _stop()
	print("W-09 set pieces smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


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
