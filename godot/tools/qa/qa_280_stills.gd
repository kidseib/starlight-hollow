extends "res://tools/qa/qa_base.gd"

## 280: the standard three stills on the closed tree, plus a still taken inside the
## bud hold. There is no ring hold any more (piece 280 withdrew it), so there is no
## second hold still to take — that is said in the report, not faked here.
##
##   qa.ps1 -Out build/qa/280/stills -Scenario tools/qa/qa_280_stills.gd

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
	print("SHOT280 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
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
	print("TRAVEL280 want=%s got=%s took_ms=%d" % [want, str(game.save.zone), Time.get_ticks_msec() - started])
	_check(str(game.save.zone) == want, "Travel to %s arrived" % want)


func _scenario() -> void:
	var waited := 0
	while waited < 1400 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives before the stills")
	await _seconds(2.0)

	await _snap("280-01-meadow-start")

	await _stand(STAND, BUD)
	await _frames(24)
	await _snap("280-02-reveal-bud")

	# Inside the bud hold: stand 4.9 m from the beam, let the game open the hold
	# itself, and shoot while `hold_time` is still running.
	var beam: Variant = game.opening.beams.get("meadow-sunbeam-root") if is_instance_valid(game.opening) else null
	_check(beam is Node3D, "The bud beam exists")
	if beam is Node3D:
		var bud: Node3D = beam
		var from := Vector3(4.9, 0.0, 0.0)
		explorer.global_position = Vector3(bud.global_position.x + from.x, STAND.y, bud.global_position.z)
		explorer.velocity = Vector3.ZERO
		await physics_frame
		var guard := 0
		while explorer.hold_time <= 0.0 and guard < 120:
			await physics_frame
			guard += 1
		print("HOLD280 still open=%s beat=%s hold_time=%.3f dist=%.2f" % [
			str(explorer.hold_time > 0.0), explorer.hold_beat, explorer.hold_time,
			Vector2(explorer.global_position.x - bud.global_position.x, explorer.global_position.z - bud.global_position.z).length()])
		_check(explorer.hold_time > 0.0, "The bud hold is open for its still")
		explorer.camera.global_position = Vector3(explorer.global_position.x, STAND.y + 1.6, explorer.global_position.z)
		explorer.camera.look_at(BUD, Vector3.UP)
		explorer.camera.make_current()
		await _snap("280-03-inside-bud-hold")

	# The market, from 265's camera.
	game._request_travel("market")
	await _await_zone("market")
	await _seconds(1.5)
	explorer.camera.global_position = Vector3(-1.5, 3.4, 7.0)
	explorer.camera.look_at(Vector3(-1.5, 2.6, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(24)
	await _snap("280-04-market")
