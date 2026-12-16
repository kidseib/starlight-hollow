extends "res://tools/qa/qa_base.gd"

## Piece 351: one 1280x720 third-person still from the main walking line of every
## zone, plus the market, the bridge and the far gate. Used for the zone survey
## and for the matched before/after stills of the weakest zone.
##
##   qa.ps1 -Out build/qa/351-zone-reads -Scenario tools/qa/qa_351_zone_reads.gd

const EYE := 1.45
const SHOTS := [
	"351-01-meadow", "351-02-market", "351-03-grove", "351-04-peaks",
	"351-05-words", "351-06-cove", "351-07-falls", "351-08-bridge",
	"351-09-far-gate",
]
const ZONES := [
	["meadow", "351-01-meadow"],
	["grove", "351-03-grove"],
	["peaks", "351-04-peaks"],
	["words", "351-05-words"],
	["cove", "351-06-cove"],
	["falls", "351-07-falls"],
]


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
	explorer.third_person = true

	for entry in ZONES:
		var zone := String(entry[0])
		var tag := String(entry[1])
		if not await _go(zone):
			_check(false, "the probe reaches %s" % zone)
			continue
		await _seconds(1.2)
		var definition: Dictionary = game.island.definition
		var at := AdventureContent.vec(definition.spawn)
		# Stand 2 m inside the spawn ring on the centre line, as a child does
		# after the first steps into the zone.
		var stand := Vector2(at.x, at.z - 2.0)
		var ground: float = game.island._ground_at(stand.x, stand.y)
		var look_at := Vector3.ZERO
		var landmark_spec: Dictionary = definition.get("landmark", {})
		if landmark_spec.has("at") and zone != "grove":
			var mark := AdventureContent.vec(landmark_spec.at)
			look_at = Vector3(mark.x, float(game.island._ground_at(mark.x, mark.z)) + 2.0, mark.z)
		else:
			# The Grove landmark is 14 m east of the walking line. Shoot along
			# the line itself so the survey shows what a child walks toward.
			look_at = Vector3(definition.center[0], float(game.island._ground_at(definition.center[0], definition.center[2])) + 2.4, definition.center[2])
		await _play_shot(Vector3(stand.x, ground + 0.12, stand.y), look_at, tag)
		await _selected_shot(tag)

	await _go("meadow")
	await _seconds(1.0)
	await _market_shot()
	await _bridge_shots()

	for tag: String in SHOTS:
		var png := out_dir.path_join(tag + ".png")
		_check(FileAccess.file_exists(png), tag + " still was written")
		var img := Image.load_from_file(png)
		_check(img != null and img.get_width() == 1280 and img.get_height() == 720,
			tag + " is 1280x720 (%s)" % ("missing" if img == null else "%dx%d" % [img.get_width(), img.get_height()]))
	print("ZONE351_DONE stills=%d" % SHOTS.size())


func _selected_shot(tag: String) -> void:
	# Per-zone detail hook: nothing extra by default.
	if tag == "351-03-grove":
		var mark: Node3D = game.island.landmark
		if is_instance_valid(mark):
			print("ZONE351_LANDMARK zone=grove pos=%s kind=%s" % [str(mark.global_position.round()), String(game.island.definition.get("landmark", {}).get("kind", ""))])


func _market_shot() -> void:
	var island = game.island
	game.progress.story["hour"] = ""
	if island.get("hour") != null:
		island.hour.apply_hour("", false)
	var at := Vector3(6.4, float(island._ground_at(6.4, 6.4)) + 0.12, 6.4)
	await _play_shot(at, Vector3(8.6, float(island._ground_at(8.6, 4.6)) + 1.2, 4.6), "351-02-market")


func _bridge_shots() -> void:
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	if world == null:
		_check(false, "the Meadow world exists")
		return
	var along := Vector3(PondBridgeFrame.ALONG.x, 0.0, PondBridgeFrame.ALONG.y)
	var bridge := PondBridgeFrame.CENTRE
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = world.height_at(arch.x, arch.z)
	var look_gate := Vector3(arch.x, gate_ground + 2.35, arch.z)
	var near_stand := bridge + along * 9.0
	var near_ground: float = world.height_at(near_stand.x, near_stand.z)
	await _play_shot(Vector3(near_stand.x, near_ground + 0.12, near_stand.z), look_gate, "351-08-bridge")

	var gate_stand: Vector3 = bridge - along * (PondBridgeFrame.DECK_HALF + 0.4 + 2.6 + 6.5)
	var gate_stand_ground: float = world.height_at(gate_stand.x, gate_stand.z)
	await _play_shot(Vector3(gate_stand.x, gate_stand_ground + 0.12, gate_stand.z),
		Vector3(arch.x, gate_ground + 5.6, arch.z), "351-09-far-gate")


func _play_shot(at: Vector3, look: Vector3, tag: String) -> void:
	explorer.set_active(true)
	explorer.global_position = at
	explorer.velocity = Vector3.ZERO
	explorer.third_person = true
	_aim_at(look)
	await _seconds(0.7)
	explorer.camera.make_current()
	await _frames(12)
	await _capture(tag)
	var cam: Camera3D = explorer.camera
	print("ZONE351_STILL %s child=%s cam=%s look=%s zone=%s draws=%d prims=%d" % [
		tag, str(explorer.global_position.round()), str(cam.global_position.round()),
		str(look.round()), game.island.id,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])
