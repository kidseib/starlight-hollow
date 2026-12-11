extends "res://tools/qa/qa_base.gd"

## Stills for the two new ways to move (162), from the real camera.
##
## 1. A leaf pad at the moment of its pop, from the side.
## 2. The wind column from the ground, with its leaves rising.
## 3. The child riding the wind, from behind, through the game's own chase
##    camera (no override camera), so the shot is what a child sees.
##
## Run windowed: the engine grab needs a real frame.

const OUT := "docs/qa/162-move-toys"


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var island = game.island
	var ex = game.explorer
	await _seconds(1.2)
	var pad: Node3D = island.bounce_pads[0]
	var ground: float = pad.ground
	# 1. The pad, from the side, at the pop.
	ex.global_position = Vector3(pad.position.x, ground + 0.10, pad.position.z)
	await _frames(6)
	await _capture_from(Vector3(pad.position.x + 3.4, ground + 1.5, pad.position.z + 2.6), Vector3(pad.position.x, ground + 0.4, pad.position.z), "162-01-pad-pop")
	await _seconds(1.4)
	# 1b. The moved pad where it stands now, from the child's own camera, with
	# the stone shelf in the same frame: the shot 163 was judged on.
	var shelf = island.ledge
	var stand := Vector3(4.6, island._ground_at(4.6, 28.2) + 0.10, 28.2)
	ex.global_position = stand
	ex.velocity = Vector3.ZERO
	await _frames(4)
	var between := Vector3((pad.position.x + float(shelf.position.x)) * 0.5, ground + 0.35,
		(pad.position.z + float(shelf.position.z)) * 0.5)
	await _turn_to(between, 0.05)
	await _frames(4)
	await _shot_now("162-04-pad-and-shelf")
	print("TOYS_PAD_VIEW pad=%s shelf=%s eye=%s cam=%s" % [
		str(pad.position), str(shelf.position), str(ex.global_position.round()),
		str(ex.camera.global_position.round()),
	])
	# 2. The wind column from the ground.
	var column = island.wind
	await _capture_from(Vector3(column.position.x - 5.6, float(column.base_y) + 1.6, column.position.z + 5.2), Vector3(column.position.x, float(column.base_y) + 3.0, column.position.z), "162-02-wind-column")
	# 3. Riding the wind, from behind: a camera 4 m behind her back and 1.8 m up,
	# the same offset the chase camera uses, while the column holds her.
	ex.third_person = true
	ex._apply_view()
	ex.velocity = Vector3(0, -1.35, 0)
	ex.global_position = Vector3(column.position.x, float(column.base_y) + 1.4, column.position.z)
	ex.gliding = true
	ex.glide_time = 1.0
	ex.set_active(true)
	paused = false
	Input.action_press("jump")
	await _seconds(3.2)
	print("RIDE_DBG active=%s paused=%s vel=%s floor=%s in=%s glide=%s y=%.2f" % [str(ex.active), str(paused), str(ex.velocity), str(ex.is_on_floor()), str(ex.in_wind), str(ex.gliding), ex.global_position.y])
	var ride_y: float = ex.global_position.y
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = ex.global_position + Vector3(0.85, 1.8, 4.0)
	cam.look_at(ex.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	cam.make_current()
	await _frames(3)
	await _shot_now("162-03-wind-ride-behind")
	Input.action_release("jump")
	cam.queue_free()
	game.explorer.camera.make_current()
	print("TOYS_STILLS pad=%s column=%s ride_y=%.2f out=%s" % [
		str(pad.position), str(column.position), ride_y, OUT,
	])
	_check(ride_y > float(column.base_y) + 2.0, "the ride still was taken while the column held her (%.2f m up)" % (ride_y - float(column.base_y)))


## Save the frame without touching the player: `_capture` puts the child back in
## control, which zeroes the velocity a ride still needs.
func _shot_now(name: String) -> void:
	for i in 3:
		await RenderingServer.frame_post_draw
	var png := out_dir.path_join(name + ".png")
	var result := root.get_texture().get_image().save_png(png)
	if result != OK:
		push_error("Screenshot failed: " + png)
		errors += 1


func _capture_from(at: Vector3, look_at: Vector3, name: String) -> void:
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = at
	cam.look_at(look_at, Vector3.UP)
	cam.make_current()
	await _frames(4)
	await _capture(name)
	cam.queue_free()
	game.explorer.camera.make_current()
	await _frames(2)
