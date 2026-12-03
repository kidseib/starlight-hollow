extends SceneTree

## Guards the arrival framing fixed in QA-012: every zone must load facing its
## landmark, and the spawn must sit on solid ground rather than in mid-air.

const GAME := preload("res://world/meadow.tscn")
const ZONES := ["grove", "falls", "peaks", "words", "cove", "hollow"]

var game
var errors := 0
var base := "user://arrival-view-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(5)
	game._begin_play()
	await _frames(5)
	for zone: String in ZONES:
		game._travel(zone)
		await _frames(12)
		_check(game.island.id == zone, "Travelled to " + zone)
		_check_arrival(zone)
	await _stop()
	print("Arrival view smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _check_arrival(zone: String) -> void:
	var explorer = game.explorer
	var definition: Dictionary = game.island.definition
	var here: Vector3 = explorer.global_position
	var forward: Vector3 = -explorer.global_basis.z
	forward.y = 0.0
	forward = forward.normalized()

	var landmark: Dictionary = definition.get("landmark", {})
	if not landmark.is_empty():
		var at := AdventureContent.vec(landmark.get("at", []))
		var toward := at - here
		toward.y = 0.0
		if toward.length() > 0.5:
			var angle := rad_to_deg(forward.angle_to(toward.normalized()))
			_check(angle < 65.0, "%s arrives facing its landmark (%.0f°)" % [zone, angle])

	var from := here + Vector3.UP * 1.6
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 8.0)
	query.collision_mask = 1
	var hit: Dictionary = explorer.get_world_3d().direct_space_state.intersect_ray(query)
	_check(not hit.is_empty(), zone + " spawn has ground under it")


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _stop() -> void:
	if is_instance_valid(game):
		game.queue_free()
	await process_frame
	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS: ", label)
	else:
		errors += 1
		printerr("FAIL: ", label)
