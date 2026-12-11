extends "res://tools/qa/qa_base.gd"

## Piece 182: the same turn routed through _look, no mouse event. 181 proved the cost lands on the first
## frame drawn from a turned view but could not name the resource. This probe
## splits that frame three ways using RenderingServer's own frame marks
## (coroutine resume -> frame_pre_draw -> frame_post_draw -> next resume), so the
## stall is placed either in scene/script work or in draw submission, and it
## lists every material whose first draw happens on the turn frames.

const FPS_BUDGET_MS := 1000.0 / 45.0
const FRAMES := 300
const TURN_AT := 29
const TURN_PX := 22.0

var seen: Dictionary = {}
var frame_now := 0
var t_resume := 0
var t_pre := 0
var t_post := 0
var samples: Array[Dictionary] = []


func _on_pre_draw() -> void:
	t_pre = Time.get_ticks_usec()


func _on_post_draw() -> void:
	t_post = Time.get_ticks_usec()
	if t_resume == 0 or t_pre == 0:
		return
	samples.append({
		"frame": frame_now,
		"script": float(t_pre - t_resume) / 1000.0,
		"draw": float(t_post - t_pre) / 1000.0,
	})


func _mat_info(mesh_instance: MeshInstance3D) -> Array:
	## [rid, label] for the surface this mesh draws. A surface override wins,
	## because that is the material the renderer actually submits.
	var material: Material = mesh_instance.material_override
	if material == null and mesh_instance.mesh != null and mesh_instance.mesh.get_surface_count() > 0:
		material = mesh_instance.mesh.surface_get_material(0)
	if material == null:
		return [null, "none"]
	var label := material.get_class()
	if material is ShaderMaterial:
		var shader: Shader = (material as ShaderMaterial).shader
		label = "shader:" + (shader.resource_path.get_file() if shader != null else "?")
	elif material is StandardMaterial3D:
		var m := material as StandardMaterial3D
		label = "std:shade%d:trans%d:cull%d%s%s%s" % [
			m.shading_mode, m.transparency, m.cull_mode,
			":emit" if m.emission_enabled else "",
			":alb" if m.albedo_texture != null else "",
			":vcol" if m.vertex_color_use_as_albedo else "",
		]
	return [material.get_rid(), label]


func _scan_new(tag: String) -> void:
	var camera: Camera3D = explorer.camera
	var fresh: Array[String] = []
	for node: Node in game.find_children("*", "MeshInstance3D", true, false):
		var item := node as MeshInstance3D
		if item == null or not item.is_visible_in_tree() or item.mesh == null:
			continue
		if not camera.is_position_in_frustum(item.global_position):
			continue
		var info := _mat_info(item)
		var rid: Variant = info[0]
		if rid == null or seen.has(rid):
			continue
		seen[rid] = true
		fresh.append("%s|rid=%s|%s|surf=%d|%s" % [
			item.name, rid, str(info[1]), item.mesh.get_surface_count(), str(item.get_path()),
		])
	if not fresh.is_empty():
		print("NAME182_NEW frame=%d tag=%s count=%d" % [frame_now, tag, fresh.size()])
		for line: String in fresh:
			print("NAME182_MAT frame=%d %s" % [frame_now, line])


func _scenario() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	RenderingServer.frame_pre_draw.connect(_on_pre_draw)
	RenderingServer.frame_post_draw.connect(_on_post_draw)
	var waited := 0
	while waited < 1600 and not (is_instance_valid(explorer) and explorer.active):
		await physics_frame
		waited += 1
	_check(is_instance_valid(explorer) and explorer.active, "Control arrives")
	# Noah's baseline: everything the opening shot already draws.
	await _frames(2)
	_scan_new("baseline")
	var frames: Array[float] = []
	var last := Time.get_ticks_usec()
	_key(KEY_W, true)
	for i in FRAMES:
		var mark := samples.size()
		frame_now = i
		t_resume = Time.get_ticks_usec()
		await process_frame
		var now := Time.get_ticks_usec()
		var ms := float(now - last) / 1000.0
		last = now
		frames.append(ms)
		if i == TURN_AT:
			explorer._look(Vector2(TURN_PX, 0.0))
		if i >= 0:
			_scan_new("turn" if i < TURN_AT + 3 else "walk")
		if ms > FPS_BUDGET_MS:
			var script_ms := -1.0
			var draw_ms := -1.0
			for index in range(mark, samples.size()):
				if samples[index].frame == i:
					script_ms = samples[index].script
					draw_ms = samples[index].draw
			print("NAME182_OVER frame=%d ms=%.1f script=%.1f draw=%.1f yaw=%.3f" % [
				i, ms, script_ms, draw_ms, rad_to_deg(explorer.rotation.y),
			])
	_key(KEY_W, false)
	var total := 0.0
	var worst := 0.0
	var worst_at := 0
	for i in frames.size():
		total += frames[i]
		if frames[i] > worst:
			worst = frames[i]
			worst_at = i
	print("NAME182_SUMMARY frames=%d fps_mean=%.1f ms_mean=%.2f worst=%.1f at_frame=%d materials=%d" % [
		frames.size(), 1000.0 / (total / float(frames.size())), total / float(frames.size()),
		worst, worst_at, seen.size(),
	])
	_check(frames.size() == FRAMES, "The sample holds %d frames" % FRAMES)
	RenderingServer.frame_pre_draw.disconnect(_on_pre_draw)
	RenderingServer.frame_post_draw.disconnect(_on_post_draw)
