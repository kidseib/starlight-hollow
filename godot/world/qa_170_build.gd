extends Node

## Packaged proof for the 11.42 build (170). It runs inside the exported game,
## not the editor.
##
##   StarlightHollow.exe --qa-build-170 --qa-out=<folder> --data-root=<folder>
##       --qa-no-focus-pause --resolution 1920x1080 --audio-driver Dummy
##
## It proves the new content is in the shipped pack: both shelf pads stand at
## their merged spots, each one lands a child who touches nothing on the 3.19 m
## shelf top, the wind column still lifts, and the three dress passes are built
## and keep their beds clear. It also saves nine stills through the game's own
## viewport. It writes no progress: point --data-root at a throwaway folder.
##
## 289: five of the nine stands are 288's (market 07 and 08, Falls 01, 02 and 03),
## moved in here so the next build shoots the reframed pictures instead of the
## 11.57 ones. 293 moved 09's stand onto the bridge deck planks; the other three
## stands are unchanged. A probe can drive this script
## with `driven = true`, which stops it auto-running and stops it quitting the
## tree, so the stills can be retaken without cutting a build.
## `world/` is used, not `tools/`, because the export preset excludes tools/*
## and tests/*.

const BED_RADIUS := 1.6

var game: Node
var out_dir := ""
var stills: Array[String] = []
var checks := 0
var failures := 0
## True when a QA probe owns this run: it calls `_run()` itself and the script
## neither starts on its own nor quits the tree at the end.
var driven := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if driven:
		return
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
	await get_tree().create_timer(0.8).timeout
	_run()


func _check(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("PASS %s" % what)
	else:
		failures += 1
		print("FAIL %s" % what)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _seconds(value: float) -> void:
	await get_tree().create_timer(value).timeout


## 605: stop the audio beds, let about 0.25 s pass (one audio mix step), then
## quit with `code`. Godot 4.7.2 frees a stopped playback on its next mix step
## and stops the audio driver first at shutdown, so quitting right here leaked
## the three beds as `6 ObjectDB instances were leaked at exit` (piece 604).
func _quit_after_audio(code: int) -> void:
	if is_instance_valid(game):
		if is_instance_valid(game.voice):
			game.voice.stop()
		if is_instance_valid(game.sound):
			game.sound.stop()
	await _seconds(0.25)
	get_tree().quit(code)


func _run() -> void:
	print("BUILD170_EXPORT engine=%s version=%s renderer=%s adapter=%s window=%s data=%s" % [
		Engine.get_version_info().string,
		str(ProjectSettings.get_setting("application/config/version", "")),
		RenderingServer.get_current_rendering_method(),
		RenderingServer.get_video_adapter_name(),
		str(DisplayServer.window_get_size()),
		StoragePaths.root(),
	])
	_check(is_instance_valid(game), "the exported build boots its own game scene")
	if not is_instance_valid(game):
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		await _quit_after_audio(1)
		return
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _seconds(0.8)
	if game.has_method("_begin_play"):
		game._begin_play()
	await _seconds(0.6)
	# A windowed boot finishes the cold open behind its veil, so wait for real
	# control before anything is measured or photographed.
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(game.explorer) and not game.explorer.active and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	var in_control: bool = is_instance_valid(game.explorer) and game.explorer.active
	_check(in_control, "the exported build hands the child control (active=%s)" % str(in_control))
	if not in_control:
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		await _quit_after_audio(1)
		return
	game.explorer.set_active(true)
	# The stills are of the place, not of the caption band: the HUD would cover the
	# pad in the ride frame and put an unrelated lesson line over every shot.
	if is_instance_valid(game.hud):
		game.hud.visible = false
	await _frames(30)
	# The Falls, timed: this is the world build of the island in the shipped pack.
	var started := Time.get_ticks_msec()
	game._travel("falls")
	var build_ms := Time.get_ticks_msec() - started
	await _seconds(1.0)
	var island = game.island
	_check(is_instance_valid(island) and island.id == "falls", "the exported build reaches Tallybrook Falls")
	if not is_instance_valid(island) or island.id != "falls":
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		await _quit_after_audio(2)
		return
	print("BUILD170_EXPORT falls_build_ms=%d" % build_ms)
	var ex = game.explorer
	var shelf = island.ledge
	var top_y := float(shelf.top)
	var centre := Vector2(shelf.position.x, shelf.position.z)
	print("BUILD170_SHELF at=(%.2f, %.2f, %.2f) top=%.3f" % [shelf.position.x, shelf.position.y, shelf.position.z, top_y])
	# 1. Both shelf pads, and the trail pad, at their merged spots. A position is
	# compared, not a comment: 0.02 m is the print's own rounding.
	var pads: Array = island.bounce_pads
	_check(pads.size() == 3, "the shipped Falls carries three leaf pads (%d)" % pads.size())
	var south = _pad_named(island, "pad-shelf-south")
	var north = _pad_named(island, "pad-shelf-north")
	var trail = _pad_named(island, "pad-trail")
	_check(is_instance_valid(south) and is_instance_valid(north) and is_instance_valid(trail), "the shipped Falls names all three pads")
	if not (is_instance_valid(south) and is_instance_valid(north) and is_instance_valid(trail)):
		print("BUILD170_EXPORT ok=false checks=%d failures=%d" % [checks, failures])
		await _quit_after_audio(3)
		return
	for pair in [[south, "pad-shelf-south", 7.0, 24.0], [north, "pad-shelf-north", 7.0, 20.2], [trail, "pad-trail", 9.2, 28.4]]:
		var pad: Node3D = pair[0]
		var want_x := float(pair[2])
		var want_z := float(pair[3])
		var dx := absf(pad.position.x - want_x)
		var dz := absf(pad.position.z - want_z)
		print("BUILD170_PAD id=%s at=(%.3f, %.3f, %.3f) ground=%.3f aim=%s" % [
			String(pair[1]), pad.position.x, pad.position.y, pad.position.z, float(pad.ground), str(pad.aim),
		])
		_check(dx <= 0.02 and dz <= 0.02, "the shipped %s stands at (%.1f, %.1f) — off by (%.3f, %.3f) m" % [String(pair[1]), want_x, want_z, dx, dz])
	# Both shelf pads aim at the top's centre; the trail pad aims nowhere.
	for pad: Node3D in [south, north]:
		var aimed: bool = pad.aim != Vector3.INF and Vector2(pad.aim.x, pad.aim.z).distance_to(centre) <= 0.05 and absf(pad.aim.y - top_y) <= 0.05
		_check(aimed, "the shipped %s aims at the shelf top (aim %s, top centre (%.2f, %.2f, %.2f))" % [String(pad.id), str(pad.aim), centre.x, top_y, centre.y])
	_check(trail.aim == Vector3.INF, "the shipped trail pad still aims nowhere (straight up)")
	# 2. Scene order in the shipped pack: the pads are in the tree before the
	# Falls dress, because the dress reads its beds off the live pads.
	var dress_ok: bool = is_instance_valid(island.falls_dress)
	_check(dress_ok, "the shipped Falls builds its ground dress")
	if dress_ok:
		var order_ok: bool = south.get_index() < island.falls_dress.get_index() and north.get_index() < island.falls_dress.get_index()
		_check(order_ok, "the shipped pads stand in the tree before the Falls dress (pad %d, dress %d)" % [south.get_index(), island.falls_dress.get_index()])
		var facts := _dress_facts(island.falls_dress)
		# The dummy renderer of a headless run keeps no readable instance
		# transforms, so a bed measure taken there is a number about nothing. The
		# test is spent only in a real window, and the log says so.
		var measurable: bool = DisplayServer.get_name() != "headless"
		print("BUILD170_DRESS id=falls nodes=%d instances=%d measured=%s" % [
			int(facts.nodes), int(facts.instances), str(measurable),
		])
		_check(int(facts.instances) > 0, "the shipped Falls dress carries pieces (%d instances in %d nodes)" % [int(facts.instances), int(facts.nodes)])
		if measurable:
			var beds := _bed_vertices(island.falls_dress, pads)
			print("BUILD170_BED id=falls radius=%.1f vertex_in_bed=%d tall_in_bed=%d closest_vertex=%.3f at=(%.2f, %.2f, %.2f)" % [
				BED_RADIUS, int(beds.near), int(beds.tall), float(beds.closest),
				beds.closest_at.x, beds.closest_at.y, beds.closest_at.z,
			])
			_check(int(beds.tall) == 0, "no tall Falls dress vertex stands inside a pad bed (%d tall of %d inside, closest %.2f m of %.1f)" % [int(beds.tall), int(beds.near), float(beds.closest), BED_RADIUS])
		else:
			print("BUILD170_DRESS id=falls beds unmeasured reason=headless")
	# 3. The north pad from the chase camera, before anything is flown: she stands
	# 4.6 m east and 2.2 m south of it on the floor and faces the leaf bed, so the
	# frame is the real camera and her body does not sit on top of the pad.
	# 289: 288's stand. The camera stands east of the pads at (12.0, +2.0, 18.0),
	# fov 64, with the WindPerch behind it, and the child stands on the ground at
	# (8.2, 20.6) facing the pads so she is a figure in the frame, not a shape on
	# top of the subject.
	ex.third_person = true
	if ex.has_method("_apply_view"):
		ex._apply_view()
	ex.velocity = Vector3.ZERO
	var sign_stand := Vector3(8.2, float(island._ground_at(8.2, 20.6)) + 0.12, 20.6)
	ex.global_position = sign_stand
	ex.rotation.y = atan2(-(7.0 - sign_stand.x), -(21.6 - sign_stand.z))
	await _seconds(0.7)
	var sign_view := Camera3D.new()
	sign_view.fov = 64.0
	sign_view.far = 310.0
	game.add_child(sign_view)
	sign_view.global_position = Vector3(12.0, float(island._ground_at(12.0, 18.0)) + 2.0, 18.0)
	sign_view.look_at(Vector3(7.0, float(island._ground_at(7.0, 21.6)) + 0.9, 21.6), Vector3.UP)
	sign_view.make_current()
	await _frames(8)
	# 246: the name says the place and what is in the frame — the Meadow's two leaf
	# pads with the "Sunbeam Meadow" sign and the numbered stone between them.
	await _still("170-01-meadow-pads-sign")
	print("BUILD170_PAD_VIEW pad=%s child=%s camera=%s" % [
		str(north.position), str(ex.global_position.round()), str(sign_view.global_position.round()),
	])
	sign_view.queue_free()
	ex.camera.make_current()
	await _frames(2)
	# 4. The south pad: a child stands on it, touches nothing, and comes down on
	# the top.
	await _no_input_landing(ex, south, top_y, centre, "south", "")
	# 5. The north pad, the same way, and the ride still from 288's stand. The
	# shelf stands at (4.2, 24) between a camera west of the south pad and the
	# south pad itself, so a ride shot of the south pad is a shot of the shelf's
	# own side; the north pad at (7.0, 20.2) has the clear line. 246: she is in
	# the air over the sun-wheel plinth, so the name says that.
	await _no_input_landing(ex, north, top_y, centre, "north", "170-02-meadow-sun-wheel-air")
	# 6. The wind still lifts from the shipped column.
	var column: Node3D = island.wind
	_check(is_instance_valid(column), "the shipped Falls carries the wind column")
	if is_instance_valid(column):
		var base_y := float(column.base_y)
		ex.third_person = true
		ex.velocity = Vector3(0, -1.35, 0)
		ex.global_position = Vector3(column.position.x, base_y + 1.4, column.position.z)
		ex.gliding = true
		ex.glide_time = 1.0
		ex.set_active(true)
		Input.action_press("jump")
		var ride_start: float = ex.global_position.y
		await _seconds(1.0)
		var after_one: float = ex.global_position.y
		var held_one: bool = ex.in_wind
		await _seconds(0.6)
		var ride_y: float = ex.global_position.y
		var held: bool = ex.in_wind
		print("BUILD170_WIND column=%s base=%.3f cap=%.3f start=%.3f one_s=%.3f ride=%.3f climb=%.3f caught=%d" % [
			str(column.position), base_y, float(column.cap_y), ride_start, after_one, ride_y,
			ride_y - ride_start, ex.wind_catches,
		])
		_check(held_one and held, "the shipped wind holds her inside the column")
		_check(ride_y - ride_start > 2.0, "the shipped wind still lifts her (%.2f m in 1.6 s)" % (ride_y - ride_start))
		var peak_y: float = ride_y
		for i in 90:
			await get_tree().physics_frame
			peak_y = maxf(peak_y, ex.global_position.y)
		_check(peak_y <= float(column.cap_y) + 0.10, "the shipped wind stops at its cap (peak %.2f, cap %.2f)" % [peak_y, float(column.cap_y)])
		Input.action_release("jump")
		await _frames(4)
	# 7. One wide Falls frame from a fixed camera, so the dress, both pads, the
	# shelf, the column and the perch are in one picture. She stands on the worn
	# way first: a wide shot of the place, with the child in it.
	# 290: 289's stand put two pale structures in the middle and the child at the
	# frame's right edge. The mill wheel and its pool are the Falls, and they are
	# north and west of the pads, so the camera now stands north-east of the child
	# and looks across her at the water: the wheel is the subject at the frame's
	# right edge, the pool behind her, and the WindPerch tower is behind the camera
	# instead of in the middle of the picture. She is 3.9 m from the lens at fov 66,
	# which makes her 1.5 m body 0.30 of the frame's height.
	ex.velocity = Vector3.ZERO
	ex.global_position = Vector3(-3.6, float(island._ground_at(-3.6, 19.8)) + 0.12, 19.8)
	ex.rotation.y = atan2(-(-7.6 - -3.6), -(16.6 - 19.8))
	await _seconds(0.5)
	var wide := Camera3D.new()
	wide.fov = 66.0
	wide.far = 310.0
	game.add_child(wide)
	wide.global_position = Vector3(-0.2, float(island._ground_at(-0.2, 21.9)) + 2.1, 21.9)
	wide.look_at(Vector3(-7.6, float(island._ground_at(-7.6, 16.6)) + 0.9, 16.6), Vector3.UP)
	wide.make_current()
	await _frames(8)
	await _still("170-03-falls-wide")
	print("BUILD170_WIDE_VIEW child=%s cam=%s fov=66" % [
		str(ex.global_position.round()), str(wide.global_position.round()),
	])
	wide.queue_free()
	ex.camera.make_current()
	# 8. The Words glade: travel there, prove its dress is in the pack too, and
	# shoot the real camera down the worn way.
	game._travel("words")
	await _seconds(1.0)
	var words = game.island
	_check(is_instance_valid(words) and words.id == "words", "the exported build reaches the Words glade")
	if is_instance_valid(words) and words.id == "words":
		var glade_ok: bool = is_instance_valid(words.words_dress)
		_check(glade_ok, "the shipped Words builds its ground dress")
		if glade_ok:
			var facts := _dress_facts(words.words_dress)
			print("BUILD170_DRESS id=words nodes=%d instances=%d" % [int(facts.nodes), int(facts.instances)])
			_check(int(facts.instances) > 0, "the shipped Words dress carries pieces (%d instances in %d nodes)" % [int(facts.instances), int(facts.nodes)])
		var at := AdventureContent.vec(words.definition.get("spawn", words.definition.center))
		at.y = float(words._ground_at(at.x, at.z)) + 0.12
		var middle := AdventureContent.vec(words.definition.center)
		ex.set_active(true)
		ex.global_position = at
		ex.velocity = Vector3.ZERO
		ex.rotation.y = atan2(-(middle.x - at.x), -(middle.z - at.z))
		ex.third_person = true
		await _seconds(0.8)
		ex.camera.make_current()
		await _frames(4)
		# 194: the glade at dusk, the hour the evening light is judged at, then night.
		game.progress.story["hour"] = "dusk"
		words.hour.apply_hour("dusk", false)
		await _seconds(0.8)
		await _frames(6)
		await _still("170-04-words-dusk")
		print("BUILD170_WORDS_VIEW child=%s camera=%s middle=%s" % [
			str(ex.global_position.round()), str(ex.camera.global_position.round()), str(middle.round()),
		])
		# 190: the same glade at night, so the cool fill is seen at the hour it was
		# made for — shaded sides blue-green, the lantern pools still honey-warm.
		game.progress.story["hour"] = "night"
		words.hour.apply_hour("night", false)
		await _seconds(0.9)
		await _frames(8)
		await _still("170-05-words-night")
		print("BUILD170_WORDS_NIGHT hour=%s ambient=%s" % [
			words.hour.current_hour(), str(game.get_node("Air").environment.ambient_light_color),
		])
	# 190: the arrival stand in the Meadow, the first frame a child sees the light in.
	game.progress.story["hour"] = ""
	game._travel("meadow")
	await _seconds(1.0)
	var hub = game.island
	_check(is_instance_valid(hub) and hub.id == "meadow", "the exported build returns to the Meadow")
	if is_instance_valid(hub) and hub.id == "meadow":
		var hub_middle := AdventureContent.vec(hub.definition.center)
		var hub_at: Vector3 = ex.global_position
		ex.set_active(true)
		ex.velocity = Vector3.ZERO
		ex.rotation.y = atan2(-(hub_middle.x - hub_at.x), -(hub_middle.z - hub_at.z))
		ex.third_person = true
		await _seconds(0.8)
		ex.camera.make_current()
		await _frames(4)
		await _still("170-06-meadow-arrival")
		print("BUILD170_MEADOW_VIEW child=%s camera=%s centre=%s" % [
			str(ex.global_position.round()), str(ex.camera.global_position.round()), str(hub_middle.round()),
		])
		# 194: the market from the path and from 5 m, and the far-bank lantern lit.
		# Same stands as the QA probe, so the shipped pack is judged on the frames a
		# child walks into. The lantern is lit in memory only: no save is written.
		# 289: 288's stands. 07 walks in from the south line at (6.9, 0.2) looking
		# north into the square, which puts the Star Tree behind the stalls instead
		# of across the left third; 08 is a free camera at (4.6, +2.2, 9.0) fov 66
		# over a child standing between the two stalls at (6.4, 6.4).
		ex.velocity = Vector3.ZERO
		ex.third_person = true
		ex.global_position = Vector3(6.9, float(hub._ground_at(6.9, 0.2)) + 0.12, 0.2)
		ex.rotation.y = atan2(-(7.4 - 6.9), -(6.6 - 0.2))
		await _seconds(0.7)
		ex.camera.make_current()
		await _frames(4)
		await _still("170-07-market-path")
		ex.global_position = Vector3(6.4, float(hub._ground_at(6.4, 6.4)) + 0.12, 6.4)
		ex.rotation.y = atan2(-(8.6 - 6.4), -(4.6 - 6.4))
		await _seconds(0.6)
		var square := Camera3D.new()
		square.fov = 66.0
		square.far = 310.0
		game.add_child(square)
		square.global_position = Vector3(4.6, float(hub._ground_at(4.6, 9.0)) + 2.2, 9.0)
		square.look_at(Vector3(8.6, float(hub._ground_at(8.6, 4.6)) + 1.2, 4.6), Vector3.UP)
		square.make_current()
		await _frames(8)
		await _still("170-08-market-close")
		square.queue_free()
		ex.camera.make_current()
		await _frames(2)
		var lantern: Node = game.find_child("BridgeLantern", true, false)
		_check(is_instance_valid(lantern), "the shipped pack carries the far-bank lantern")
		if is_instance_valid(lantern):
			var meadow_node: Node = lantern.get_parent().get_parent()
			meadow_node._apply_bridge_lantern(true, false)
			var globe: Vector3 = meadow_node.bridge_lantern_paper.global_position
			# 246: the gate, not the lantern post. The old stand faced the post 4 m
			# away, so her back filled the middle, the parapet took the right third
			# and the gate sat at the frame's edge; 239, 240 and 245 all named the
			# frame weak. She stands on the walked line 3.2 m short of the gate now
			# and faces it, and the frame is a free camera, because the chase
			# camera's sphere cast lifts it when ground or deck stands in the 4 m
			# behind her: over this deck it rose to 2.9 m and looked down about 25
			# degrees, which puts any gate level with it on the top edge. 170-03 is
			# already a free camera at fov 70, so the set still reads as one set.
			var gate: Vector3 = meadow_node.world.arch_point()
			var toward_deck := Vector3(PondBridgeFrame.CENTRE.x - gate.x, 0.0, PondBridgeFrame.CENTRE.z - gate.z).normalized()
			# 293: her stand is on the deck planks, 1.20 m in from the stone way and
			# 0.70 m off the centre line toward the pond. On the way the lip, the
			# walkway post and the hedge took her body down to head and shoulder; from
			# the planks she reads whole from head to feet, with the lit lantern at the
			# left third, the gate reading and both rails in frame. The deck half width
			# is 1.68 m, so 0.98 m of planks is left beside her.
			var across := Vector3(toward_deck.z, 0.0, -toward_deck.x)
			var stand: Vector3 = gate + toward_deck * 4.4 - across * 0.70
			# Her feet are on the deck's own top, not on the terrain below it: one
			# downward ray, her own body excluded.
			var drop: PhysicsRayQueryParameters3D = PhysicsRayQueryParameters3D.create(
				Vector3(stand.x, stand.y + 8.0, stand.z), Vector3(stand.x, stand.y - 8.0, stand.z), 1)
			drop.exclude = [ex.get_rid()]
			var floor: Dictionary = ex.get_world_3d().direct_space_state.intersect_ray(drop)
			stand.y = (float(floor.position.y) if not floor.is_empty() else float(hub._ground_at(stand.x, stand.z))) + 0.06
			ex.global_position = stand
			ex.velocity = Vector3.ZERO
			ex.rotation.y = atan2(-(gate.x - stand.x), -(gate.z - stand.z))
			await _seconds(0.8)
			ex.camera.make_current()
			await _frames(4)
			var gate_view := Camera3D.new()
			gate_view.fov = 70.0
			gate_view.far = 310.0
			game.add_child(gate_view)
			# 6.6 m from the gate on the walked line, on the same stand as 246, so the
			# gate, its banner and its lamps read as they did.
			# 290: the frame cut her at the shoulders. She stands on the risen stone
			# way, and from 2.4 m the way itself hid her body; the lens was also
			# aimed at the gate's head, so her feet fell past the bottom edge. The
			# camera is 3.6 m over her feet now and the aim is the gate's own foot
			# (+0.6 m), which puts her whole body inside the bottom edge and still
			# holds the posts, the crossbar, the lamps and the banner at fov 76.
			# 293: 3.40 m behind her at 2.90 m, fov 72, aimed 1.10 m up the gate. From
			# the planks the lens no longer has to look over the way's lip, so it can
			# sit lower and hold her whole body, the gate and the lantern at once.
			# 632: the lens is 9.8 m from the gate now (was 7.8), see below.
			# 632: at 7.8 m the Cove plate's top frame sat 46 px above the frame top
			# (1920x1050). The lens steps back 2.0 m along the deck, same fov 72 and
			# same aim: the whole Cove plate and its top frame are inside the frame
			# with a 45 px margin, the Grove plate and beam keep their gap, and she
			# stays head to feet in the lower centre.
			gate_view.fov = 72.0
			gate_view.global_position = gate + toward_deck * 9.8
			gate_view.global_position.y = ex.global_position.y + 2.9
			gate_view.look_at(Vector3(gate.x, float(meadow_node.world.height_at(gate.x, gate.z)) + 1.1, gate.z), Vector3.UP)
			gate_view.make_current()
			await _frames(8)
			await _still("170-09-bridge-lantern-lit")
			var shot_at: Vector3 = gate_view.global_position
			gate_view.queue_free()
			ex.camera.make_current()
			await _frames(2)
			print("BUILD170_LANTERN at=%s globe=%s gate=%s stand=%s cam=%s" % [
				str(lantern.global_position.round()), str(globe.round()), str(gate.round()),
				str(stand.round()), str(shot_at.round()),
			])
	print("BUILD170_EXPORT ok=%s checks=%d failures=%d stills=%s out=%s" % [
		str(failures == 0), checks, failures, str(stills), out_dir,
	])
	await _seconds(0.2)
	if not driven:
		await _quit_after_audio(0 if failures == 0 else 4)


## A child stands on the pad and touches nothing until she lands. Every number
## below is the exported build's own: one launch, a rise above a jump, a landing
## on the top, a small miss and a soft descent.
func _no_input_landing(ex, pad: Node3D, top_y: float, centre: Vector2, tag: String, still_name: String) -> void:
	var launches_before: int = ex.pad_launches
	ex.velocity = Vector3.ZERO
	ex.global_position = Vector3(pad.position.x, float(pad.ground) + 0.12, pad.position.z)
	var start_y: float = ex.global_position.y
	var peak := start_y
	var fastest := 0.0
	var grabbed := 0
	var flew := false
	var landed_y := start_y
	var landed_at := centre
	for i in 150:
		await get_tree().physics_frame
		peak = maxf(peak, ex.global_position.y)
		grabbed = maxi(grabbed, int(ex.grab_state))
		if ex.spring_air:
			flew = true
			fastest = minf(fastest, ex.velocity.y)
		elif flew:
			landed_y = ex.global_position.y
			landed_at = Vector2(ex.global_position.x, ex.global_position.z)
			break
		if i == 40 and not still_name.is_empty():
			# The arc's own top, seen from the side so she is unmistakably in the
			# air over the pad. A still takes longer than a frame, so time stops
			# for the capture and the flight resumes straight after it.
			Engine.time_scale = 0.0
			# 289: 288's stand, west of the pad at (-1.0, +2.6, 25.5), fov 66, aimed at
			# the pad she launched from. 288 rode the north pad and this check rides
			# the south one, because this run has to land her on the shelf too, so
			# the camera follows the pad she is over rather than the frame's number.
			var ride := Camera3D.new()
			ride.fov = 66.0
			ride.far = 310.0
			game.add_child(ride)
			ride.global_position = Vector3(-1.0, float(game.island._ground_at(-1.0, 25.5)) + 2.6, 25.5)
			ride.look_at(Vector3(pad.position.x, float(pad.ground) + 2.3, pad.position.z), Vector3.UP)
			ride.make_current()
			await _frames(2)
			await _still(still_name)
			print("BUILD170_RIDE_CAM pad=%s height=%.2f camera=%s" % [tag, ex.global_position.y - float(pad.ground), str(ride.global_position.round())])
			ride.queue_free()
			ex.camera.make_current()
			await _frames(1)
			Engine.time_scale = 1.0
	var launched: int = ex.pad_launches - launches_before
	var miss := landed_at.distance_to(centre)
	print("BUILD170_PAD_FLIGHT pad=%s rise=%.3f peak=%.3f landed=%.3f miss=%.3f descent=%.2f grabs=%d launches=%d" % [
		tag, peak - start_y, peak, landed_y, miss, fastest, grabbed, launched,
	])
	_check(launched == 1, "the shipped %s pad fires once on one landing (%d)" % [tag, launched])
	_check(flew, "the shipped %s pad throws her into the air" % tag)
	_check(peak - start_y > 3.0, "the shipped %s pad throws her above a jump (%.2f m)" % [tag, peak - start_y])
	_check(absf(landed_y - top_y) <= 0.20, "she comes down on the %.2f m shelf top (feet at %.2f m)" % [top_y, landed_y])
	_check(miss <= 0.60, "she comes down within 0.60 m of the top's centre (%.2f m)" % miss)
	_check(grabbed == 0, "she lands on the top without a grab (grab state %d)" % grabbed)
	# -7.0 m/s is the explorer's own hard-land line (`fall_speed < -7.0`), so this
	# is the game's line, not a number chosen for the probe.
	_check(fastest > -7.0, "the landing is soft, not a slam (descent %.2f m/s, hard line -7.0)" % fastest)


func _pad_named(island: Node, pad_name: String) -> Node3D:
	for pad in island.bounce_pads:
		if String(pad.id) == pad_name:
			return pad
	return null


## Counts the dress pieces. The bed itself is measured on vertices by
## `_bed_vertices`, because a bounding box is not what a child steps on.
func _dress_facts(root: Node) -> Dictionary:
	var nodes := 0
	var instances := 0
	var queue: Array[Node] = [root]
	while not queue.is_empty():
		var node: Node = queue.pop_back()
		for child in node.get_children():
			queue.append(child)
		if node == root:
			continue
		nodes += 1
		var multi := node as MultiMeshInstance3D
		if multi != null and multi.multimesh != null:
			instances += multi.multimesh.instance_count
		elif node is MeshInstance3D:
			instances += 1
	return {"nodes": nodes, "instances": instances}


## Every vertex the dress puts in the world, against each pad's bed: how many
## vertices stand inside BED_RADIUS of a bed, and how many of those are taller
## than 0.25 m over that pad's own ground. That is the claim the dress pass makes
## ("tall vertices inside a bed: 0"), measured on the vertices themselves, not on
## a box that overstates a round clump. The dummy renderer of a headless run
## keeps no readable instance transforms, so the call site spends this only in a
## window.
func _bed_vertices(root: Node, pads: Array) -> Dictionary:
	var beds: Array[Vector2] = []
	var grounds: Array[float] = []
	for pad: Node3D in pads:
		beds.append(Vector2(pad.position.x, pad.position.z))
		grounds.append(float(pad.ground))
	var near := 0
	var tall := 0
	var closest := 99.0
	var closest_at := Vector3.ZERO
	var queue: Array[Node] = [root]
	while not queue.is_empty():
		var node: Node = queue.pop_back()
		for child in node.get_children():
			queue.append(child)
		var multi := node as MultiMeshInstance3D
		if multi == null or multi.multimesh == null or multi.multimesh.mesh == null:
			continue
		var mesh: Mesh = multi.multimesh.mesh
		var verts := PackedVector3Array()
		for s in mesh.get_surface_count():
			var arrays := mesh.surface_get_arrays(s)
			if arrays.size() <= Mesh.ARRAY_VERTEX:
				continue
			verts.append_array(arrays[Mesh.ARRAY_VERTEX])
		if verts.is_empty():
			continue
		for i in multi.multimesh.instance_count:
			var spot: Transform3D = multi.global_transform * multi.multimesh.get_instance_transform(i)
			for v in verts:
				var point: Vector3 = spot * v
				for index in beds.size():
					var gap := Vector2(point.x, point.z).distance_to(beds[index])
					if gap < closest:
						closest = gap
						closest_at = point
					if gap <= BED_RADIUS:
						near += 1
						if point.y > grounds[index] + 0.25:
							tall += 1
	return {"near": near, "tall": tall, "closest": closest, "closest_at": closest_at}


func _still(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("BUILD170_STILL skipped name=%s reason=headless" % name)
		return
	var dir := out_dir
	if dir.is_empty():
		dir = StoragePaths.log_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var png := dir.path_join(name + ".png")
	DirAccess.remove_absolute(png)
	for i in 3:
		await RenderingServer.frame_post_draw
	var image := game.get_viewport().get_texture().get_image()
	if image == null:
		_check(false, "the still %s was captured" % name)
		return
	if image.save_png(png) == OK:
		stills.append(png)
		print("BUILD170_STILL name=%s size=%dx%d bytes=%d" % [name, image.get_width(), image.get_height(), FileAccess.get_file_as_bytes(png).size()])
	else:
		_check(false, "the still %s was captured" % name)
