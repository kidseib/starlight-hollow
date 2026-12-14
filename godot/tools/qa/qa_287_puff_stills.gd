extends "res://tools/qa/qa_base.gd"

## 287: stills of the three authored wind uses, before and after the puff, so a
## person can see what the child sees: the thing that moves, and the way it
## opens. Six frames, one pair per zone.
##
##   qa.ps1 -Out build/qa/287/stills -Scenario tools/qa/qa_287_puff_stills.gd

const STAND_BACK := 3.8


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
	print("SHOT287 name=%s result=%d bytes=%d size=%dx%d" % [name, result, bytes, image.get_width(), image.get_height()])
	_check(result == OK and bytes > 20000, "%s saved (%d bytes)" % [name, bytes])


func _await_zone(want: String) -> void:
	var started := Time.get_ticks_msec()
	while str(game.save.zone) != want and Time.get_ticks_msec() - started < 40000:
		await physics_frame
	print("TRAVEL287 want=%s got=%s took_ms=%d" % [want, str(game.save.zone), Time.get_ticks_msec() - started])
	_check(str(game.save.zone) == want, "Travel to %s arrived" % want)


## Stand the child in front of the use, facing it, and let the chase camera
## settle. The prop is 3.8 m ahead, so the shot holds the child and the prop.
func _stand_before(uses: WindUses) -> Vector3:
	var at: Vector3 = uses.anchor
	var spot := at + Vector3(STAND_BACK, 0.0, 0.0)
	spot.y = uses._ground_at(spot.x, spot.z) + 0.12
	explorer.global_position = spot
	explorer.rotation.y = atan2(-(at.x - spot.x), -(at.z - spot.z))
	explorer.look_pitch = 0.0
	explorer.velocity = Vector3.ZERO
	await _frames(26)
	return at


func _shoot(zone: String, tag: String) -> void:
	game._request_travel(zone)
	await _await_zone(zone)
	await _seconds(1.2)
	var uses = game.wind_uses
	_check(is_instance_valid(uses) and str(uses.zone_id) == zone, "%s has its wind use" % zone)
	if not is_instance_valid(uses):
		return
	var at := await _stand_before(uses)
	print("PUFF287_STILL zone=%s anchor=(%.2f,%.2f,%.2f) props=%d" % [zone, at.x, at.y, at.z, uses.props.size()])
	await _snap("287-%s-before" % tag)
	var before: bool = uses.authored.solved
	explorer.pending_puff = true
	await _frames(34)
	_check(uses.authored.solved and not before, "%s: one puff moves the authored prop" % zone)
	print("PUFF287_STILL zone=%s solved=%s hits=%d lifts=%d" % [zone, str(uses.authored.solved), uses.authored.hits, explorer.puff_lifts])
	await _snap("287-%s-after" % tag)


func _scenario() -> void:
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives before the stills")
	await _seconds(1.5)
	await _shoot("meadow", "meadow-pinwheel")
	await _shoot("falls", "falls-log")
	await _shoot("words", "words-bird")
