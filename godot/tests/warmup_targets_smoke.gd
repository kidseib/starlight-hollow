extends SceneTree

## Guard the cold-first-use warmup contract. The 11.14 fix depends on four
## first-view props being framed under the loading veil: the opening marker,
## Honey's nest, the shape-station signpost and every Grove-trail piece. If a
## later edit drops one of these from _warmup_points(), the 46-check route can
## stay green while the 130-150 ms first-view hitch silently returns.

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0
var base := "user://warmup-targets-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	await _frames(8)
	var points: Array[Vector3] = game._warmup_points()
	_check(_has_point(points, game.opening.marker.global_position),
		"The opening marker is in the covered first-view warmup")
	_check(_has_point(points, game.honey_nest.global_position),
		"Honey's nest is in the covered first-view warmup")
	_check(_has_point(points, game.station.global_position),
		"The shape-station signpost is in the covered first-view warmup")
	_check(is_instance_valid(game.grove_trail), "The Grove trail exists in the Meadow")
	var trail_pieces := 0
	if is_instance_valid(game.grove_trail):
		for child in game.grove_trail.get_children():
			var piece := child as Node3D
			if piece == null:
				continue
			trail_pieces += 1
			_check(_has_point(points, piece.global_position),
				"Grove-trail piece %s is in the covered first-view warmup" % piece.name)
	_check(trail_pieces >= 13, "Every authored Grove-trail piece is present (%d)" % trail_pieces)
	await _stop()
	print("Warmup targets smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _has_point(points: Array[Vector3], want: Vector3) -> bool:
	for point in points:
		if point.distance_to(want) < 0.001:
			return true
	return false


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
