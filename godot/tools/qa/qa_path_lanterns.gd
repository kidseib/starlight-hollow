extends "res://tools/qa/qa_base.gd"

## The Meadow path lanterns, proved the way the bridge was.
##
## Walks the trail by input and records every position the child actually takes.
## Then, per post: the true nearest distance from his walked line (not from a
## straight polyline through waypoints), whether it stands on the ground, and
## whether its glass state matches its light. Frame time is sampled at three
## points along the stretch. All counts and lit states come from
## world/meadow_lanterns.gd, the single owner of the set.

const LINE := [
	Vector3(-4.6, 0, 16.0), Vector3(-6.6, 0, 13.9), Vector3(-8.6, 0, 11.8),
	Vector3(-10.6, 0, 9.8), Vector3(-12.6, 0, 7.7), Vector3(-14.6, 0, 5.6),
]
const EYE := 1.45
const MIN_CLEARANCE := 0.5


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		capture_enabled = false
	var waited := 0
	while not game.explorer.active and waited < 3600:
		await physics_frame
		waited += 1
	await _seconds(1.5)
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		print("LANTERN no world")
		return
	for i in [0, 2, 4]:
		var at: Vector3 = LINE[i]
		var eye := Vector3(at.x, world.height_at(at.x, at.z) + EYE, at.z)
		await _teleport_eye(eye, LINE[i + 1] + Vector3(0, EYE, 0))
		await _frames(20)
		var total := 0.0
		var worst := 0.0
		var over := 0
		var last := Time.get_ticks_usec()
		for f in 90:
			await physics_frame
			var now := Time.get_ticks_usec()
			var ms := (now - last) / 1000.0
			last = now
			total += ms
			worst = maxf(worst, ms)
			if ms > 22.2:
				over += 1
		print("LANTERN frame %d avg=%.2f worst=%.2f over22=%d" % [i, total / 90.0, worst, over])

	# Walk the trail by input and keep every position he takes.
	var posts := game.get_tree().get_nodes_in_group("path_lantern")
	var start: Vector3 = LINE[0]
	game.explorer.global_position = Vector3(start.x, world.height_at(start.x, start.z) + 0.05, start.z)
	game.explorer.velocity = Vector3.ZERO
	var here: Vector3 = game.explorer.global_position
	game.explorer.rotation.y = atan2(-(LINE[1].x - here.x), -(LINE[1].z - here.z))
	if game.explorer.camera:
		game.explorer.camera.rotation.x = -0.05
	await _frames(8)
	var walked: Array[Vector2] = []
	Input.action_press("forward")
	for i in 720:
		await physics_frame
		var p: Vector3 = game.explorer.global_position
		walked.append(Vector2(p.x, p.z))
		if p.z < 3.0:
			break
	Input.action_release("forward")
	print("LANTERN walk end=%s samples=%d" % [str(game.explorer.global_position.round()), walked.size()])

	var floating := 0
	var buried := 0
	var min_clear := 99.0
	var lit_wrong := 0
	for post in posts:
		var p3 := (post as Node3D).global_position
		var gap: float = p3.y - world.height_at(p3.x, p3.z)
		if gap > 0.02:
			floating += 1
		if gap < -0.30:
			buried += 1
		var nearest := 99.0
		var where := Vector2(p3.x, p3.z)
		for s in walked:
			nearest = minf(nearest, s.distance_to(where))
		min_clear = minf(min_clear, nearest)
		var has_light := false
		for kid in post.get_children():
			if kid is OmniLight3D:
				has_light = true
		var want: bool = bool(post.get_meta("lit", false))
		if has_light != want:
			lit_wrong += 1
		print("LANTERN post=%s at=%s gap=%.2f walked_clearance=%.2f lit=%s" % [
			str(post.name), str(p3.round()), gap, nearest, str(has_light)])
	var lights := 0
	for post in posts:
		for kid in post.get_children():
			if kid is OmniLight3D:
				lights += 1
	print("LANTERN posts=%d expected=%d lit=%d expected_lit=%d floating=%d buried=%d min_clearance=%.2f lit_wrong=%d" % [
		posts.size(), MeadowLanterns.count(), lights, MeadowLanterns.lit_count(),
		floating, buried, min_clear, lit_wrong])
	_check(posts.size() == MeadowLanterns.count(), "The world builds every lantern the owner lists (%d/%d)" % [posts.size(), MeadowLanterns.count()])
	_check(lights == MeadowLanterns.lit_count(), "The lit count matches the owner (%d/%d)" % [lights, MeadowLanterns.lit_count()])
	_check(floating == 0, "No post floats over the ground (%d)" % floating)
	_check(buried == 0, "No post is buried deeper than 0.30 m (%d)" % buried)
	_check(min_clear >= MIN_CLEARANCE, "No post comes within %.1f m of the child's walked line (min %.2f)" % [MIN_CLEARANCE, min_clear])
	_check(lit_wrong == 0, "Every light state matches its glass (%d)" % lit_wrong)
	await _capture("path-lanterns")
	_complete()


func _teleport_eye(eye: Vector3, look: Vector3) -> void:
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = eye
	cam.look_at(look, Vector3.UP)
	cam.make_current()
	await _frames(4)
	cam.queue_free()
	if game.explorer.camera:
		game.explorer.camera.make_current()
	await _frames(2)
