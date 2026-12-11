extends "res://tools/qa/qa_base.gd"

## Two stills of the shelf pad's own arc (165), from the real camera, at the size
## a child sees: one mid-flight with the stone shelf in frame, and one on the
## frame her feet touch the top. The child is placed on the pad and then touched
## by nothing, so both frames are the pad's arc, not a steered flight.
##
## Run windowed: the engine grab needs a real frame.

const OUT := "docs/qa/165-pad-landing"


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	var pad: Node3D = island.bounce_pads[0]
	var shelf = island.ledge
	var ground: float = pad.ground
	var top := float(shelf.top)
	# A windowed boot finishes the cold open behind its veil: wait for real
	# control, or the pad never fires and the still is the cover.
	var deadline := Time.get_ticks_msec() + 60000
	while not ex.active and Time.get_ticks_msec() < deadline:
		await process_frame
	ex.set_active(true)
	# A focus-out pause can leave the whole tree paused while she still reads
	# active, and then nothing moves and no pad fires.
	paused = false
	_check(ex.active and not paused, "the child is in control before the flight (active=%s paused=%s)" % [str(ex.active), str(paused)])
	await _seconds(0.8)
	# One fixed camera south-east of the arc, high enough to see the pad, the
	# flight and the shelf top in one frame.
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = Vector3(10.6, 5.4, 29.0)
	cam.look_at(Vector3(5.6, 3.0, 24.0), Vector3.UP)
	cam.make_current()
	await _frames(3)
	ex.ledge_catch = false
	# The pad fires on the first floor frame after she is placed, so the count
	# that marks this flight has to be read before the placement.
	var launches_before: int = int(pad.launches)
	ex.global_position = Vector3(pad.position.x, ground + 0.10, pad.position.z)
	ex.velocity = Vector3.ZERO
	Input.action_release("forward")
	await _frames(8)
	var flight_shot := false
	var land_shot := false
	var peak := 0.0
	var landed_y := 0.0
	var flight_y := 0.0
	for i in 360:
		await physics_frame
		peak = maxf(peak, ex.global_position.y)
		if int(pad.launches) > launches_before and not flight_shot:
			if ex.velocity.y <= 0.10:
				flight_shot = true
				flight_y = ex.global_position.y
				await _shot_now("165-01-pad-flight")
		if int(pad.launches) > launches_before and ex.is_on_floor() and ex.global_position.y > top - 0.20:
			landed_y = ex.global_position.y
			await _shot_now("165-02-pad-touchdown")
			land_shot = true
			break
	cam.queue_free()
	ex.camera.make_current()
	ex.ledge_catch = true
	print("PAD_STILLS pad=%s ground=%.2f top=%.2f flight_y=%.2f landed_y=%.2f out=%s" % [
		str(pad.position), ground, top, flight_y, landed_y, OUT,
	])
	_check(flight_shot and flight_y > top, "the flight still was taken above the shelf top (%.2f > %.2f)" % [flight_y, top])
	_check(land_shot, "the touchdown still was taken as her feet met the top (%.2f)" % landed_y)


## Save the frame without touching the player: `_capture` puts the child back in
## control, which would end the flight a still is meant to show.
func _shot_now(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	var png := out_dir.path_join(name + ".png")
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Screenshot failed: " + png)
		errors += 1
	else:
		print("PAD_STILL name=%s" % name)
