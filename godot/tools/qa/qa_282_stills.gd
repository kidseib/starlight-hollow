extends "res://tools/qa/qa_base.gd"

## 282: the three standard stills on this tree. The bud-hold shot from
## `qa_280_stills.gd` is removed here, because the hold it needed was withdrawn
## in 281 — there is no hold to stand in any more.
##
##   qa.ps1 -Out build/qa/282/stills -Scenario tools/qa/qa_282_stills.gd

const STAND := Vector3(3.8, -0.49, 7.8)
const BUD := Vector3(0.0, 15.8, 4.0)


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
	print("SHOT282 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


func _stand(at: Vector3, target: Vector3, eye_height := 1.6) -> void:
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	await physics_frame
	explorer.camera.global_position = Vector3(at.x, at.y + eye_height, at.z)
	explorer.camera.look_at(target, Vector3.UP)
	explorer.camera.make_current()


func _await_zone(want: String) -> void:
	var started := Time.get_ticks_msec()
	while str(game.save.zone) != want and Time.get_ticks_msec() - started < 30000:
		await physics_frame
	print("TRAVEL282 want=%s got=%s took_ms=%d" % [want, str(game.save.zone), Time.get_ticks_msec() - started])
	_check(str(game.save.zone) == want, "Travel to %s arrived" % want)


func _scenario() -> void:
	var waited := 0
	while waited < 1400 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives before the stills")
	await _seconds(2.0)

	await _snap("282-01-meadow-start")

	await _stand(STAND, BUD)
	await _frames(24)
	await _snap("282-02-reveal-bud")

	game._request_travel("market")
	await _await_zone("market")
	await _seconds(1.5)
	explorer.camera.global_position = Vector3(-1.5, 3.4, 7.0)
	explorer.camera.look_at(Vector3(-1.5, 2.6, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(24)
	await _snap("282-03-market")
