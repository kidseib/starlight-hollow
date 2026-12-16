extends "res://tools/qa/qa_base.gd"

## Piece 360 sea cycling attribution, same pre-registered design as 359's audit
## cycle probe (one process, shore stand, warm equal cache, cap/outlier rule).
## Modes: N = exact 356 lit shader (inline), C = 360 tree's unshaded shader,
## H = CoveSea hidden. 120 frames per sample. One discarded warm-up sample per
## mode and one discarded warm-up round N,C,H. Then 6 valid measured rounds,
## one per permutation of N,C,H. A round containing a capped/outlier/vsync-bad
## sample is repeated in the same slot. Read-only: only runtime
## material_override and visible are toggled.

const OLD_SHADER := """shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
varying vec3 sea_color;
varying vec3 world_point;
void vertex() {
	sea_color = COLOR.rgb;
	world_point = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float ripple = sin(world_point.x * 0.42 + TIME * 0.55) * 0.5
		+ sin(world_point.z * 0.37 - TIME * 0.42) * 0.5;
	float glint = smoothstep(0.55, 0.95, ripple);
	float swell = sin(world_point.x * 0.11 + world_point.z * 0.09 + TIME * 0.25) * 0.5 + 0.5;
	vec3 base = sea_color * (0.94 + swell * 0.08);
	ALBEDO = base + glint * vec3(0.10, 0.14, 0.14);
	ROUGHNESS = 0.26;
	SPECULAR = 0.55;
	EMISSION = base * 0.05 + glint * vec3(0.04, 0.07, 0.07);
}
"""
const PERMS := [
	["N", "C", "H"], ["N", "H", "C"], ["C", "N", "H"],
	["C", "H", "N"], ["H", "N", "C"], ["H", "C", "N"],
]
const BUDGET_MS := 1000.0 / 45.0

var sea_node: Node3D
var sea_mesh: MeshInstance3D
var orig_mat: Material
var old_mat: ShaderMaterial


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


func _find_sea_mesh(root: Node3D) -> MeshInstance3D:
	if root is MeshInstance3D:
		return root as MeshInstance3D
	var list := root.find_children("*", "MeshInstance3D", true, false)
	if list.is_empty():
		return null
	return list[0] as MeshInstance3D


func _apply_mode(mode: String) -> void:
	if mode == "H":
		sea_node.visible = false
		sea_mesh.material_override = orig_mat
	elif mode == "N":
		sea_node.visible = true
		sea_mesh.material_override = old_mat
	else:
		sea_node.visible = true
		sea_mesh.material_override = orig_mat


func _sample(tag: String, mode: String) -> Dictionary:
	_apply_mode(mode)
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	await _frames(10)
	var vs := DisplayServer.window_get_vsync_mode() if DisplayServer.get_name() != "headless" else 0
	var max_fps_val := Engine.max_fps
	var focused := DisplayServer.window_is_focused() if DisplayServer.get_name() != "headless" else false
	var refresh := DisplayServer.screen_get_refresh_rate() if DisplayServer.get_name() != "headless" else 0.0
	var host_before := host_load_text()
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	for i in 120:
		await process_frame
		var now := Time.get_ticks_usec()
		frames.append(float(now - last) / 1000000.0)
		last = now
	var host_after := host_load_text()
	var sorted := frames.duplicate()
	sorted.sort()
	var total := 0.0
	var over := 0
	for v in frames:
		total += v
		if v * 1000.0 > BUDGET_MS:
			over += 1
	var mean := total / 120.0
	var fps := 1.0 / maxf(mean, 0.00001)
	var ms := mean * 1000.0
	var p95_ms: float = sorted[int(round(0.95 * float(sorted.size() - 1)))] * 1000.0
	var mx_ms: float = sorted[sorted.size() - 1] * 1000.0
	var capped := fps >= 60.0 and fps <= 61.0 and ms >= 16.20 and ms <= 17.00 and mx_ms <= 18.0
	var outlier := fps < 80.0 or over > 5 or mx_ms > 22.0
	var valid := (not capped) and (not outlier) and vs == 0 and max_fps_val == 0 and frames.size() == 120
	print("AUD360_CYCLE_SAMPLE tag=%s mode=%s valid=%s capped=%s outlier=%s vsync=%d max_fps=%d focused=%s refresh=%.0f fps=%.1f ms=%.2f p95=%.2f max=%.2f over22=%d draws=%d prims=%d before=[%s] after=[%s]" % [
		tag, mode, str(valid), str(capped), str(outlier), vs, max_fps_val, str(focused), refresh,
		fps, ms, p95_ms, mx_ms, over,
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
		host_before, host_after,
	])
	return {"valid": valid, "fps": fps, "ms": ms, "max": mx_ms, "capped": capped, "outlier": outlier}


func _run_round(tag: String, perm: Array, discard: bool) -> bool:
	var all_valid := true
	for i in perm.size():
		var r := await _sample("%s-%d" % [tag, i + 1], String(perm[i]))
		if not bool(r.valid):
			all_valid = false
	if discard:
		return all_valid
	print("AUD360_CYCLE_ROUND tag=%s perm=%s valid=%s" % [tag, str(perm), str(all_valid)])
	return all_valid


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
	if not await _go("cove"):
		_check(false, "The probe reaches the Cove")
		return
	await _seconds(1.6)
	_check(game.island.id == "cove", "The probe is in the Cove")
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var imported := _dir_count("res://.godot/imported")
	var shader_cache := _dir_count(ProjectSettings.globalize_path("user://shader_cache"))
	print("AUD360_CYCLE_CACHE cold=false imported_files=%d user_shader_cache_files=%d user_dir=%s" % [
		imported, shader_cache, ProjectSettings.globalize_path("user://"),
	])
	var island = game.island
	sea_node = island.find_child("CoveSea", true, false) as Node3D
	_check(sea_node != null, "CoveSea exists")
	if sea_node == null:
		return
	sea_mesh = _find_sea_mesh(sea_node)
	_check(sea_mesh != null, "CoveSea mesh exists")
	if sea_mesh == null:
		return
	orig_mat = sea_mesh.material_override
	if not (orig_mat is ShaderMaterial):
		_check(false, "CoveSea uses a ShaderMaterial")
		return
	var old_shader := Shader.new()
	old_shader.code = OLD_SHADER
	old_mat = ShaderMaterial.new()
	old_mat.shader = old_shader

	explorer.third_person = true
	var shore_ground: float = island._ground_at(0.0, -40.0)
	explorer.set_active(true)
	explorer.global_position = Vector3(0.0, shore_ground + 0.12, -40.0)
	explorer.velocity = Vector3.ZERO
	_aim_at(Vector3(4.0, 0.0, -52.0))
	await _seconds(0.8)
	await _frames(20)

	# Discarded warm-up samples (one per mode) and one discarded round.
	for mode in ["N", "C", "H"]:
		await _sample("warm-sample-" + mode, mode)
	await _run_round("warm-round", ["N", "C", "H"], true)

	# Six valid measured rounds.
	var done := 0
	for slot in 6:
		var got := false
		for attempt in 8:
			var tag := "slot%d-attempt%d" % [slot + 1, attempt + 1]
			var perm: Array = PERMS[slot]
			var ok := await _run_round(tag, perm, false)
			if ok:
				print("AUD360_CYCLE_ACCEPT slot=%d attempt=%d perm=%s tag=%s" % [slot + 1, attempt + 1, str(perm), tag])
				got = true
				done += 1
				break
			else:
				print("AUD360_CYCLE_REJECT slot=%d attempt=%d perm=%s tag=%s" % [slot + 1, attempt + 1, str(perm), tag])
		if not got:
			print("AUD360_CYCLE_SLOT_FAILED slot=%d" % (slot + 1))
	_check(done == 6, "six valid cycling rounds (%d)" % done)
	print("AUD360_CYCLE_DONE rounds=%d" % done)
	_complete()
