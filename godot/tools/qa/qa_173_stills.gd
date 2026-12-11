extends "res://tools/qa/qa_base.gd"

## The four stills for the 11.43 build, from the child's own chase camera.
##
## 1. The Falls arrival stand: the paved way in, the worn way and the steps.
## 2. The Falls at play distance, a few steps in, at the size a child reads it.
## 3. The north bounce pad from the ground, the shelf behind it.
## 4. The Words glade down the worn way.
##
## The HUD is hidden before every shot, so no caption band is pasted into the
## frame. Also reads the Falls dress out of the live scene, so the stills and the
## 8 draws / 532 pieces the 171 note quotes come from the same tree.
##
## Run windowed: the engine grab needs a real frame.
##   Godot --path godot --audio-driver Dummy --resolution 1920x1080 \
##     --script res://tools/qa/qa_173_stills.gd -- <abs out dir>

const CAPTION := "the child is in control and the HUD is hidden before the shot"


func _scenario() -> void:
	if DisplayServer.get_name() == "headless":
		_check(false, "the stills probe needs a window")
		return
	await _wait_control()
	if not await _go("falls", true):
		_check(false, "the probe reaches the Falls")
		return
	var ex = game.explorer
	ex.third_person = true
	if ex.has_method("_apply_view"):
		ex._apply_view()
	hide_hud()
	await _seconds(0.4)
	var draws := _dress_count(game.island.falls_dress)
	print("STILL173_DRESS id=falls draws=%d pieces=%d" % [int(draws[0]), int(draws[1])])
	_check(int(draws[0]) == 8, "the Falls dress draws 8 batches (%d)" % int(draws[0]))
	_check(int(draws[1]) == 532, "the Falls dress carries 532 pieces (%d)" % int(draws[1]))

	# 1. Where she arrives: the middle, the paved way in and the steps.
	await _stand(Vector2(0.0, 31.2))
	await _turn_to(Vector3(0.0, 1.1, 24.0), 0.04)
	await _seconds(1.0)
	await _shot("173-01-falls-arrival-wide")

	# 2. Play distance, a few steps in: the flags at the size a child sees them.
	await _stand(Vector2(2.4, 28.8))
	await _turn_to(Vector3(2.2, 1.0, 24.6), 0.04)
	await _seconds(1.0)
	await _shot("173-02-falls-play-distance")

	# 3. The north pad from the floor, the shelf behind it.
	var north: Node3D = game.island.bounce_pads[1]
	var from := Vector3(north.position.x + 2.9, float(north.ground) + 0.12, north.position.z - 2.3)
	from.y = float(game.island._ground_at(from.x, from.z)) + 0.12
	ex.global_position = from
	ex.velocity = Vector3.ZERO
	await _frames(6)
	await _turn_to(Vector3(north.position.x, float(north.ground) + 0.6, north.position.z), 0.05)
	await _seconds(1.0)
	await _shot("173-03-north-pad")
	print("STILL173_NORTH pad=%s child=%s camera=%s" % [
		str(north.position), str(ex.global_position.round()), str(ex.camera.global_position.round()),
	])

	# 4. The Words glade down the worn way.
	if not await _go("words", true):
		_check(false, "the probe reaches the Words glade")
		return
	hide_hud()
	var words = game.island
	var at := AdventureContent.vec(words.definition.get("spawn", words.definition.center))
	at.y = float(words._ground_at(at.x, at.z)) + 0.12
	var middle := AdventureContent.vec(words.definition.center)
	ex = game.explorer
	ex.third_person = true
	if ex.has_method("_apply_view"):
		ex._apply_view()
	ex.global_position = at
	ex.velocity = Vector3.ZERO
	ex.rotation.y = atan2(-(middle.x - at.x), -(middle.z - at.z))
	await _seconds(1.2)
	ex.camera.make_current()
	await _frames(4)
	await _shot("173-04-words")
	print("STILL173_WORDS child=%s camera=%s middle=%s" % [
		str(ex.global_position.round()), str(ex.camera.global_position.round()), str(middle.round()),
	])
	print("STILL173 out=%s shots=%d" % [out_dir, 4])


## The stills are of the place, not of the caption band.
func hide_hud() -> void:
	if is_instance_valid(game.hud):
		game.hud.visible = false


## Save the frame through the game's own viewport, with the child left where the
## shot was framed.
func _shot(name: String) -> void:
	hide_hud()
	for i in 3:
		await RenderingServer.frame_post_draw
	var png := out_dir.path_join(name + ".png")
	var image := game.get_viewport().get_texture().get_image()
	if image == null:
		_check(false, "the frame for %s was readable" % name)
		return
	var result := image.save_png(png)
	if result != OK:
		_check(false, "the still %s was written" % name)
		return
	_check(game.hud == null or not game.hud.visible, "%s: %s" % [name, CAPTION])
	print("STILL173 name=%s size=%dx%d bytes=%d" % [
		name, image.get_width(), image.get_height(), FileAccess.get_file_as_bytes(png).size(),
	])


func _stand(at: Vector2) -> void:
	var ex = game.explorer
	ex.global_position = Vector3(at.x, game.island._ground_at(at.x, at.y) + 0.10, at.y)
	ex.velocity = Vector3.ZERO
	await _frames(6)
