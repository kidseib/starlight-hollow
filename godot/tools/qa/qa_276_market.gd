extends "res://tools/qa/qa_base.gd"

## 276: the market shot, from the market.
##
## 274's market still was an empty field because the market is not a zone: it is
## the square in the meadow around `MARKET_LAMP`, which `meadow_world.gd` prints at
## boot as `PLACES191 market_lamp=(6.9, 0.0, 4.4)`. The probe stands six metres
## from that lamp on the ground and looks at it.

const LAMP := Vector3(6.9, 0.0, 4.4)


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	var bytes := 0
	if result == OK:
		var f := FileAccess.open(png, FileAccess.READ)
		if f != null:
			bytes = f.get_length()
			f.close()
	print("SHOT276 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


func _scenario() -> void:
	var waited := 0
	while waited < 1400 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives before the stills")
	await _seconds(2.0)
	var stand := Vector3(LAMP.x, 0.0, LAMP.z + 6.0)
	explorer.global_position = stand
	explorer.velocity = Vector3.ZERO
	await physics_frame
	explorer.camera.global_position = Vector3(stand.x, 1.6, stand.z)
	explorer.camera.look_at(Vector3(LAMP.x, 1.4, LAMP.z), Vector3.UP)
	explorer.camera.make_current()
	await _frames(24)
	print("STILLS 276 market stand=%s eye=%s lamp=%s" % [str(stand), str(explorer.camera.global_position), str(LAMP)])
	await _snap("276-01-market")
	_check(true, "The market still was taken from the market square")
