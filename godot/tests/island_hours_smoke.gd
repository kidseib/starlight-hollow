# 647f: the sleepy ending check at the Page Puff story stand now aims the way a
# player aims: turn yaw and look_pitch until the chase camera centre ray (the
# reticle) is on the card, then let the game's own target tick run. The old
# check turned the private explorer.aim ray by hand (aim.look_at); since
# 647c/647d that ray starts at the child's head with a 1 cm length when the
# reticle is not on a zap target, so turning it by hand could not reach the
# card. The assertion strength is unchanged: the reticle picks the card, the
# shot ray from her head reaches it, the shot is not blocked and the card is on
# screen from the ordinary approach.
extends SceneTree

const GAME := preload("res://world/meadow.tscn")
const LandmarkArtBuilder := preload("res://world/adventure/landmark_art.gd")
const StaticBatch := preload("res://world/static_geometry_batch.gd")

var game
var explorer
var base := "user://island-hours-%d" % Time.get_ticks_usec()
var errors := 0


## 633: name the binary this test ran against, with its hash, so the log can
## prove which engine and pack/EXE produced its numbers (same line as qa_base's
## PROBE_BIN). Self-contained: sealed probes copy only the test beside qa_base.
func _report_bin() -> void:
	var exe := OS.get_executable_path()
	var args := OS.get_cmdline_args()
	var pack := ""
	for i in range(args.size() - 1):
		if args[i] == "--main-pack":
			pack = args[i + 1]
	var mode := "project"
	var exe_sha := FileAccess.get_sha256(exe) if FileAccess.file_exists(exe) else "missing"
	var pack_sha := "-"
	if not pack.is_empty():
		mode = "main-pack"
		pack_sha = FileAccess.get_sha256(pack) if FileAccess.file_exists(pack) else "missing"
	elif OS.has_feature("template"):
		mode = "exported-exe"
		pack = exe
		pack_sha = exe_sha
	else:
		# 635: the engine strips --main-pack from OS.get_cmdline_args(). A mounted
		# pack (project.binary, no project.godot) gets its path from probes.sh
		# via STARLIGHT_PROBE_PACK; a bare --main-pack run reports mode=packed.
		var envp := OS.get_environment("STARLIGHT_PROBE_PACK")
		if FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot"):
			if not envp.is_empty() and FileAccess.file_exists(envp):
				mode = "main-pack"
				pack = envp
				pack_sha = FileAccess.get_sha256(pack)
			else:
				mode = "packed"
	var version := "?"
	if FileAccess.file_exists("res://VERSION"):
		version = FileAccess.get_file_as_string("res://VERSION").strip_edges()
	elif mode != "project":
		version = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("PROBE_BIN mode=%s engine=%s engine_sha256=%s pack=%s pack_sha256=%s version=%s engine_version=%s" % [
		mode, exe, exe_sha, (pack if not pack.is_empty() else "-"), pack_sha, version,
		str(Engine.get_version_info().get("string", "?"))])


func _initialize() -> void:
	_report_bin()
	call_deferred("_run")


func _run() -> void:
	game = GAME.instantiate()
	game.save_base = base
	root.add_child(game)
	explorer = game.explorer
	await _frames(5)
	game._enter()
	await _frames(4)
	# Zap bursts are visual-only; turn them off so the test measures the hour
	# rules without leaving particle nodes alive at shutdown.
	explorer.reduced_motion = true
	_check(game.catalog.hours.size() == 7, "Seven authored hours are loaded")
	_check(HourRules.ORDER.size() == 7 and HourRules.is_valid("night"), "The hour ring validates its own keys")
	_check(not HourRules.is_valid("teatime"), "Unknown hours are rejected")
	_check(HourRules.next("night") == "dawn", "The hour ring wraps from night to dawn")
	_check(game.island.hour != null, "Meadow has its hourglass")
	_check(game.progress.hour_for("meadow") == "dawn", "Meadow starts at its authored dawn")

	# A future rotor that forgets its registry entry must not become a working
	# zero-angle rotor. Drive the production loud path with a dummy rotor: the
	# two ERROR lines below are the expected report, not a test failure; a
	# missing entry leaves its pose untouched and exposes no rotor.
	var missing_rest := LandmarkArtBuilder.rotor_rest("book")
	_check(missing_rest == LandmarkArtBuilder.ROTOR_REST_MISSING and not is_zero_approx(missing_rest), "A missing rotor_rest reports loudly and is refused, not silently zeroed")
	var probe := Node3D.new()
	probe.rotation.z = 0.7
	var refused := LandmarkArtBuilder.expose_rotor(probe, {})
	_check(refused == null and is_equal_approx(probe.rotation.z, 0.7) and not probe.has_meta("rest_z"), "A missing rotor declaration exposes no rotor and cannot become a working zero-angle wheel")
	var accepted := LandmarkArtBuilder.expose_rotor(probe, LandmarkArtBuilder.KINDS["wheel"], false)
	_check(accepted == probe and is_equal_approx(probe.rotation.z, 0.18) and probe.has_meta("rest_z"), "The wheel keeps its authored 0.18 rest angle")
	probe.free()

	var meadow_hour: IslandHour = game.island.hour
	_check(meadow_hour.target != null and meadow_hour.target.collision_layer == 2, "The hourglass is a standard layer-2 zap target")
	_check(explorer.collision_mask & meadow_hour.target.collision_layer == 0, "The walking body does not collide with the hourglass target")
	_check(explorer.aim.collision_mask & meadow_hour.target.collision_layer != 0, "The aim ray still sees the hourglass target")
	_check(meadow_hour.stand != null, "The hourglass has a physical stand")
	# Sweep the actual capsule through the glass; mask algebra alone would miss a
	# world collider that happens to share the target's footprint.
	var sweep_from := Transform3D(Basis(), meadow_hour.stand.global_position + Vector3(0, 0.08, 3.2))
	_check(not explorer.test_move(sweep_from, Vector3(0, 0, -3.2)), "The explorer capsule sweeps through the hourglass")
	var moods := {}
	for key: String in HourRules.ORDER:
		meadow_hour.apply_hour(key, false)
		var env: Environment = game.get_node("Air").environment
		var sky := env.sky.sky_material as ProceduralSkyMaterial
		var mood := "%s|%.3f|%s|%.2f|%s" % [
			sky.sky_top_color.to_html(false),
			env.fog_density,
			str(meadow_hour.stars.visible),
			game.get_node("Sun").light_energy,
			str(meadow_hour.lamp_light.visible),
		]
		_check(not moods.has(mood), "Hour %s has a distinct sky, fog, sun and lamp mood" % key)
		moods[mood] = true
	_check(moods.size() == 7, "All seven hours produce distinct moods")
	meadow_hour.apply_hour(game.progress.hour_for("meadow"), false)

	# Alpha 11.2 first find: the Moon Kettle only appears at night. The guard is
	# the hour gate, the custom trophy and the proximity discovery together.
	var kettle_spec: Dictionary = {}
	for candidate: Dictionary in game.catalog.zones["meadow"].secrets:
		if candidate.id == "meadow-kettle":
			kettle_spec = candidate
	_check(kettle_spec.get("hour", "") == "night", "The Moon Kettle is authored as a night-only secret")
	var found_line: Array = kettle_spec.get("found", [])
	_check(found_line.size() >= 2 and str(found_line[0]) == "secret-meadow-kettle", "The Moon Kettle names its authored baked line")
	_check(found_line.size() >= 2 and game.catalog.clip(str(found_line[0])) != null, "The Moon Kettle line has a shipped recording")
	var kettle := game.island.secrets.get("meadow-kettle") as Node3D
	_check(kettle != null, "The Moon Kettle exists before it is found")
	meadow_hour.apply_hour("dawn", false)
	await _frames(2)
	_check(kettle != null and not kettle.visible, "The Moon Kettle is hidden during the day")
	meadow_hour.apply_hour("night", false)
	await _frames(2)
	_check(kettle != null and kettle.visible, "The Moon Kettle appears at night")
	var teacup_spec: Dictionary = {}
	for candidate: Dictionary in game.catalog.zones["meadow"].secrets:
		if candidate.id == "meadow-teacup":
			teacup_spec = candidate
	var teacup_hours := HourRules.window(teacup_spec)
	_check(teacup_hours.size() == 2 and teacup_hours.has("dawn") and teacup_hours.has("green-noon"), "The Sun Teacup is authored for two daytime hours")
	var teacup_line: Array = teacup_spec.get("found", [])
	_check(teacup_line.size() >= 2 and game.catalog.clip(str(teacup_line[0])) != null, "The Sun Teacup line has a shipped recording")
	var teacup := game.island.secrets.get("meadow-teacup") as Node3D
	_check(teacup != null, "The Sun Teacup exists before it is found")
	_check(teacup != null and not teacup.visible, "The Sun Teacup sleeps at night")
	if kettle != null:
		explorer.global_position = kettle.global_position
		await _frames(3)
	_check(game.progress.discoveries.has("meadow-kettle"), "Reaching the Moon Kettle records the discovery")
	_check(not game.island.secrets.has("meadow-kettle"), "The found Moon Kettle leaves the world")
	var kettle_reload := AdventureSave.new(game.catalog, game.save_base)
	_check(kettle_reload.discoveries.has("meadow-kettle"), "A reload keeps the Moon Kettle discovery")
	_check(not is_instance_valid(kettle) or not kettle.is_visible_in_tree(), "The found Moon Kettle leaves the camera")
	# The daytime counterpart shares the same patch: one is asleep whenever the
	# other is awake, and both are findable by walking into them.
	meadow_hour.apply_hour("dawn", false)
	await _frames(2)
	_check(teacup != null and teacup.visible, "The Sun Teacup appears at dawn")
	meadow_hour.apply_hour("green-noon", false)
	await _frames(2)
	_check(teacup != null and teacup.visible, "The Sun Teacup stays through green noon")
	meadow_hour.apply_hour("mist", false)
	await _frames(2)
	_check(teacup != null and not teacup.visible, "The Sun Teacup hides outside its two hours")
	meadow_hour.apply_hour("dawn", false)
	await _frames(2)
	if teacup != null:
		explorer.global_position = teacup.global_position
		await _frames(3)
	_check(game.progress.discoveries.has("meadow-teacup"), "Reaching the Sun Teacup records the discovery")
	_check(not game.island.secrets.has("meadow-teacup"), "The found Sun Teacup leaves the world")
	# Alpha 11.4 first slice: Honey's nest is a character discovery, not a
	# landmark. It is already in the Meadow, reached with the same aim ray as
	# any prop, and its page is a separate Codex ledger from treasures.
	_check(game.honey_nest != null and game.honey_nest.name == "HoneyNest", "Honey's nest is built under the Star Tree")
	_check(game._hub_objects().has(game.honey_nest), "The Meadow hub owns the nest's visibility on other islands")
	var nest_twigs := game.honey_nest.find_child("NestTwigs", true, false) as MultiMeshInstance3D
	_check(nest_twigs != null and nest_twigs.multimesh != null and nest_twigs.multimesh.instance_count == 16, "The nest's sixteen twigs share one draw batch")
	_check(game.honey_nest_target is ZapTarget and game.honey_nest_target.name == "HoneyNestTarget" and game.honey_nest_target.collision_layer == 2, "Honey's nest is a named ordinary layer-2 zap target")
	_check(explorer.collision_mask & game.honey_nest_target.collision_layer == 0, "Honey's nest is not a walking obstacle")
	_check(explorer.aim.collision_mask & game.honey_nest_target.collision_layer != 0, "The aim ray sees Honey's nest")
	var nest_line: Array = game.HONEY_NEST_LINE
	_check(nest_line.size() == 2 and game.catalog.clip(str(nest_line[0])) != null, "Honey's nest line has a shipped recording")
	_check(str(nest_line[1]) == "That's my nest. I built it out of warm things. Do not make it weird.", "Honey's nest caption is exact")
	_check(not game.progress.story.has("honey-nest") and game.progress.story_pages.is_empty(), "Honey's nest starts unread")
	_check(is_instance_valid(game.honey_nest_light) and game.honey_nest_light.light_energy == 0.0, "Honey's nest is dark before the page is earned")
	_check(is_instance_valid(game.honey_nest_page) and not game.honey_nest_page.visible, "The nest page only appears after the discovery")
	# Stand on the Star Tree path and use the same target signal the E-key ray
	# fires; the native capture exercises the actual ray below.
	explorer.global_position = Vector3(2.8, game._ground_at(2.8, 8.6) + 0.08, 8.6)
	await _frames(2)
	explorer.camera.make_current()
	explorer.aim.look_at(game.honey_nest_target.global_position, Vector3.UP)
	explorer.aim.force_raycast_update()
	var treasures_before_nest := int(game.progress.treasure_totals().found)
	game.honey_nest_target.zap()
	await _frames(3)
	_check(game.progress.story.has("honey-nest"), "Zapping the nest records the character story flag")
	_check(game.progress.story_pages.has("honey-nest") and game.progress.story_pages.size() == 1, "Zapping the nest earns exactly one story page")
	_check(int(game.progress.treasure_totals().found) == treasures_before_nest, "The story page does not pay a treasure")
	_check(game.honey_nest_halo.visible and game.honey_nest_page.visible and game.honey_nest_light.light_energy >= 1.0, "The earned page leaves the nest warm, lit and holding its page")
	explorer.reduced_motion = true
	var still_light: float = game.honey_nest_light.light_energy
	var still_page: float = game.honey_nest_page.rotation.y
	await _frames(8)
	_check(is_equal_approx(game.honey_nest_light.light_energy, still_light) and not game.honey_nest_motes.emitting, "Reduced motion holds the nest light steady without motes")
	_check(is_equal_approx(game.honey_nest_page.rotation.y, still_page), "Reduced motion holds the story page still")
	var nest_reload := AdventureSave.new(game.catalog, game.save_base)
	_check(nest_reload.story.has("honey-nest") and nest_reload.story_pages.has("honey-nest"), "A reload keeps Honey's nest page")
	game.honey_nest_target.zap()
	await _frames(2)
	_check(game.progress.story_pages.size() == 1, "Re-reading the nest never pays a second page")
	var bad_hours := []
	for zone: String in game.catalog.zones:
		for spec: Dictionary in game.catalog.zones[zone].get("secrets", []):
			if not HourRules.window_is_valid(spec):
				bad_hours.append("%s:%s" % [zone, spec.id])
	_check(bad_hours.is_empty(), "Every authored secret hour window names real hours")
	_check(HourRules.window_is_valid({"hours": ["dawn", "dusk"]}), "A well-formed multi-hour window is valid")
	_check(not HourRules.window_is_valid({"hours": "night"}), "A bare string is not a valid hour window")
	_check(not HourRules.window_is_valid({"hours": [""]}), "A blank hour window entry is rejected")
	# The Codex ledger used to divide found secrets by the thirteen shelf slots,
	# so the Moon Kettle could push it past "13 / 13". It now counts every
	# authored secret and keeps the shelf total separate.
	var ledger_total := 0
	var ledger_found := 0
	for zone_id: String in game.catalog.zones:
		var zone: Dictionary = game.catalog.zones[zone_id]
		for secret: Dictionary in zone.secrets:
			# A second-run find is not in the world until its zone's star is saved,
			# so it is not a slot a first-run child can fill; the ledger agrees.
			if bool(secret.get("second_run", false)) and not game.progress.stars.has(zone_id):
				continue
			ledger_total += 1
			if game.progress.discoveries.has(secret.id):
				ledger_found += 1
	var ledger: Dictionary = game.progress.treasure_totals()
	_check(int(ledger.get("total", 0)) == ledger_total, "The treasure ledger counts every authored secret")
	_check(int(ledger.get("shelf_total", 0)) < int(ledger.get("total", 0)), "The shelf keepsakes are a separate, smaller set")
	game.hud.toggle_codex()
	game.hud.codex_page = 1
	game.hud._render_codex()
	var ledger_label := game.hud.codex_content.get_child(0) as Label
	_check(ledger_label != null and ledger_label.text == "Treasures   %d / %d" % [ledger_found, ledger_total], "The Codex renders every treasure against the real total")
	var shelf_label := game.hud.codex_content.get_child(1) as Label
	_check(shelf_label != null and shelf_label.text.begins_with("Shelf keepsakes"), "The Codex keeps the thirteen shelf keepsakes separate")
	game.hud._close_codex()
	meadow_hour.apply_hour(game.progress.hour_for("meadow"), false)

	var zones := ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]
	for zone: String in zones:
		if game.island.id != zone:
			game._travel(zone)
			await _frames(8)
		_check(game.island.id == zone, "Travelled to " + zone)
		_check(game.island.hour != null, zone + " has an hourglass")
		var hour: IslandHour = game.island.hour
		_check(hour.hour_key == game.progress.hour_for(zone), zone + " starts at its saved or authored hour")
		if zone == "grove":
			var bell := game.island.secrets.get("grove-between-bell") as Node3D
			var bell_spec: Dictionary = game.island.secret_specs.get("grove-between-bell", {})
			var bell_hours := HourRules.window(bell_spec)
			var bell_line: Array = bell_spec.get("found", [])
			_check(bell_hours.size() == 2 and bell_hours.has("dawn") and bell_hours.has("dusk"), "The Between Bell is authored for dawn and dusk")
			_check(bell_line.size() >= 2 and game.catalog.clip(str(bell_line[0])) != null, "The Between Bell line has a shipped recording")
			_check(bell != null, "The Between Bell exists before it is found")
			var saved_hour: String = game.progress.hour_for(zone)
			hour.apply_hour("green-noon", false)
			await _frames(2)
			_check(bell != null and not bell.visible, "The Between Bell is hidden at green noon")
			hour.apply_hour("dawn", false)
			await _frames(2)
			_check(bell != null and bell.visible, "The Between Bell appears at dawn")
			hour.apply_hour("dusk", false)
			await _frames(2)
			_check(bell != null and bell.visible, "The Between Bell rings again at dusk")
			if bell != null:
				explorer.global_position = bell.global_position
				await _frames(3)
			_check(game.progress.discoveries.has("grove-between-bell"), "Reaching the Between Bell records the discovery")
			_check(not game.island.secrets.has("grove-between-bell"), "The found Between Bell leaves the world")
			var bell_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(bell_reload.discoveries.has("grove-between-bell"), "A reload keeps the Between Bell discovery")
			hour.apply_hour(saved_hour, false)
			await _frames(2)
			# 444: the old authored storybook model is retired; the Grove landmark
			# now stands on the GroveStorybookShrine (the storybook the voiced
			# lines name and the star wick waits at). The old model and its
			# fallback slab are both gone.
			var shrine := game.island.find_child("GroveStorybookShrine", true, false) as Node3D
			var book_model := game.island.landmark.find_child("GroveStorybook", true, false) as Node3D
			_check(shrine != null and book_model == null, "The Grove landmark uses the storybook shrine (old book model retired)")
			# This test turns reduced motion on at boot to keep particles quiet, so
			# turn it off for the live wind-part proof and restore it afterwards.
			var wind_part := Node3D.new()
			wind_part.set_meta("rest_y", 0.0)
			var wind_parts := LandmarkArt.Parts.new()
			wind_parts.wind.append(wind_part)
			explorer.reduced_motion = false
			await _frames(3)
			LandmarkArt.tick_wind(wind_parts, 1.0, false)
			var moved := wind_part.rotation.y
			await _frames(14)
			_check(absf(moved) > 0.001, "Landmark wind parts move when reduced motion is off")
			explorer.reduced_motion = true
			LandmarkArt.tick_wind(wind_parts, 2.0, true)
			var still_a := wind_part.rotation.y
			LandmarkArt.tick_wind(wind_parts, 3.0, true)
			await _frames(20)
			_check(is_equal_approx(wind_part.rotation.y, still_a), "Reduced motion stills the landmark wind parts")
			wind_part.free()
			explorer.reduced_motion = true
			var ribbon := game.island.secrets.get("grove-moonribbon") as Node3D
			var ribbon_spec: Dictionary = game.island.secret_specs.get("grove-moonribbon", {})
			var ribbon_hours := HourRules.window(ribbon_spec)
			var ribbon_line: Array = ribbon_spec.get("found", [])
			_check(ribbon_hours.size() == 1 and ribbon_hours.has("night"), "The Moonribbon is authored for night")
			_check(ribbon_line.size() >= 2 and game.catalog.clip(str(ribbon_line[0])) != null, "The Moonribbon line has a shipped recording")
			_check(ribbon != null, "The Moonribbon exists before it is found")
			hour.apply_hour("dusk", false)
			await _frames(2)
			_check(ribbon != null and not ribbon.visible, "The Moonribbon is hidden at dusk")
			hour.apply_hour("night", false)
			await _frames(2)
			_check(ribbon != null and ribbon.visible, "The Moonribbon appears at night")
			var treasures_before := int(game.progress.treasure_totals().found)
			if ribbon != null:
				explorer.global_position = ribbon.global_position
				await _frames(3)
			_check(game.progress.discoveries.has("grove-moonribbon"), "Reaching the Moonribbon records the discovery")
			_check(not game.island.secrets.has("grove-moonribbon"), "The found Moonribbon leaves the world")
			var ribbon_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(ribbon_reload.discoveries.has("grove-moonribbon"), "A reload keeps the Moonribbon discovery")
			_check(int(game.progress.treasure_totals().found) == treasures_before + 1, "The Moonribbon increments the treasure ledger")
			hour.apply_hour(saved_hour, false)
			await _frames(2)
		if zone == "falls":
			var falls_saved_hour: String = game.progress.hour_for(zone)
			# Alpha 11.4 second character beat: Wick's Almost-Works Bench is a
			# real crank prop beside the mill, with one story page and a persistent
			# working state. The child reaches it with the ordinary layer-2 ray.
			var bench: WickBench = game.island.wick_bench
			_check(bench != null and bench.name == "WickBench", "Wick's Almost-Works Bench is built beside the Falls mill")
			_check(bench != null and bench.target is ZapTarget and bench.target.name == "WickBenchTarget" and bench.target.collision_layer == 2, "The bench crank is a named ordinary layer-2 zap target")
			_check(bench != null and game.island.wick_bench_target == bench.target, "The island exposes the bench target for real-ray checks")
			_check(bench != null and explorer.collision_mask & bench.target.collision_layer == 0, "The bench target is not a walking obstacle")
			_check(bench != null and explorer.aim.collision_mask & bench.target.collision_layer != 0, "The aim ray sees the bench crank")
			_check(bench != null and not bench.earned and not bench.page.visible and bench.lamp.light_energy == 0.0, "The bench starts unearned, dark and holding no page")
			var bench_line: Array = WickBench.LINE
			_check(bench_line.size() == 2 and game.catalog.clip(str(bench_line[0])) != null, "Wick's bench line has a shipped recording")
			_check(str(bench_line[1]) == "It works! ... For a given value of works.", "Wick's bench caption is exact")
			_check(not game.progress.story.has("wick-bench") and not game.progress.story_pages.has("wick-bench"), "Wick's bench starts unread")
			var bench_treasures := int(game.progress.treasure_totals().found)
			explorer.reduced_motion = true
			explorer.global_position = bench.global_position + bench.global_transform.basis.z * 2.0 + Vector3(0, 0.08, 0)
			explorer.camera.make_current()
			explorer.aim.look_at(bench.target.global_position, Vector3.UP)
			explorer.aim.force_raycast_update()
			_check(explorer.aim.get_collider() == bench.target, "The bench crank is visible from its ordinary approach")
			bench.target.zap()
			await _frames(3)
			_check(game.progress.story.has("wick-bench"), "The bench records its character story flag")
			_check(game.progress.story_pages.has("wick-bench") and game.progress.story_pages.size() == 2, "The bench earns one additional story page")
			_check(int(game.progress.treasure_totals().found) == bench_treasures, "The bench story page does not pay a treasure")
			_check(bench.earned and bench.sign.text == "WORKS*" and bench.page.visible and bench.lamp.light_energy > 0.0, "The earned bench flips its sign, shows its page and lights its lamp")
			var still_gear: float = bench.gear.rotation.z
			var still_bird: float = bench.bird.position.y
			await _frames(10)
			_check(is_equal_approx(bench.gear.rotation.z, still_gear) and is_equal_approx(bench.bird.position.y, still_bird), "Reduced motion holds the bench gear and bird")
			explorer.reduced_motion = false
			await _frames(12)
			_check(not is_equal_approx(bench.gear.rotation.z, still_gear), "The earned bench gear turns")
			explorer.reduced_motion = true
			bench.target.zap()
			await _frames(2)
			_check(game.progress.story_pages.size() == 2, "Re-zapping the bench never pays a second page")
			var bench_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(bench_reload.story.has("wick-bench") and bench_reload.story_pages.has("wick-bench"), "A reload keeps Wick's bench page")
			# Alpha 11.3 second slice: the authored mill wheel behind the
			# counting-wheel stand, and the dusk/night Last Drop at its foot.
			var wheel_model := game.island.landmark.find_child("FallsWheel", true, false) as Node3D
			var rotor := game.island.landmark.find_child("WheelRotor", true, false) as Node3D
			var wheel_meshes := wheel_model.find_children("*", "MeshInstance3D", true, false).size() if wheel_model else 0
			_check(wheel_model != null and rotor != null, "The Falls landmark uses the authored mill wheel")
			_check(wheel_meshes == 14, "The authored wheel is merged to 14 meshes (got %d)" % wheel_meshes)
			var bodies: Array = game.island.landmark.find_children("*", "StaticBody3D", true, false)
			_check(bodies.size() >= 6, "The authored wheel has plinth, pier, gantry and disc collision")
			var main_post := false
			var rear_post := false
			for body in bodies:
				var body3d := body as StaticBody3D
				if body3d == null:
					continue
				var collider := body3d.get_child(0) as CollisionShape3D
				if collider == null:
					continue
				var local_z: float = collider.position.z
				main_post = main_post or absf(local_z + 1.48) < 0.05
				rear_post = rear_post or absf(local_z - 0.64) < 0.05
			_check(main_post and rear_post, "The wheel collides with both authored post rows")
			var wheel_owned := true
			for body_name in ["WheelPlinth", "WheelDisc", "WheelPierL", "WheelPierR", "WheelGantryL", "WheelGantryR"]:
				var owned := game.island.landmark.get_node_or_null(body_name) as StaticBody3D
				wheel_owned = wheel_owned and owned != null and owned.get_parent() == game.island.landmark
			_check(wheel_owned, "Every wheel collision body belongs to the landmark")
			_check(game.island.landmark_target is ZapTarget and not game.island.wonder_line.is_empty(), "The wheel keeps its spoken wonder")
			if rotor != null and is_instance_valid(game.island.quest):
				# The mill is still while broken and turns only after the repair.
				explorer.reduced_motion = false
				var axle := rotor.global_position
				var rest := float(rotor.get_meta("rest_z", -1.0))
				_check(absf(rest - 0.18) < 0.001 and is_equal_approx(rotor.rotation.z, rest), "The wheel uses its authored rest angle")
				var wheel_was = rotor.rotation.z
				await _frames(10)
				_check(is_equal_approx(rotor.rotation.z, wheel_was), "The broken mill wheel stays still")
				var quest_was: bool = game.island.quest.complete
				game.island.quest.complete = true
				await _frames(12)
				_check(not is_equal_approx(rotor.rotation.z, wheel_was), "The repaired mill wheel turns")
				_check(rotor.global_position.distance_to(axle) < 0.001, "The repaired mill wheel turns about its axle")
				explorer.reduced_motion = true
				await _frames(2)
				var still := rotor.rotation.z
				await _frames(16)
				_check(is_equal_approx(rotor.rotation.z, still), "Reduced motion stills the mill wheel")
				game.island.quest.complete = quest_was
				await _frames(2)
			var drop := game.island.secrets.get("falls-lastdrop") as Node3D
			var drop_spec: Dictionary = game.island.secret_specs.get("falls-lastdrop", {})
			var drop_hours := HourRules.window(drop_spec)
			var drop_line: Array = drop_spec.get("found", [])
			_check(drop_hours.size() == 2 and drop_hours.has("dusk") and drop_hours.has("night"), "The Last Drop is authored for dusk and night")
			_check(drop_line.size() >= 2 and game.catalog.clip(str(drop_line[0])) != null, "The Last Drop line has a shipped recording")
			_check(drop != null, "The Last Drop exists before it is found")
			hour.apply_hour("green-noon", false)
			await _frames(2)
			_check(drop != null and not drop.visible, "The Last Drop is hidden at green noon")
			hour.apply_hour("dusk", false)
			await _frames(2)
			_check(drop != null and drop.visible, "The Last Drop appears at dusk")
			var drops_before := int(game.progress.treasure_totals().found)
			if drop != null:
				explorer.global_position = drop.global_position
				await _frames(3)
			_check(game.progress.discoveries.has("falls-lastdrop"), "Reaching the Last Drop records the discovery")
			_check(not game.island.secrets.has("falls-lastdrop"), "The found Last Drop leaves the world")
			var drop_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(drop_reload.discoveries.has("falls-lastdrop"), "A reload keeps the Last Drop discovery")
			_check(int(game.progress.treasure_totals().found) == drops_before + 1, "The Last Drop increments the treasure ledger")
			hour.apply_hour(falls_saved_hour, false)
			await _frames(2)
		if zone == "peaks":
			var peaks_saved_hour: String = game.progress.hour_for(zone)
			# Alpha 11.3 third slice: the authored pattern tower and the
			# dusk/night Cloud Button at its foot.
			var spire_model := game.island.landmark.find_child("PeaksSpire", true, false) as Node3D
			var vane := game.island.landmark.find_child("SpireVane", true, false) as Node3D
			var spire_meshes := spire_model.find_children("*", "MeshInstance3D", true, false).size() if spire_model else 0
			_check(spire_model != null and vane != null, "The Peaks landmark uses the authored spire and its wind vane")
			_check(spire_meshes == 12, "The authored spire is merged to 12 meshes (got %d)" % spire_meshes)
			var spire_bodies: Array = game.island.landmark.find_children("*", "StaticBody3D", true, false)
			var base_solid := false
			var shaft_solid := false
			var head_solid := false
			for body in spire_bodies:
				var body3d := body as StaticBody3D
				if body3d == null:
					continue
				var collider := body3d.get_child(0) as CollisionShape3D
				if collider == null:
					continue
				var shape := collider.shape as CylinderShape3D
				if shape == null:
					continue
				base_solid = base_solid or (absf(shape.radius - 1.55) < 0.01 and absf(collider.position.y - 0.31) < 0.01)
				shaft_solid = shaft_solid or (absf(shape.radius - 0.98) < 0.01 and absf(collider.position.y - 2.45) < 0.01)
				head_solid = head_solid or (absf(shape.radius - 0.72) < 0.01 and absf(collider.position.y - 5.18) < 0.01)
			_check(spire_bodies.size() >= 3 and base_solid and shaft_solid and head_solid, "The spire collides at plinth, shaft and lantern head")
			var spire_owned := true
			for body_name in ["SpirePlinth", "SpireShaft", "SpireHead"]:
				var owned := game.island.landmark.get_node_or_null(body_name) as StaticBody3D
				spire_owned = spire_owned and owned != null and owned.get_parent() == game.island.landmark
			_check(spire_owned, "Every spire collision body belongs to the landmark")
			_check(game.island.landmark_target is ZapTarget and not game.island.wonder_line.is_empty(), "The spire keeps its spoken wonder")
			if vane != null:
				# The vane is a generic wind part. It turns in play and holds its
				# current angle when reduced motion is on; it never snaps back.
				explorer.reduced_motion = false
				var vane_was := vane.rotation.y
				await _frames(14)
				_check(not is_equal_approx(vane.rotation.y, vane_was), "The spire vane turns in the wind")
				explorer.reduced_motion = true
				await _frames(3)
				var vane_still := vane.rotation.y
				await _frames(16)
				_check(is_equal_approx(vane.rotation.y, vane_still), "Reduced motion holds the spire vane at its current angle")
			var button := game.island.secrets.get("peaks-cloudbutton") as Node3D
			var button_spec: Dictionary = game.island.secret_specs.get("peaks-cloudbutton", {})
			var button_hours := HourRules.window(button_spec)
			var button_line: Array = button_spec.get("found", [])
			_check(button_hours.size() == 2 and button_hours.has("dusk") and button_hours.has("night"), "The Cloud Button is authored for dusk and night")
			_check(button_line.size() >= 2 and game.catalog.clip(str(button_line[0])) != null, "The Cloud Button line has a shipped recording")
			_check(button != null, "The Cloud Button exists before it is found")
			hour.apply_hour("green-noon", false)
			await _frames(2)
			_check(button != null and not button.visible, "The Cloud Button hides at green noon")
			hour.apply_hour("dusk", false)
			await _frames(2)
			_check(button != null and button.visible, "The Cloud Button appears at dusk")
			var buttons_before := int(game.progress.treasure_totals().found)
			if button != null:
				explorer.global_position = button.global_position
				await _frames(3)
			_check(game.progress.discoveries.has("peaks-cloudbutton"), "Reaching the Cloud Button records the discovery")
			_check(not game.island.secrets.has("peaks-cloudbutton"), "The found Cloud Button leaves the world")
			var button_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(button_reload.discoveries.has("peaks-cloudbutton"), "A reload keeps the Cloud Button discovery")
			_check(int(game.progress.treasure_totals().found) == buttons_before + 1, "The Cloud Button increments the treasure ledger")
			hour.apply_hour(peaks_saved_hour, false)
			await _frames(2)
		if zone == "words":
			var words_saved_hour: String = game.progress.hour_for(zone)
			# Alpha 11.3 fifth slice: the authored puppet stage and the
			# dusk/night Curtain Call mask beside its footlights.
			var stage_model := game.island.landmark.find_child("StorysongStage", true, false) as Node3D
			var pennant := game.island.landmark.find_child("StagePennant", true, false) as Node3D
			var stage_meshes := stage_model.find_children("*", "MeshInstance3D", true, false).size() if stage_model else 0
			_check(stage_model != null and pennant != null, "The Words landmark uses the authored stage and its wind pennant")
			_check(stage_meshes == 11, "The authored stage is merged to 11 meshes (got %d)" % stage_meshes)
			# A missing named wind part must be loud, not a silent still model.
			var missing_part := LandmarkArtBuilder.find_required_part(stage_model, "StagePennantMissing")
			_check(missing_part == null, "A missing authored wind part reports loudly and returns no part")
			# Sweep at backdrop height, above the 0.5 m plinth, so the hit is the
			# StageBackdrop body and not the base.
			var stage_sweep := Transform3D(Basis(), game.island.landmark.global_position + Vector3(0, 2.0, 2.4))
			_check(explorer.test_move(stage_sweep, Vector3(0, 0, -4.0)), "The explorer capsule cannot sweep through the stage backdrop")

			var stage_owned := true
			for body_name in ["StagePlinth", "StagePostL", "StagePostR", "StageBackdrop"]:
				var owned := game.island.landmark.get_node_or_null(body_name) as StaticBody3D
				stage_owned = stage_owned and owned != null and owned.get_parent() == game.island.landmark
			_check(stage_owned, "Every stage collision body belongs to the landmark")
			_check(game.island.landmark_target is ZapTarget and not game.island.wonder_line.is_empty(), "The stage keeps its spoken wonder and ray target")
			if pennant != null:
				explorer.reduced_motion = false
				var pennant_was := pennant.rotation.y
				await _frames(14)
				_check(not is_equal_approx(pennant.rotation.y, pennant_was), "The stage pennant turns in the wind")
				explorer.reduced_motion = true
				await _frames(3)
				var pennant_still := pennant.rotation.y
				await _frames(16)
				_check(is_equal_approx(pennant.rotation.y, pennant_still), "Reduced motion holds the stage pennant at its current angle")
			var mask := game.island.secrets.get("words-mask") as Node3D
			var mask_spec: Dictionary = game.island.secret_specs.get("words-mask", {})
			var mask_hours := HourRules.window(mask_spec)
			var mask_line: Array = mask_spec.get("found", [])
			_check(mask_hours.size() == 2 and mask_hours.has("dusk") and mask_hours.has("night"), "The Curtain Call is authored for dusk and night")
			_check(mask_line.size() >= 2 and game.catalog.clip(str(mask_line[0])) != null, "The Curtain Call line has a shipped recording")
			_check(mask != null, "The Curtain Call exists before it is found")
			hour.apply_hour("green-noon", false)
			await _frames(2)
			_check(mask != null and not mask.visible, "The Curtain Call hides at green noon")
			hour.apply_hour("dusk", false)
			await _frames(2)
			_check(mask != null and mask.visible, "The Curtain Call appears at dusk")
			var masks_before := int(game.progress.treasure_totals().found)
			if mask != null:
				explorer.global_position = mask.global_position
				await _frames(3)
			_check(game.progress.discoveries.has("words-mask"), "Reaching the Curtain Call records the discovery")
			_check(not game.island.secrets.has("words-mask"), "The found Curtain Call leaves the world")
			var mask_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(mask_reload.discoveries.has("words-mask"), "A reload keeps the Curtain Call discovery")
			_check(int(game.progress.treasure_totals().found) == masks_before + 1, "The Curtain Call increments the treasure ledger")
			hour.apply_hour(words_saved_hour, false)
			await _frames(2)
			# Alpha 11.4 third character beat: Page Puff asks the child to pick
			# one of two picture endings. The choice is a single Story page, a
			# persistent tableau and Page Puff's reaction; the other card is gone.
			var story := game.island.page_story as PagePuffStory
			_check(story != null and story.name == "PagePuffStory", "Page Puff's story stand is built beside her in the Grove")
			_check(is_instance_valid(game.island.page_puff_friend), "The Grove keeps its authored Page Puff")
			_check(story != null and story.chosen_id == "", "The story choice starts unmade")
			_check(story != null and story.cards.size() == 2 and story.targets.size() == 2, "Two picture endings are offered")
			var mossy_line: Array = PagePuffStory.LINES[PagePuffStory.MOSSY]
			var starry_line: Array = PagePuffStory.LINES[PagePuffStory.STARRY]
			var mossy_clip := game.catalog.clip(str(mossy_line[0])) as AudioStream
			_check(mossy_line.size() == 2 and game.catalog.clip(str(mossy_line[0])) != null, "The sleepy ending has a shipped recording")
			_check(starry_line.size() == 2 and game.catalog.clip(str(starry_line[0])) != null, "The daring ending has a shipped recording")
			_check(str(mossy_line[1]) == "Ooh, a sleepy ending! The moth gets the pillow. Obviously.", "The sleepy caption is exact")
			_check(str(starry_line[1]) == "A daring ending! The kite gets the moon. Obviously.", "The daring caption is exact")
			var mossy_target := story.targets[PagePuffStory.MOSSY] as ZapTarget
			var starry_target := story.targets[PagePuffStory.STARRY] as ZapTarget
			_check(mossy_target != null and mossy_target.collision_layer == 2 and starry_target != null and starry_target.collision_layer == 2, "Both ending cards are ordinary layer-2 targets")
			_check(explorer.collision_mask & mossy_target.collision_layer == 0, "The ending cards are not walking obstacles")
			_check(explorer.aim.collision_mask & mossy_target.collision_layer != 0, "The aim ray sees the ending cards")
			_check(not story.page.visible and not story.page_frame.visible and not story.page_mossy.visible and not story.page_starry.visible and story.lamp.light_energy == 0.0 and not story.mossy_tableau.visible and not story.starry_tableau.visible, "The ending shelf, page, frame, page art and lamp start dark")
			var story_treasures := int(game.progress.treasure_totals().found)
			var story_pages_before: int = game.progress.story_pages.size()
			explorer.reduced_motion = false
			explorer.global_position = story.global_position + story.global_transform.basis.z * 2.4 + Vector3(0, 0.08, 0)
			explorer.camera.make_current()
			# 647f: aim the way a player aims. Start with the look line on the card,
			# then close the loop on the real chase camera: measure the angle from
			# the settled camera forward to the card, add it to yaw and look_pitch,
			# let the camera settle, repeat. The game's own target tick then runs
			# and is what the check below reads.
			var to_card: Vector3 = mossy_target.global_position - (explorer.global_position + Vector3(0, 1.45, 0))
			explorer.rotation.y = atan2(-to_card.x, -to_card.z)
			explorer.look_pitch = clampf(atan2(to_card.y, Vector2(to_card.x, to_card.z).length()), -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
			await _frames(2)
			var dot_off := -1.0
			var dot_steps := 0
			for it in 44:
				dot_steps = it
				await _frames(24)
				var cam: Camera3D = explorer.camera
				var cf: Vector3 = -cam.global_basis.z
				var to_p: Vector3 = (mossy_target.global_position - cam.global_position).normalized()
				var dyaw: float = wrapf(atan2(-to_p.x, -to_p.z) - atan2(-cf.x, -cf.z), -PI, PI)
				var dpitch: float = asin(clampf(to_p.y, -1.0, 1.0)) - asin(clampf(cf.y, -1.0, 1.0))
				var along: float = (mossy_target.global_position - cam.global_position).dot(cf)
				dot_off = ((mossy_target.global_position - cam.global_position) - cf * along).length()
				if along > 0.0 and dot_off < 0.01:
					break
				explorer.rotation.y += dyaw
				explorer.look_pitch = clampf(explorer.look_pitch + dpitch, -explorer.LOOK_PITCH_LIMIT, explorer.LOOK_PITCH_LIMIT)
				explorer._chase_started = false
			await _frames(4)
			var cam_now: Camera3D = explorer.camera
			var centre: Vector3 = cam_now.global_position + (-cam_now.global_basis.z) * (mossy_target.global_position - cam_now.global_position).dot(-cam_now.global_basis.z)
			var centre_hit: Dictionary = explorer.get_world_3d().direct_space_state.intersect_ray(
				PhysicsRayQueryParameters3D.create(cam_now.global_position, centre, 3, [explorer.get_rid()]))
			var on_screen: bool = not cam_now.is_position_behind(mossy_target.global_position) and cam_now.is_position_in_frustum(mossy_target.global_position)
			print("PAGE647F sleepy approach dot_off=%.3f steps=%d cam_hit=%s aim_hit=%s current=%s blocked=%s on_screen=%s" % [
				dot_off, dot_steps, str(centre_hit.get("collider") == mossy_target), str(explorer.aim.get_collider() == mossy_target),
				str(explorer.current_target == mossy_target), str(explorer.aim_blocked), str(on_screen)])
			_check(explorer.aim.get_collider() == mossy_target and explorer.current_target == mossy_target and not explorer.aim_blocked and centre_hit.get("collider") == mossy_target and on_screen, "The sleepy ending is visible from the ordinary approach")
			var stand_sweep := Transform3D(Basis(), story.global_position + Vector3(0, 0.5, 1.25))
			_check(explorer.test_move(stand_sweep, Vector3(0, 0, -2.5)), "The story stand is solid furniture at the approach")
			mossy_target.zap()
			# 396: the sleepy ending is a story line and now parks behind a story
			# line that is playing (opening-lantern-words here) instead of cutting
			# it. Wait for it to reach the channel, then check the exact line.
			var sleepy_deadline := Time.get_ticks_msec() + 8000
			while Time.get_ticks_msec() < sleepy_deadline and not (game.voice.stream == mossy_clip and game.hud.caption.text == str(mossy_line[1])):
				await physics_frame
			_check(game.voice.stream == mossy_clip and game.hud.caption.text == str(mossy_line[1]), "Picking the sleepy ending plays the exact sleepy line and caption")
			await _frames(4)
			_check(story.chosen_id == PagePuffStory.MOSSY, "Picking the sleepy card remembers the sleepy ending")
			_check(game.voice.stream == mossy_clip and game.hud.caption.text == str(mossy_line[1]), "The sleepy line stays on the channel after the nearby lesson tick")
			_check(game.island.nearest_lesson(story.global_position) == null, "The stand sits outside every lesson prompt radius")
			_check(not story.header.visible, "The choice header clears for the framed page")
			_check(game.progress.story_pages.has(PagePuffStory.MOSSY) and game.progress.story_pages.size() == story_pages_before + 1, "The choice earns exactly one Story page")
			_check(game.progress.story.has(PagePuffStory.MOSSY), "The choice records its character story flag")
			_check(not game.progress.story_pages.has(PagePuffStory.STARRY), "The unpicked ending is not recorded as a page")
			_check(int(game.progress.treasure_totals().found) == story_treasures, "The story choice does not pay a treasure")
			_check(story.mossy_tableau.visible and not story.starry_tableau.visible and story.page.visible and story.page_frame.visible and story.page_mossy.visible and not story.page_starry.visible and story.lamp.light_energy > 0.0, "The sleepy ending changes the shelf, page, frame, page art and lamp")
			_check(story.sign.text == PagePuffStory.TITLES[PagePuffStory.MOSSY], "The stand names the chosen ending")
			_check(not story.cards[PagePuffStory.MOSSY].visible and not story.cards[PagePuffStory.STARRY].visible, "Both choice cards leave the stand after the decision")
			_check(mossy_target.collision_layer == 0 and starry_target.collision_layer == 0, "The unpicked card can never be chosen by accident")
			_check(story.replay_target.collision_layer == 2, "The chosen ending can be retold through an ordinary target")
			# The alt card cannot rewrite the choice even if a save or a stale ray
			# tries to call it: the page ledger stays one page and mossy stays chosen.
			starry_target.zap()
			await _frames(2)
			_check(story.chosen_id == PagePuffStory.MOSSY and game.progress.story_pages.size() == story_pages_before + 1, "The unpicked ending cannot rewrite the remembered choice")
			var wing_before: float = story.moth_wings[0].rotation.z
			explorer.reduced_motion = true
			await _frames(12)
			_check(is_equal_approx(story.moth_wings[0].rotation.z, wing_before), "Reduced motion holds the sleepy moth still")
			_check(story.page.visible and story.lamp.light_energy > 0.0, "Reduced motion keeps the earned page and light")
			explorer.reduced_motion = false
			story.replay_target.zap()
			await _frames(2)
			_check(game.progress.story_pages.size() == story_pages_before + 1, "Retelling the ending never pays a second page")
			var story_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(story_reload.story_pages.has(PagePuffStory.MOSSY) and not story_reload.story_pages.has(PagePuffStory.STARRY), "A reload keeps the chosen ending")
			# The Codex already owns the Story page total; the child sees the new
			# page there without a second, parallel count.
			game.hud.toggle_codex()
			game.hud.codex_page = 1
			game.hud._render_codex()
			var pages_label := game.hud.codex_content.get_child(2) as Label
			var pages_total: int = game.progress.pages.size() + game.progress.story_pages.size()
			_check(pages_label != null and pages_label.text == "Story pages   %d" % pages_total, "The Codex shows the new Story page in its existing total")
			var ending_label := game.hud.codex_content.get_child(3) as Label
			_check(ending_label != null and ending_label.text == "Page Puff's ending   The Sleepy Ending", "The Codex names Page Puff's chosen ending")
			game.hud._close_codex()
			game._travel("meadow")
			await _frames(8)
			game._travel("words")
			await _frames(12)
			var rebuilt_story := game.island.page_story as PagePuffStory
			_check(rebuilt_story != null and rebuilt_story.chosen_id == PagePuffStory.MOSSY, "A rebuilt Grove restores the chosen ending")
			_check(rebuilt_story != null and rebuilt_story.mossy_tableau.visible and rebuilt_story.page.visible and rebuilt_story.page_frame.visible and rebuilt_story.page_mossy.visible and rebuilt_story.lamp.light_energy > 0.0, "A rebuilt Grove restores the shelf, page, frame, page art and lamp")
			_check(rebuilt_story != null and not rebuilt_story.cards[PagePuffStory.MOSSY].visible and rebuilt_story.targets[PagePuffStory.STARRY].collision_layer == 0, "A rebuilt Grove keeps the unchosen card gone")
			# The Grove was rebuilt inside this block; the loop's hour reference
			# belonged to the previous island and must follow the new world.
			hour = game.island.hour
		if zone == "cove":
			var cove_saved_hour: String = game.progress.hour_for(zone)
			# Alpha 11.3 fourth slice: the authored whitewashed lighthouse and
			# the low-tide message in a bottle at its foot.
			var lighthouse := game.island.landmark.find_child("CoveLighthouse", true, false) as Node3D
			var lighthouse_meshes := lighthouse.find_children("*", "MeshInstance3D", true, false).size() if lighthouse else 0
			_check(lighthouse != null, "The Cove landmark uses the authored lighthouse")
			_check(lighthouse_meshes == 7, "The authored lighthouse is merged to 7 meshes (got %d)" % lighthouse_meshes)
			var lighthouse_owned := true
			for body_name in ["LighthouseBase", "LighthouseShaft", "LighthouseGallery"]:
				var owned := game.island.landmark.get_node_or_null(body_name) as StaticBody3D
				lighthouse_owned = lighthouse_owned and owned != null and owned.get_parent() == game.island.landmark
			_check(lighthouse_owned, "Every lighthouse collision body belongs to the landmark")
			_check(game.island.landmark_target is ZapTarget and game.island.landmark_target.position.z > 1.5, "The lighthouse ray target sits forward of its solid shaft")
			var lighthouse_sweep := Transform3D(Basis(), game.island.landmark.global_position + Vector3(0, 0.08, 2.4))
			_check(explorer.test_move(lighthouse_sweep, Vector3(0, 0, -4.8)), "The explorer capsule cannot sweep through the lighthouse tower")
			# W-13: the authored puzzle art is merged per toggle group, with every
			# source node kept (hidden) and every merged surface material accounted
			# for. These checks guard against a future silent hide or prop drop.
			var stage_batches: Array[MeshInstance3D] = []
			var stage_sources := 0
			for node in game.island.stage_art.find_children("*", "MeshInstance3D", true, false):
				var item := node as MeshInstance3D
				if item.is_in_group(StaticBatch.GROUP_NAME):
					stage_batches.append(item)
			for child in game.island.stage_art.get_children():
				if child.has_meta("static_batch_sources"):
					stage_sources += (child.get_meta("static_batch_sources") as Array).size()
			_check(not stage_batches.is_empty() and stage_batches.size() <= 60, "The Cove stage art is merged to at most 60 draws (got %d)" % stage_batches.size())
			# 303: this pin read 449 until 299 baked non-uniform scales into the batch
			# (301 kept the bake and removed only the flat merge), so 46 more authored
			# props now merge into the same draws. Proven by A/B on one tree:
			# STARLIGHT_QA_NO_BAKE_SCALE=1 reads exactly 449, the shipped path 495.
			# 462: the stacked replacement plate slabs in StageDressing are clustered
			# into one slab per footprint, so the Cove stage now carries 76 fewer
			# authored slab meshes / sources: the pin is re-baselined to the measured
			# 419 sources and 459 authored mesh nodes (was 495 / 573).
			# 500: 498 made dress() keep the roundness rule too, so two long hidden
			# Cove plates (roundness < 0.65) stay authored instead of becoming round
			# slabs (replaced plates 18/18/1/1 -> 17/17/1/1). The 419 batch sources
			# and the 502 total stage MeshInstance3D nodes are unchanged; there are 2
			# more draw nodes (43 -> 45 draws) and 2 fewer unbatched authored meshes
			# (459 -> 457). Re-baselined from 459 with 497-base as the before side;
			# the check still names one exact count and is not a ceiling.
			# 616: the six coral arms on the Cove Great Shell gate posts were
			# removed on purpose (they read as loose splinters). Each arm was one
			# 20-triangle mesh in both the closed and the open shell group, so 12
			# authored meshes went: 419 -> 407 sources and the authored count
			# measured 455 -> 443. Proven by a mesh audit of b34c850 (before) and
			# 99b7973 (after): the only 12 sources that disappeared are the six
			# arms at both gate posts (Puzzle0Closed Mesh2/3/4/7/8/9 and
			# Puzzle0Open Mesh193/194/195/198/199/200), nothing appeared, and the
			# batch draws lost exactly 12 x 20 = 240 triangles. The old authored
			# pin 457 was already 2 above the measured 455 at b34c850.
			_check(stage_sources == 407, "The Cove stage batches exactly 407 authored source meshes (got %d)" % stage_sources)
			var stage_meshes: int = game.island.stage_art.find_children("*", "MeshInstance3D", true, false).size()
			var authored_stage_meshes := stage_meshes - stage_batches.size()
			_check(authored_stage_meshes == 443, "All 443 authored stage meshes remain after batching (got %d)" % authored_stage_meshes)
			var sources_alive := true
			for child in game.island.stage_art.get_children():
				if not child.has_meta("static_batch_sources"):
					continue
				for source in child.get_meta("static_batch_sources"):
					if not is_instance_valid(source) or source.is_queued_for_deletion():
						sources_alive = false
			_check(sources_alive, "No authored stage prop is freed by batching")
			var source_material_ids := {}
			for child in game.island.stage_art.get_children():
				if not child.has_meta("static_batch_sources"):
					continue
				for source in child.get_meta("static_batch_sources"):
					if not is_instance_valid(source) or source.mesh == null:
						continue
					for index in source.mesh.get_surface_count():
						var source_material: Material = source.get_active_material(index)
						if source_material != null:
							source_material_ids[source_material.get_instance_id()] = true
			var material_batches := 0
			var shadowed_batches := 0
			for item in stage_batches:
				if item.mesh == null or item.mesh.get_surface_count() == 0:
					continue
				var batch_material: Material = item.mesh.surface_get_material(0)
				if batch_material != null and source_material_ids.has(batch_material.get_instance_id()):
					material_batches += 1
				if item.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
					shadowed_batches += 1
			_check(material_batches == stage_batches.size(), "Every merged stage surface uses one of its source materials (got %d of %d)" % [material_batches, stage_batches.size()])
			_check(shadowed_batches >= 10, "Merged stage surfaces preserve cast shadows (got %d)" % shadowed_batches)
			var stage_ids: Array = game.island.stage_parts.keys()
			_check(not stage_ids.is_empty(), "The Cove still attaches its authored mechanisms")
			if not stage_ids.is_empty():
				var stage_key := String(stage_ids[0])
				var pair: Array = game.island.stage_parts[stage_key]
				game.island._stage_state(stage_key, true)
				await _frames(1)
				_check((pair[1] as Node3D).visible and not (pair[0] as Node3D).visible, "Opening a merged mechanism still toggles closed to open")
				game.island._stage_state(stage_key, false)
				await _frames(1)
				_check((pair[0] as Node3D).visible and not (pair[1] as Node3D).visible, "Closing a merged mechanism still toggles open to closed")
				game.island._stage_state(stage_key, game.progress.solved.has(stage_key))
			var all_batches: Array[MeshInstance3D] = []
			var all_batch_roots: Array[Node3D] = []
			for node in game.island.find_children("*", "Node3D", true, false):
				if node.has_meta("static_batch_sources"):
					all_batch_roots.append(node as Node3D)
				if node is MeshInstance3D and node.is_in_group(StaticBatch.GROUP_NAME):
					all_batches.append(node as MeshInstance3D)
			StaticBatch.set_tree_enabled(game.island, false)
			await _frames(1)
			var restored := true
			for child in all_batch_roots:
				for source in child.get_meta("static_batch_sources"):
					if is_instance_valid(source) and bool(source.visible) != bool(source.get_meta("static_batch_original_visible", true)):
						restored = false
			var batches_hidden := true
			for item in all_batches:
				if item.visible:
					batches_hidden = false
			_check(restored, "Turning batching off restores every authored island source")
			_check(batches_hidden, "Turning batching off hides every merged island draw")
			StaticBatch.set_tree_enabled(game.island, true)
			await _frames(1)
			var batches_visible := true
			for item in all_batches:
				if not item.visible:
					batches_visible = false
			var sources_hidden := true
			for child in all_batch_roots:
				for source in child.get_meta("static_batch_sources"):
					if is_instance_valid(source) and source.visible:
						sources_hidden = false
			_check(batches_visible, "Turning batching on restores every merged island draw")
			_check(sources_hidden, "Turning batching on hides every merged island source")
			# Tiny fixture: a parent mesh with a visible child must stay authored,
			# and shader/transparent siblings must not be folded into a batch.
			var fixture := Node3D.new()
			var parent_mesh := MeshInstance3D.new()
			parent_mesh.mesh = BoxMesh.new()
			var child_mesh := MeshInstance3D.new()
			child_mesh.mesh = BoxMesh.new()
			parent_mesh.add_child(child_mesh)
			var sibling_mesh := MeshInstance3D.new()
			sibling_mesh.mesh = BoxMesh.new()
			var shader_mesh := MeshInstance3D.new()
			shader_mesh.mesh = BoxMesh.new()
			shader_mesh.material_override = ShaderMaterial.new()
			var transparent_mesh := MeshInstance3D.new()
			transparent_mesh.mesh = BoxMesh.new()
			var transparent := StandardMaterial3D.new()
			transparent.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			transparent_mesh.material_override = transparent
			fixture.add_child(parent_mesh)
			fixture.add_child(sibling_mesh)
			fixture.add_child(shader_mesh)
			fixture.add_child(transparent_mesh)
			game.island.add_child(fixture)
			var guarded := StaticBatch.merge_group(fixture)
			_check(guarded.sources == 2, "A parent with a visible child is not merged (got %d sources)" % int(guarded.sources))
			_check(parent_mesh.visible and shader_mesh.visible and transparent_mesh.visible, "Shader, transparent and parent-with-child props stay authored")
			fixture.queue_free()
			# 454: a group that is already exactly one mergeable mesh (a one-mesh
			# zone Puff) is settled as batched with no batch node and no change
			# to the mesh. A group with any second mesh is not settled.
			var single_fixture := Node3D.new()
			var lone_mesh := MeshInstance3D.new()
			lone_mesh.mesh = BoxMesh.new()
			single_fixture.add_child(lone_mesh)
			game.island.add_child(single_fixture)
			var settled := StaticBatch.merge_group(single_fixture)
			_check(settled.sources == 0 and single_fixture.has_meta("static_batch_nodes") and single_fixture.get_children().size() == 1 and lone_mesh.visible,
				"A single-mesh group is settled as already batched without a batch node (sources=%d meta=%s children=%d visible=%s)" % [
					int(settled.sources), str(single_fixture.has_meta("static_batch_nodes")), single_fixture.get_child_count(), str(lone_mesh.visible)])
			single_fixture.queue_free()
			var mixed_fixture := Node3D.new()
			var lone_a := MeshInstance3D.new()
			lone_a.mesh = BoxMesh.new()
			var shader_only := MeshInstance3D.new()
			shader_only.mesh = BoxMesh.new()
			shader_only.material_override = ShaderMaterial.new()
			mixed_fixture.add_child(lone_a)
			mixed_fixture.add_child(shader_only)
			game.island.add_child(mixed_fixture)
			StaticBatch.merge_group(mixed_fixture)
			_check(not mixed_fixture.has_meta("static_batch_nodes") and lone_a.visible and shader_only.visible,
				"A group with one mergeable mesh and a shader piece is not settled (meta=%s)" % str(mixed_fixture.has_meta("static_batch_nodes")))
			mixed_fixture.queue_free()
			var lesson_batches := 0
			for lesson in game.island.lessons:
				if lesson.has_meta("static_batch_nodes"):
					lesson_batches += 1
			_check(lesson_batches == game.island.lessons.size(), "Every Cove lesson base is batched (got %d of %d)" % [lesson_batches, game.island.lessons.size()])
			var friend_batches := 0
			for friend in game.island.friends:
				if friend.has_meta("static_batch_nodes"):
					friend_batches += 1
			_check(friend_batches == game.island.friends.size(), "Every Cove friend keeps its animated root and batches its pieces (got %d of %d)" % [friend_batches, game.island.friends.size()])
			_check(is_instance_valid(game.island.beachcomber) and game.island.beachcomber.body.has_meta("static_batch_nodes"), "Admiral Pinch's animated bucket parts are batched")
			var still := stage_batches[0].global_transform if not stage_batches.is_empty() else Transform3D()
			var reduced_was: bool = explorer.reduced_motion
			explorer.reduced_motion = true
			game.island.tick(0.2, explorer)
			await _frames(1)
			_check(stage_batches.is_empty() or still.is_equal_approx(stage_batches[0].global_transform), "Reduced motion leaves merged stage geometry where it was")
			explorer.reduced_motion = false
			game.island.tick(0.2, explorer)
			await _frames(1)
			_check(stage_batches.is_empty() or still.is_equal_approx(stage_batches[0].global_transform), "Normal motion leaves merged static stage geometry where it was")
			explorer.reduced_motion = reduced_was
			_check(not game.island.wonder_line.is_empty() and game.catalog.clip(str(game.island.wonder_line[0])) != null, "The lighthouse keeps its spoken wonder")
			var bottle := game.island.secrets.get("cove-bottle") as Node3D
			var bottle_spec: Dictionary = game.island.secret_specs.get("cove-bottle", {})
			var bottle_hours := HourRules.window(bottle_spec)
			var bottle_line: Array = bottle_spec.get("found", [])
			_check(bottle_hours.size() == 1 and bottle_hours.has("low-tide"), "The Tide Mail is authored for low tide")
			_check(bottle_line.size() >= 2 and game.catalog.clip(str(bottle_line[0])) != null, "The Tide Mail line has a shipped recording")
			_check(bottle != null, "The Tide Mail exists before it is found")
			hour.apply_hour("green-noon", false)
			await _frames(2)
			_check(bottle != null and not bottle.visible, "The Tide Mail hides outside low tide")
			hour.apply_hour("low-tide", false)
			await _frames(2)
			_check(bottle != null and bottle.visible, "The Tide Mail appears at low tide")
			var bottles_before := int(game.progress.treasure_totals().found)
			if bottle != null:
				explorer.global_position = bottle.global_position
				await _frames(3)
			_check(game.progress.discoveries.has("cove-bottle"), "Reaching the Tide Mail records the discovery")
			_check(not game.island.secrets.has("cove-bottle"), "The found Tide Mail leaves the world")
			var bottle_reload := AdventureSave.new(game.catalog, game.save_base)
			_check(bottle_reload.discoveries.has("cove-bottle"), "A reload keeps the Tide Mail discovery")
			_check(int(game.progress.treasure_totals().found) == bottles_before + 1, "The Tide Mail increments the treasure ledger")
			hour.apply_hour(cove_saved_hour, false)
			await _frames(2)
		var before := hour.hour_key
		var line: Array = game.catalog.hours[before].get("line", [])
		_check(line.size() >= 2 and game.catalog.clip(str(line[0])) != null, zone + " hour line has a shipped recording")
		hour.target.zap()
		await _frames(2)
		_check(hour.hour_key == HourRules.next(before), zone + " hourglass advances the hour")
		_check(game.progress.hours.get(zone, "") == hour.hour_key, zone + " hour choice is saved")
		var saved: Array = game.catalog.hours[hour.hour_key].get("line", [])
		_check(saved.size() >= 2 and game.catalog.clip(str(saved[0])) != null, zone + " new hour line has a shipped recording")

	var reload := AdventureSave.new(game.catalog, game.save_base)
	_check(reload.hour_for("cove") == game.progress.hour_for("cove"), "A reload restores the chosen hour")
	_check(not game.progress.set_hour("meadow", "invented-hour"), "An invented hour is rejected")
	_check(game.catalog.hour_hint.size() >= 2 and game.catalog.clip(str(game.catalog.hour_hint[0])) != null, "The hourglass hint has a shipped recording")
	# Walk into the hint radius and prove both the source signal and the island
	# relay fire with the shipped line; the meadow then queues it behind speech.
	if game.island.id != "meadow":
		game._travel("meadow")
		await _frames(8)
	var meadow_hint_hour: IslandHour = game.island.hour
	var direct: Array = [null]
	var relayed: Array = [null]
	meadow_hint_hour.hinted.connect(func(line: Array) -> void: direct[0] = line)
	game.island.hour_hinted.connect(func(line: Array) -> void: relayed[0] = line)
	meadow_hint_hour.hinted_once = false
	meadow_hint_hour.hint_cooldown = 0.0
	explorer.global_position = meadow_hint_hour.stand.global_position + Vector3(0, 0, 2.5)
	meadow_hint_hour.tick(0.1, explorer)
	_check(direct[0] is Array and not direct[0].is_empty() and direct[0][0] == "hour-hint", "Walking near the hourglass fires the hint line")
	_check(relayed[0] is Array and relayed[0] == direct[0], "The island relays the hint to the meadow's speech queue")
	# With speech already on the one channel, the same relay must append to the
	# queue rather than cutting the line that is playing.
	var hint_line: Array = game.catalog.hour_hint
	var hint_clip := game.catalog.clip(str(hint_line[0])) as AudioStream
	game.line_queue.clear()
	if hint_clip:
		game.voice.stream = hint_clip
		game.voice.play()
		await process_frame
		game.island.hour_hinted.emit(hint_line)
		_check(game.line_queue.has(hint_line), "The hint queues behind speech already playing")
		game.voice.stop()
		game.line_queue.erase(hint_line)
	else:
		_check(false, "The hint queue test has a playable clip")
	meadow_hint_hour.hinted_once = true
	meadow_hint_hour.hint_cooldown = IslandHour.HINT_COOLDOWN

	for slot in 2:
		DirAccess.remove_absolute("%s-%d.json" % [base, slot])
	game.queue_free()
	await process_frame
	print("Island hours smoke: %d failure(s)" % errors)
	quit(1 if errors else 0)


func _frames(count: int) -> void:
	for i in count:
		await physics_frame


func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS: ", label)
	else:
		errors += 1
		printerr("FAIL: ", label)
