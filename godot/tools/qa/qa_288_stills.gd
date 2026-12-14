extends "res://tools/qa/qa_base.gd"

## 288: the five stills the 11.57 audit called weak, retaken with the camera in a
## new place. Candidates are shot with an `a`/`b` suffix in one run so the frames
## can be compared side by side; the winner is re-shot under the 170 name.
##
## The world is not moved. Every number below is a stand or a camera, and the
## play layout is the layout 11.57 shipped.
##
##   qa.ps1 -Out build/qa/288/stills -Scenario tools/qa/qa_288_stills.gd

const SHOTS := {
	# The market: the child walks in from the path. 11.57 stood her at (1.2, 12.0)
	# and the Star Tree's trunk took the left third.
	# 288: the square is read from the south, down the way a child walks in. 11.57
	# stood her at (1.2, 12.0) and looked north-east, which put the Star Tree's
	# trunk in the left third; from the south line the tree is behind the stalls.
	"170-07-market-path": [
		{"stand": Vector3(6.9, 0.0, 0.2), "look": Vector3(7.4, 1.4, 6.6)},
	],
	"170-08-market-close": [
		{"stand": Vector3(6.4, 0.0, 6.4), "look": Vector3(8.6, 1.2, 4.6), "cam": Vector3(4.6, 2.2, 9.0), "fov": 66.0},
	],
}

## Free cameras for the Falls frames. The perch stands at (14, 0, 24) and is
## 6.4 m tall, so a camera that looks at the shelf from the east has it behind
## the camera and a camera that looks from the west has it in front of it.
const FALLS_CAMS := {
	"170-01-meadow-pads-sign": [
		{"at": Vector3(11.6, 2.0, 18.4), "look": Vector3(6.8, 0.6, 21.0), "fov": 64.0},
		{"at": Vector3(12.4, 3.0, 17.2), "look": Vector3(6.6, 0.4, 21.4), "fov": 70.0},
	],
	# 288: from the west the perch stands 7 m behind the pad the child is over, so
	# it is a column in the background and the ride is the subject.
	"170-02-meadow-sun-wheel-air": [
		{"at": Vector3(-1.0, 2.6, 25.5), "look": Vector3(7.0, 1.8, 22.0), "fov": 66.0},
	],
	"170-03-falls-wide": [
		{"at": Vector3(-4.0, 9.0, 20.0), "look": Vector3(8.0, 1.4, 23.0), "fov": 74.0},
	],
}


func _ground(x: float, z: float) -> float:
	return float(game.island._ground_at(x, z))


func _still(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	var bytes := 0
	if result == OK:
		var f := FileAccess.open(png, FileAccess.READ)
		if f != null:
			bytes = f.get_length()
			f.close()
	print("SHOT288 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


## A child standing at `stand`, facing `look`, and a free camera looking with her.
func _free_shot(name: String, stand: Vector3, look: Vector3, cam_at: Vector3, fov: float) -> void:
	var spot := Vector3(stand.x, _ground(stand.x, stand.z) + 0.12, stand.z)
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.rotation.y = atan2(-(look.x - spot.x), -(look.z - spot.z))
	explorer.look_pitch = -0.04
	await _seconds(0.5)
	var cam := Camera3D.new()
	cam.fov = fov
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = Vector3(cam_at.x, _ground(cam_at.x, cam_at.z) + cam_at.y, cam_at.z)
	cam.look_at(Vector3(look.x, _ground(look.x, look.z) + look.y, look.z), Vector3.UP)
	cam.make_current()
	await _frames(8)
	print("SHOT288 name=%s child=%s cam=%s fov=%.1f" % [name, str(spot.round()), str(cam.global_position.round()), fov])
	await _still(name)
	cam.queue_free()
	explorer.camera.make_current()
	await _frames(2)


func _chase_shot(name: String, stand: Vector3, look: Vector3) -> void:
	var spot := Vector3(stand.x, _ground(stand.x, stand.z) + 0.12, stand.z)
	explorer.global_position = spot
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	explorer.rotation.y = atan2(-(look.x - spot.x), -(look.z - spot.z))
	explorer.look_pitch = -0.05
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(6)
	print("SHOT288 name=%s child=%s cam=%s chase" % [name, str(spot.round()), str(explorer.camera.global_position.round())])
	await _still(name)


func _shots_for(zone: String) -> void:
	await _go(zone)
	await _seconds(1.0)
	for name: String in SHOTS:
		for i in SHOTS[name].size():
			var shot: Dictionary = SHOTS[name][i]
			if shot.has("cam"):
				await _free_shot(name, shot.stand, shot.look, shot.cam, float(shot.fov))
			else:
				await _chase_shot(name, shot.stand, shot.look)


func _falls_shots() -> void:
	await _go("falls")
	await _seconds(1.0)
	var island = game.island
	# 01: the pads from the east, so the perch is behind the camera.
	var c01: Dictionary = FALLS_CAMS["170-01-meadow-pads-sign"][0]
	await _free_shot("170-01-meadow-pads-sign", Vector3(8.2, 0.0, 20.6), Vector3(7.0, 0.9, 21.6), c01.at, c01.fov)
	# 02: a real ride on the north pad, caught near the top of its arc, from a
	# camera east of the pad: the perch is behind it.
	var pad: Node3D = null
	for p in island.bounce_pads:
		if String(p.id) == "pad-shelf-north":
			pad = p
	if pad != null:
		for i in 1:
			var c: Dictionary = FALLS_CAMS["170-02-meadow-sun-wheel-air"][i]
			explorer.velocity = Vector3.ZERO
			explorer.global_position = Vector3(pad.position.x, float(pad.ground) + 0.12, pad.position.z)
			await _frames(20)
			var name := "170-02-meadow-sun-wheel-air"
			var cam := Camera3D.new()
			cam.fov = float(c.fov)
			cam.far = 310.0
			game.add_child(cam)
			cam.global_position = Vector3(c.at.x, _ground(c.at.x, c.at.z) + float(c.at.y), c.at.z)
			cam.look_at(Vector3(c.look.x, _ground(c.look.x, c.look.z) + float(c.look.y), c.look.z), Vector3.UP)
			var shot := false
			for f in 150:
				await physics_frame
				if island.bounce_pads.size() > 0 and explorer.velocity.y <= 0.0 and explorer.global_position.y - float(pad.ground) > 2.0 and not shot:
					shot = true
					Engine.time_scale = 0.0
					cam.make_current()
					await _frames(2)
					print("SHOT288 name=%s height=%.2f cam=%s" % [name, explorer.global_position.y - float(pad.ground), str(cam.global_position.round())])
					await _still(name)
					Engine.time_scale = 1.0
					break
			cam.queue_free()
			explorer.camera.make_current()
			await _frames(4)
	# 03: the wide frame.
	var c03: Dictionary = FALLS_CAMS["170-03-falls-wide"][0]
	await _free_shot("170-03-falls-wide", Vector3(3.0, 0.0, 27.6), Vector3(7.5, 1.0, 22.5), c03.at, c03.fov)


func _scenario() -> void:
	while not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
	await _seconds(0.8)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _falls_shots()
	# The 11.57 market stills were taken in the Meadow's own daylight; the hour is
	# cleared here so the retake is the same light and the comparison is the frame.
	game.progress.story["hour"] = ""
	await _shots_for("meadow")
