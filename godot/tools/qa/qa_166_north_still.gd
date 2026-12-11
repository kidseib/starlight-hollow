extends "res://tools/qa/qa_base.gd"

## One still of the north shelf pad's new place (166), from the child's own
## camera. The child stands south-east of the stones and looks north-west, so the
## stone shelf is on the left, the south pad beside her knee, the north pad
## beyond it in the right half, and the worn way and the trail bands behind. The
## north pad is the far green disc; the frame is about the two pads lying off the
## walk line, not about one pad filling it.
##
## Run windowed: the engine grab needs a real frame. The grading question is
## whether a child can see, in one look, that the pad lies off the path she
## walks and that the shelf is the thing to climb.

const OUT := "docs/qa/166-north-pad"
const EYE := Vector3(8.0, 0.0, 26.0)
const LOOK := Vector3(5.0, 2.0, 21.4)


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	var pad: Node3D = island.bounce_pads[1]
	var shelf = island.ledge
	var deadline := Time.get_ticks_msec() + 60000
	while not ex.active and Time.get_ticks_msec() < deadline:
		await process_frame
	ex.set_active(true)
	paused = false
	_check(ex.active and not paused, "the child is in control before the shot (active=%s paused=%s)" % [str(ex.active), str(paused)])
	await _seconds(0.6)
	ex.third_person = true
	ex._apply_view()
	ex.ledge_catch = false
	ex.global_position = Vector3(EYE.x, island._ground_at(EYE.x, EYE.z) + 0.10, EYE.z)
	ex.velocity = Vector3.ZERO
	await _frames(6)
	await _turn_to(LOOK, 0.05)
	await _pitch_to(LOOK)
	await _frames(6)
	await _shot_now("166-01-north-pad-trail-shelf")
	print("NORTH_STILL pad=%s ground=%.2f shelf=%s top=%.2f eye=%s cam=%s look=%s out=%s" % [
		str(pad.position), pad.ground, str(shelf.position), float(shelf.top),
		str(ex.global_position.round()), str(ex.camera.global_position.round()), str(LOOK.round()), OUT,
	])
	var to_pad := Vector2(pad.position.x - ex.camera.global_position.x, pad.position.z - ex.camera.global_position.z).length()
	_check(to_pad < 12.0, "the north pad stands inside the frame (%.2f m from the camera)" % to_pad)
	_check(pad.position.distance_to(shelf.position) < 6.0, "the pad and the shelf stand in one frame (%.2f m apart)" % pad.position.distance_to(shelf.position))


## Save the frame without touching the player: `_capture` puts the child back in
## control, which moves the camera the shot is framed with.
func _shot_now(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	var png := out_dir.path_join(name + ".png")
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Screenshot failed: " + png)
		errors += 1
	else:
		print("NORTH_STILL name=%s" % name)
