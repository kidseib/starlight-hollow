extends "res://tools/qa/qa_base.gd"

## Piece 733: measure the Lantern Hollow StaticBody3D count on this tree before
## updating the 729 pack probe's body assertion (192 -> measured number).

func _scenario() -> void:
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	game._load_island("hollow")
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == "hollow" and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	var island = game.island
	_check(island != null and island.id == "hollow", "733 count loaded Lantern Hollow")
	var bodies: int = island.find_children("*", "StaticBody3D", true, false).size()
	var occ := 0
	var moon_solids := 0
	for n: Node in island.find_children("*", "StaticBody3D", true, false):
		if n.has_meta("camera_occluder"):
			occ += 1
		if String(n.name).begins_with("MoonSolid"):
			moon_solids += 1
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	var shadow := 0
	for n2: Node in island.find_children("*", "GeometryInstance3D", true, false):
		var g := n2 as GeometryInstance3D
		if g.is_visible_in_tree() and g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow += 1
	print("QA733 count version=%s engine_version=%s display=%s bodies_all=%d camera_occ=%d lights=%d shadow_casters=%d moon_solids=%d" % [
		str(ProjectSettings.get_setting("application/config/version", "?")),
		str(Engine.get_version_info().get("string", "?")), DisplayServer.get_name(),
		bodies, occ, lights, shadow, moon_solids])
	_check(true, "733 count finished")
	_complete()


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)
