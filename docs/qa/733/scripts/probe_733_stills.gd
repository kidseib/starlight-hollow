extends "res://tools/qa/qa_base.gd"

## Piece 733 build proof stills FROM INSIDE THE EXPORTED PACK (engine --main-pack
## on the exported StarlightHollow.exe, mode=main-pack): 6 views x 2 hours
## (low-tide = day, green-noon = noon) written as 733-<view>-<day|noon>.png.
##  - hollow-moonstone: the north moon stones standing on their collar feet
##    (camera from the 731 fix1-moonstone still: stand (7.35, 30.7), look 1.15 m
##    above ground at (7.35, 27.45))
##  - hollow-court-orbs: the raised Wishing court glow orbs (731 fix3-glow view:
##    stand (3.1, 16.0), look 0.45 m above ground at (5.59, 13.39))
##  - hollow-arrival, hollow-observatory, cove-arrival, meadow-arrival
## Env: STARLIGHT_QA_733_STILLS = stills folder. Prints lines tagged QA733.
## Args: <stills_dir> (used when the env var is empty).

const VIEWS := [
	["hollow-moonstone", "hollow", 7.35, 30.7, 7.35, 27.45, 1.15],
	["hollow-court-orbs", "hollow", 3.1, 16.0, 5.59, 13.39, 0.45],
	["hollow-arrival", "hollow", 0.0, 32.5, 0.0, 20.0, 1.4],
	["hollow-observatory", "hollow", 5.4, 26.2, 10.0, 23.0, 1.2],
	["cove-arrival", "cove", 0.0, 30.0, 0.0, 14.0, 2.4],
	["meadow-arrival", "meadow", 0.0, 28.0, 0.0, 14.0, 2.0],
]
const HOURS_SHOW := ["low-tide", "green-noon"]
const LABEL_HOUR := {"low-tide": "day", "green-noon": "noon"}

var stills_dir := ""


func _scenario() -> void:
	stills_dir = OS.get_environment("STARLIGHT_QA_733_STILLS")
	var args := OS.get_cmdline_user_args()
	if stills_dir.is_empty() and args.size() > 0:
		stills_dir = args[0]
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	print("QA733 stills dir=%s packed=%s version=%s display=%s" % [stills_dir, str(packed), vs, DisplayServer.get_name()])
	_check(packed, "Stills probe runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.128", "Pack project version string is godot-alpha.11.128 (%s)" % vs)
	_check(not stills_dir.is_empty() and DirAccess.dir_exists_absolute(stills_dir), "Stills folder exists (%s)" % stills_dir)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_force_play()
		await _frames(2)
	_force_play()
	await _seconds(0.5)
	var cur := ""
	for v: Array in VIEWS:
		var tag: String = str(v[0])
		var zone: String = str(v[1])
		if zone != cur:
			game._load_island(zone)
			await _wait_island(zone)
			if not explorer.third_person:
				explorer.toggle_view()
				await _frames(6)
			cur = zone
			_check(is_instance_valid(game.island) and game.island.id == zone, "733 stills loaded %s" % zone)
		var island = game.island
		var sx: float = float(v[2])
		var sz: float = float(v[3])
		var lx: float = float(v[4])
		var lz: float = float(v[5])
		var look := Vector3(lx, float(island._ground_at(lx, lz)) + float(v[6]), lz)
		for hour: String in HOURS_SHOW:
			if island.hour != null:
				island.hour.apply_hour(hour, false)
			await _place_shot(island, sx, sz, look)
			await _seconds(0.5)
			var nm := "733-%s-%s.png" % [tag, str(LABEL_HOUR.get(hour, hour))]
			await _save_still(nm)
			var exists := FileAccess.file_exists(stills_dir.path_join(nm))
			var sz_kb := 0
			if exists:
				sz_kb = int(FileAccess.get_file_as_bytes(stills_dir.path_join(nm)).size() / 1024)
			print("QA733 still %s bytes=%d" % [nm, sz_kb])
			_check(exists and sz_kb > 10, "Still saved %s (%d KB)" % [nm, sz_kb])
	print("QA733 stills done")
	_complete()


func _force_play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_force_play()
	game.hud.visible = false


func _place_shot(island, sx: float, sz: float, look: Vector3) -> void:
	_force_play()
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(sx, float(island._ground_at(sx, sz)) + 0.10, sz)
	explorer.third_person = true
	_aim_shot_at(look)
	await _seconds(0.6)
	explorer.camera.make_current()
	await _frames(10)
	game.hud.visible = false


func _save_still(name_text: String) -> void:
	if stills_dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	game.hud.visible = false
	for i in 3:
		await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	img.convert(Image.FORMAT_RGB8)
	img.save_png(stills_dir.path_join(name_text))
