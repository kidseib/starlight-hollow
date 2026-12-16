extends "res://tools/qa/qa_base.gd"

## Piece 353: attributes any remaining Grove frame cost to a named new node.
## Same two stands and protocol as qa_351_grove_perf.gd, Low preset, 1920x1080
## window, vsync off, 180 frames per variant. Variants toggle the shrine, the
## 11-instance storycap MultiMesh, the shared rim material, and the cloud layer.
##   qa.ps1 -Out build/qa/353-perf-diag -Scenario tools/qa/qa_353_grove_perf_diag.gd

const BUDGET_MS := 1000.0 / 45.0


func _stats(stand: String, variant: String, frames: Array[float]) -> void:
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
	print("QA353_DIAG stand=%s variant=%s frames=%d fps_mean=%.1f ms_mean=%.2f ms_p95=%.2f ms_max=%.2f over22=%d draws=%d prims=%d" % [
		stand, variant, frames.size(), 1.0 / maxf(mean, 0.00001), mean * 1000.0, p95 * 1000.0,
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
	if not await _go("grove"):
		_check(false, "the probe reaches the Grove")
		return
	await _seconds(1.6)
	if is_instance_valid(game.hud):
		game.hud.visible = false
	var island = game.island
	var shrine := island.find_child("GroveStorybookShrine", true, false) as Node3D
	var caps := island.find_child("GroveStorycaps", true, false) as MultiMeshInstance3D
	var material: StandardMaterial3D = null
	var shrine_mesh: MeshInstance3D = null
	if shrine != null:
		for node in shrine.find_children("*", "MeshInstance3D", true, false):
			shrine_mesh = node as MeshInstance3D
			break
		if is_instance_valid(shrine) and shrine is MeshInstance3D:
			shrine_mesh = shrine as MeshInstance3D
	if shrine_mesh != null:
		material = shrine_mesh.material_override as StandardMaterial3D
	else:
		material = caps.material_override as StandardMaterial3D if caps != null else null
	var clouds: MultiMeshInstance3D = null
	for child in island.get_children():
		if child.get_script() != null and String(child.get_script().resource_path).ends_with("storybook_scenery.gd"):
			for sub in child.get_children():
				if sub is MultiMeshInstance3D:
					var m: MultiMesh = (sub as MultiMeshInstance3D).multimesh
					if m != null and m.instance_count == 56 and m.mesh is SphereMesh and (m.mesh as SphereMesh).radial_segments == 12:
						clouds = sub as MultiMeshInstance3D
	print("QA353_DIAG_NODES shrine=%s caps=%s clouds=%s material=%s rim=%s shrine_cast=%d caps_cast=%d" % [
		str(shrine != null), str(caps != null), str(clouds != null), str(material != null),
		str(material != null and material.rim_enabled),
		int(shrine_mesh.cast_shadow) if shrine_mesh != null else -1,
		int(caps.cast_shadow) if caps != null else -1,
	])
	_check(shrine != null and caps != null and clouds != null and material != null, "diag nodes exist")

	var main_ground: float = island._ground_at(0.0, 30.0)
	var approach_ground: float = island._ground_at(2.8, 11.0)
	var look_main := Vector3(0.0, float(island._ground_at(0.0, 0.0)) + 2.4, 0.0)
	var look_shrine := Vector3(-5.0, float(island._ground_at(-5.0, 1.0)) + 3.4, 1.0)
	var stands := [
		["main", Vector3(0.0, main_ground + 0.12, 30.0), look_main],
		["approach", Vector3(2.8, approach_ground + 0.12, 11.0), look_shrine],
	]
	var variants := ["base-a", "shrine-off", "caps-off", "new-off", "rim-off", "clouds-off", "base-b"]
	explorer.third_person = true
	for spec in stands:
		var stand: String = spec[0]
		explorer.set_active(true)
		explorer.global_position = spec[1]
		explorer.velocity = Vector3.ZERO
		_aim_at(spec[2])
		await _seconds(0.8)
		await _frames(20)
		print("QA353_DIAG_HOST stand=%s %s" % [stand, host_load_text()])
		for variant: String in variants:
			if shrine != null:
				shrine.visible = variant != "shrine-off" and variant != "new-off"
			if caps != null:
				caps.visible = variant != "caps-off" and variant != "new-off"
			if material != null:
				material.rim_enabled = variant != "rim-off"
			if clouds != null:
				clouds.visible = variant != "clouds-off"
			await _frames(20)
			var frames: Array[float] = []
			var last := Time.get_ticks_usec()
			for i in 180:
				await process_frame
				var now := Time.get_ticks_usec()
				frames.append(float(now - last) / 1000000.0)
				last = now
			_stats(stand, variant, frames)
		if shrine != null:
			shrine.visible = true
		if caps != null:
			caps.visible = true
		if material != null:
			material.rim_enabled = true
		if clouds != null:
			clouds.visible = true
	_check(true, "Grove perf diag done")
