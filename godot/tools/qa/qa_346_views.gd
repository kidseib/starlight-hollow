extends "res://tools/qa/qa_base.gd"

## 346: three fixed 1280x720 views, before and after the world-read pass.
##   346-pads-sign       the Falls stand 288/170-01 use, looking back at the
##                       "Sunbeam Meadow" arch sign above the shelf pads.
##   346-market-close    the 170-08 free camera at (4.6, +2.2, 9.0), fov 66,
##                       over the child standing at (6.4, 6.4).
##   346-lantern-column  the 170-04 Words glade at dusk, the child's own third-
##                       person camera from the arrival stand.
## The packed 170 framing is shot separately by qa_346_packed.gd.
##
##   qa.ps1 -Out build/qa/346-before-views -Scenario tools/qa/qa_346_views.gd
##   qa.ps1 -Out build/qa/346-after-views  -Scenario tools/qa/qa_346_views.gd

const SHOTS := ["346-pads-sign", "346-market-close", "346-lantern-column"]


func _scenario() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	root.size = Vector2i(1280, 720)
	await _skip_cinematic()
	await _wait_control()
	for i in 2400:
		if not is_instance_valid(game.hud) or game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	await _seconds(0.6)
	_ensure_playing()
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _falls_sign()
	await _market_close()
	await _lantern_column()
	for tag: String in SHOTS:
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == 1280 and img.get_height() == 720,
			tag + " is 1280x720 (%s)" % ("missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]))


func _falls_sign() -> void:
	await _go("falls")
	var island = game.island
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(8.2, float(island._ground_at(8.2, 20.6)) + 0.12, 20.6)
	explorer.rotation.y = atan2(-(7.0 - 8.2), -(21.6 - 20.6))
	await _seconds(0.7)
	var cam := Camera3D.new()
	cam.fov = 64.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = Vector3(12.0, float(island._ground_at(12.0, 18.0)) + 2.0, 18.0)
	cam.look_at(Vector3(7.0, float(island._ground_at(7.0, 21.6)) + 0.9, 21.6), Vector3.UP)
	cam.make_current()
	await _frames(12)
	await _capture("346-pads-sign")
	for node: Node in game.find_children("*", "Label3D", true, false):
		var label := node as Label3D
		if label != null and label.is_visible_in_tree() and label.text.replace("\n", " ").strip_edges().to_lower() == "sunbeam meadow":
			var plate := label.get_parent().get_node_or_null("TitlePlate") as Node3D
			print("VIEW346 sign text=%s screen=%s size=%s font=%d pixel=%.4f outline=%d plate=%s" % [
				label.text.replace("\n", " / "), str(cam.unproject_position(label.global_position).round()),
				str(label.global_position.round()), label.font_size, label.pixel_size, label.outline_size,
				str(plate.global_position.round()) if plate != null else "none",
			])
	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(3)


func _market_close() -> void:
	await _go("meadow")
	game.progress.story["hour"] = ""
	if game.island.get("hour") != null:
		game.island.hour.apply_hour("", false)
	var island = game.island
	var world: MeadowWorld = null
	var found := root.find_children("*", "MeadowWorld", true, false)
	if found.size() > 0:
		world = found[0] as MeadowWorld
	explorer.third_person = true
	explorer.velocity = Vector3.ZERO
	explorer.global_position = Vector3(6.4, float(island._ground_at(6.4, 6.4)) + 0.12, 6.4)
	explorer.rotation.y = atan2(-(8.6 - 6.4), -(4.6 - 6.4))
	explorer.look_pitch = -0.05
	await _seconds(0.7)
	var cam := Camera3D.new()
	cam.fov = 66.0
	cam.far = 310.0
	game.add_child(cam)
	cam.global_position = Vector3(4.6, float(island._ground_at(4.6, 9.0)) + 2.2, 9.0)
	cam.look_at(Vector3(8.6, float(island._ground_at(8.6, 4.6)) + 1.2, 4.6), Vector3.UP)
	cam.make_current()
	await _frames(14)
	await _capture("346-market-close")
	print("VIEW346 market draws=%d prims=%d" % [
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])
	cam.queue_free()
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(3)


func _lantern_column() -> void:
	await _go("words")
	var island = game.island
	var world: MeadowWorld = null
	var found := root.find_children("*", "MeadowWorld", true, false)
	if found.size() > 0:
		world = found[0] as MeadowWorld
	game.progress.story["hour"] = "dusk"
	if island.get("hour") != null:
		island.hour.apply_hour("dusk", false)
	var at := AdventureContent.vec(island.definition.get("spawn", island.definition.center))
	at.y = float(island._ground_at(at.x, at.z)) + 0.12
	var middle := AdventureContent.vec(island.definition.center)
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.rotation.y = atan2(-(middle.x - at.x), -(middle.z - at.z))
	explorer.third_person = true
	await _seconds(0.9)
	explorer.camera.make_current()
	await _frames(10)
	await _capture("346-lantern-column")
	var cam: Camera3D = explorer.camera
	var lantern: Node = game.star_lantern
	if is_instance_valid(lantern):
		var sky: Node3D = lantern.sky
		var beacon: Node3D = lantern.beacon
		var base: Vector3 = lantern.destination_ground()
		var top := sky.global_position + Vector3(0, 8.0, 0)
		print("VIEW346 lantern cam=%s child=%s sky=%s base=%s" % [
			str(cam.global_position.round()), str(explorer.global_position.round()),
			str(sky.global_position.round()), str(base.round()),
		])
		for pair in [["sky", sky.global_position], ["beacon_top", top], ["body_top", sky.global_position + Vector3(0, 5.94, 0)],
				["body_bottom", sky.global_position + Vector3(0, -5.94, 0)], ["ground_base", base]]:
			var p: Vector3 = pair[1]
			var screen := cam.unproject_position(p)
			var in_frustum := cam.is_position_in_frustum(p)
			var behind := cam.is_position_behind(p)
			print("VIEW346 lantern_pt=%s world=%s screen=%s in=%s behind=%s" % [
				String(pair[0]), str(p.round()), str(screen.round()), str(in_frustum), str(behind),
			])
	if is_instance_valid(explorer.camera):
		explorer.camera.make_current()
	await _frames(2)
