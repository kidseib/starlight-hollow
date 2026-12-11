extends "res://tools/qa/qa_base.gd"

## Piece 178 stills for build 11.45: the black cover with its caption, the first
## controllable frame, the Meadow lantern dark, the same lantern once the pool has
## settled, and the Meadow lit beside the Grove's lantern still dark.

var dark_fog := 0.0


func _snap(name: String) -> void:
	var png := out_dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var result := image.save_png(png)
	_check(result == OK, "Saved %s.png" % name)


func _stand(lantern, back: float, up: float) -> void:
	var at: Vector3 = lantern.global_position
	explorer.global_position = at + Vector3(0.0, 0.0, back - 0.8)
	explorer.camera.global_position = at + Vector3(0.0, up, back)
	explorer.camera.look_at(at + Vector3(0.0, 0.9, 0.0), Vector3.UP)
	explorer.camera.make_current()


func _scenario() -> void:
	game.hud.captions_enabled = true
	await _frames(24)
	_check(is_instance_valid(game.cinematic) and game.cinematic.playing,
		"The cover is up on the opening frames")
	print("STORY stills caption=%s shown=%s" % [
		game.hud.caption.text.left(40), str(game.hud.caption_card.visible),
	])
	await _snap("178-01-black-cover-caption")
	var waited := 0
	while waited < 1200 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	print("STORY stills control_ms=%d" % int(game.time_to_control_ms))
	await _frames(10)
	await _snap("178-02-first-control")

	var lantern = game.island.zone_lantern
	if not is_instance_valid(lantern):
		_check(false, "The Meadow lantern exists")
		return
	_stand(lantern, 3.4, 2.2)
	await _frames(14)
	_check(not lantern.is_lantern_lit(), "The Meadow lantern is dark for its shot")
	dark_fog = game.get_node("Air").environment.fog_density
	await _snap("178-03-lantern-dark")
	lantern._pay()
	await _seconds(1.8)
	_check(lantern.is_lantern_lit(), "The Meadow lantern is lit for the next shot")
	print("STORY stills pool scale=%.2f alpha=%.3f fog=%.6f" % [
		lantern.pool.scale.x, lantern.pool_mat.albedo_color.a,
		game.get_node("Air").environment.fog_density,
	])
	await _snap("178-04-lantern-pool-settled")

	# The same stand from further back, so the lit Meadow reads as a place.
	_stand(lantern, 7.0, 3.0)
	await _frames(12)
	await _snap("178-05-meadow-lit")

	# The Grove's lantern, which this save never lit: the other half of the pair.
	# Only one zone is loaded at a time, so the island is swapped the same way
	# the game swaps it, then the stand is repeated there.
	game._load_island("grove")
	await _frames(20)
	var grove = game.island.zone_lantern
	if not is_instance_valid(grove):
		_check(false, "The Grove lantern exists")
		return
	explorer.global_position = grove.global_position + Vector3(0.0, 0.0, 2.6)
	explorer.camera.global_position = grove.global_position + Vector3(0.0, 2.1, 3.6)
	explorer.camera.look_at(grove.global_position + Vector3(0.0, 1.1, 0.0), Vector3.UP)
	explorer.camera.make_current()
	await _frames(14)
	_check(grove.zone == "grove", "The loaded zone is the Grove (%s)" % grove.zone)
	_check(not grove.is_lantern_lit(), "The Grove lantern is still dark")
	await _snap("178-06-grove-dark")
