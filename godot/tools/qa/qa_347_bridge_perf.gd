extends "res://tools/qa/qa_base.gd"

## Piece 347: frame cost at the bridge, before and after the crossing pass.
## Two stands, both with the child's own third-person camera:
##   near-bank  on path 4, 9 m before the bridge centre, looking at the far gate
##   mid-span   standing on the crown, looking at the far gate
## Low preset, 1920x1080 window, vsync off, warm cache. Prints mean/p95/max ms,
## frames over the 45 fps budget (22.2 ms), draw calls and primitives, plus
## host CPU load and static memory before and after each stand's frame sample.
##
##   qa.ps1 -Out build/qa/347-before-perf -Scenario tools/qa/qa_347_bridge_perf.gd
##   qa.ps1 -Out build/qa/347-after-perf  -Scenario tools/qa/qa_347_bridge_perf.gd

const BUDGET_MS := 1000.0 / 45.0
const EYE := 1.45
const BRIDGE := PondBridgeFrame.CENTRE
const ALONG := PondBridgeFrame.ALONG


func _dir_count(path: String) -> int:
	var dir := DirAccess.open(path)
	if dir == null:
		return -1
	var count := 0
	for name in dir.get_files():
		count += 1
	for name in dir.get_directories():
		count += _dir_count(path.path_join(name))
	return count


func _stats(tag: String, frames: Array[float]) -> void:
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	for value in frames:
		total += value
		if value * 1000.0 > BUDGET_MS:
			over += 1
	var mean := total / maxf(float(frames.size()), 1.0)
	var p95: float = sorted[int(round(0.95 * float(sorted.size() - 1)))]
	var worst: float = sorted[sorted.size() - 1]
	print("QA347_PERF %s frames=%d fps_mean=%.1f ms_mean=%.2f ms_p95=%.2f ms_max=%.2f over22=%d draws=%d prims=%d" % [
		tag, frames.size(), 1.0 / maxf(mean, 0.00001), mean * 1000.0, p95 * 1000.0,
		worst * 1000.0, over,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
	])


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	game.hud.set_quality("low")
	root.size = Vector2i(1920, 1080)
	Engine.max_fps = 0
	await _skip_cinematic()
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)
	_check(explorer.active, "The world is playing")
	var found := root.find_children("*", "MeadowWorld", true, false)
	var world: MeadowWorld = found[0] as MeadowWorld if found.size() > 0 else null
	_check(world != null, "The Meadow world exists")
	if world == null:
		return
	var bridge := world.get_node_or_null("PondBridge") as Node3D
	_check(bridge != null, "The Meadow scene carries PondBridge")
	if bridge == null:
		return
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var args := OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	var cold := "--qa-cold" in args
	var imported := _dir_count("res://.godot/imported")
	var shader_cache := _dir_count(ProjectSettings.globalize_path("user://shader_cache"))
	print("QA347_PERF quality=%s window=%dx%d viewport=%dx%d" % [
		game.hud.quality, root.size.x, root.size.y,
		root.get_visible_rect().size.x, root.get_visible_rect().size.y,
	])
	print("QA347_CACHE cold=%s imported_files=%d user_shader_cache_files=%d user_dir=%s" % [
		str(cold), imported, shader_cache, ProjectSettings.globalize_path("user://"),
	])
	print("QA347_HOST run=start %s" % host_load_text())

	var along := Vector3(ALONG.x, 0.0, ALONG.y)
	var arch: Vector3 = world.arch_point()
	var gate_ground: float = world.height_at(arch.x, arch.z)
	var look_gate := Vector3(arch.x, gate_ground + 2.35, arch.z)
	var near_at := BRIDGE + along * 9.0
	var near_ground: float = world.height_at(near_at.x, near_at.z)
	var stands := [
		["near-bank", Vector3(near_at.x, near_ground + 0.12, near_at.z)],
		["mid-span", Vector3(BRIDGE.x, PondBridgeFrame.DECK_TOP + 0.12, BRIDGE.z)],
	]
	explorer.third_person = true
	for spec in stands:
		var tag: String = spec[0]
		var at: Vector3 = spec[1]
		explorer.set_active(true)
		explorer.global_position = at
		explorer.velocity = Vector3.ZERO
		_aim_at(look_gate)
		await _seconds(0.8)
		await _frames(20)
		var host_before := host_load_text()
		var frames: Array[float] = []
		var last := Time.get_ticks_usec()
		for i in 180:
			await process_frame
			var now := Time.get_ticks_usec()
			frames.append(float(now - last) / 1000000.0)
			last = now
		var host_after := host_load_text()
		_stats(tag, frames)
		print("QA347_HOST stand=%s before=[%s] after=[%s]" % [tag, host_before, host_after])
		await _frames(6)
