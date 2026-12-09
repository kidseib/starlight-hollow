extends "res://tools/qa/qa_base.gd"

## The Meadow path lanterns, proved the way the bridge was.
##
## Walks the trail by input, counts the posts he passes, checks each stands on
## the ground (sunk no more than 0.30 m, never floating), that none stands in
## the walking line, that the lit ones carry a light and the unlit ones do not,
## and measures frame time at three points along the stretch.

const LINE := [
	Vector3(-4.6, 0, 16.0), Vector3(-6.6, 0, 13.9), Vector3(-8.6, 0, 11.8),
	Vector3(-10.6, 0, 9.8), Vector3(-12.6, 0, 7.7), Vector3(-14.6, 0, 5.6),
]
const EYE := 1.45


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
	# 1. Frame time along the stretch, before the walk.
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

	# 2. Every post: on the ground, off the walking line, light state true.
	var posts := game.get_tree().get_nodes_in_group("path_lantern")
	var floating := 0
	var buried := 0
	var in_line := 0
	var lit_wrong := 0
	for post in posts:
		var p3 := (post as Node3D).global_position
		var ground: float = world.height_at(p3.x, p3.z)
		var gap: float = p3.y - ground
		if gap > 0.02:
			floating += 1
		if gap < -0.30:
			buried += 1
		var nearest := 99.0
		for i in LINE.size() - 1:
			var a: Vector3 = LINE[i]
			var b: Vector3 = LINE[i + 1]
			var ab := Vector2(b.x - a.x, b.z - a.z)
			var ap := Vector2(p3.x - a.x, p3.z - a.z)
			var t := clampf(ap.dot(ab) / ab.length_squared(), 0.0, 1.0)
			nearest = minf(nearest, ap.distance_to(ab * t))
		if nearest < 1.0:
			in_line += 1
		var has_light := false
		for kid in post.get_children():
			if kid is OmniLight3D:
				has_light = true
		var want: bool = bool(post.get_meta("lit", false))
		if has_light != want:
			lit_wrong += 1
		print("LANTERN post=%s at=%s gap=%.2f off_line=%.2f lit=%s" % [
			str(post.name), str(p3.round()), gap, nearest, str(has_light)])
	print("LANTERN posts=%d floating=%d buried=%d in_line=%d lit_wrong=%d" % [
		posts.size(), floating, buried, in_line, lit_wrong])

	# 3. Walk the trail by input and count the posts he passes.
	var start: Vector3 = LINE[0]
	game.explorer.global_position = Vector3(start.x, world.height_at(start.x, start.z) + 0.05, start.z)
	game.explorer.velocity = Vector3.ZERO
	var here: Vector3 = game.explorer.global_position
	game.explorer.rotation.y = atan2(-(LINE[1].x - here.x), -(LINE[1].z - here.z))
	if game.explorer.camera:
		game.explorer.camera.rotation.x = -0.05
	await _frames(8)
	var passed := 0
	Input.action_press("forward")
	for i in 720:
		await physics_frame
		for post in posts:
			var d := (post as Node3D).global_position
			if Vector2(d.x - game.explorer.global_position.x, d.z - game.explorer.global_position.z).length() < 3.4:
				if not post.has_meta("seen"):
					post.set_meta("seen", true)
					passed += 1
		if game.explorer.global_position.z < 3.0:
			break
	Input.action_release("forward")
	print("LANTERN walk_passed=%d end=%s" % [passed, str(game.explorer.global_position.round())])
	_check(posts.size() >= 5, "There are at least five posts (%d)" % posts.size())
	_check(floating == 0, "No post floats over the ground (%d)" % floating)
	_check(buried == 0, "No post is buried deeper than 0.30 m (%d)" % buried)
	_check(in_line == 0, "A ray down the path stays clear of every post (%d within 1.0 m)" % in_line)
	_check(lit_wrong == 0, "Every light state matches its glass (%d)" % lit_wrong)
	_check(passed >= 4, "The child passes at least four posts on the walk (%d)" % passed)
	await _capture("path-lanterns")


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
