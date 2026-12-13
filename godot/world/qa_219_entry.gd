extends Node

## Piece 219: what a child feels when the Words zone loads, measured inside the
## exported game, not in the editor.
##
##   StarlightHollow.exe --qa-219-entry --qa-out=<folder> --data-root=<folder>
##       --resolution 1920x1050 --audio-driver Dummy --qa-no-focus-pause
##       [--qa-tag=cold] [--qa-rounds=2]
##
## With `STARLIGHT_QA_ENTRY_LOG=1` every frame of every entry is written to
## `entry-<tag>.csv`: its own delta in ms, the wall-clock offset from that
## entry's travel call, the frame's draw calls and whether the child had control.
## Without the variable nothing is written and only the summary lines print.
##
## An entry is the call a portal makes: `game._travel("words")` on a fresh save.
## Round 2 goes home to the Meadow and enters again, so a cold first entry can be
## read beside one whose shaders and meshes are already paid for.
##
## The wall-clock offset of the first recorded frame is the freeze: the main loop
## stops while the island builds and its view is drawn the first time, so no
## `_process` runs and no engine delta can hold it. That is why the table records
## both `t_ms` (measured) and `dt_ms` (the engine's own delta, which is small even
## when the loop was blocked).
##
## `world/` is used, not `tools/`, because the export preset excludes tools/*
## and tests/*.

const TAIL_FRAMES := 120

var game: Node
var out_dir := ""
var tag := "entry"
var log_on := false
var rounds := 1
var round := 0
var via := "direct"
var target := "words"
## Piece 222: split the first draw into program compilation, upload and raster by
## timing the same zone three ways in one session.
var split := false
var split_times: Array[float] = []
var split_moving: Array[float] = []
var split_worst: Array[float] = []

var recording := false
var frame := 0
var t0_usec := 0
var rows := PackedStringArray()
var first_frame_ms := -1.0
var worst_ms := 0.0
var over45 := 0
var over100 := 0
var run_ms := 0.0
var longest_run_ms := 0.0
var tail := 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for arg in OS.get_cmdline_args():
		if arg.begins_with("--qa-out="):
			out_dir = arg.get_slice("=", 1)
		if arg.begins_with("--qa-tag="):
			tag = arg.get_slice("=", 1)
		if arg.begins_with("--qa-rounds="):
			rounds = int(arg.get_slice("=", 1))
		if arg.begins_with("--qa-via="):
			via = arg.get_slice("=", 1)
		if arg.begins_with("--qa-zone="):
			target = arg.get_slice("=", 1)
		if arg == "--qa-split":
			split = true
	log_on = OS.get_environment("STARLIGHT_QA_ENTRY_LOG") == "1"
	# A watchdog: a stuck run must not hold a window open forever.
	get_tree().create_timer(240.0).timeout.connect(func() -> void:
		print("ENTRY219 ok=false reason=watchdog")
		get_tree().quit(9)
	)
	await get_tree().create_timer(0.8).timeout
	_run()


func _process(delta: float) -> void:
	if not recording:
		return
	var dt := delta * 1000.0
	var t_ms := (Time.get_ticks_usec() - t0_usec) / 1000.0
	var active: bool = is_instance_valid(game) and is_instance_valid(game.explorer) and game.explorer.active
	frame += 1
	if first_frame_ms < 0.0:
		first_frame_ms = t_ms
	if dt > worst_ms:
		worst_ms = dt
	if dt > 45.0:
		over45 += 1
		run_ms += dt
		if run_ms > longest_run_ms:
			longest_run_ms = run_ms
		if dt > 100.0:
			over100 += 1
	else:
		run_ms = 0.0
	if log_on:
		var draws := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		rows.append("%d,%.3f,%.3f,%d,%d" % [frame, t_ms, dt, draws, 1 if active else 0])
	tail += 1
	if tail >= TAIL_FRAMES:
		recording = false


func _seconds(value: float) -> void:
	await get_tree().create_timer(value).timeout


func _measure(label: String) -> void:
	round += 1
	frame = 0
	t0_usec = Time.get_ticks_usec()
	first_frame_ms = -1.0
	worst_ms = 0.0
	over45 = 0
	over100 = 0
	run_ms = 0.0
	longest_run_ms = 0.0
	tail = 0
	rows = PackedStringArray()
	recording = true
	# `direct` calls the island build the way a probe does; `portal` uses the
	# call a child's walk into the arch makes, veil and all.
	if via == "portal":
		game._request_travel(target)
	else:
		game._travel(target)
	var build_ms := (Time.get_ticks_usec() - t0_usec) / 1000.0
	var wait_until := Time.get_ticks_msec() + 30000
	while recording and Time.get_ticks_msec() < wait_until:
		await get_tree().process_frame
	var total_ms := (Time.get_ticks_usec() - t0_usec) / 1000.0
	print("ENTRY219 round=%d label=%s zone=%s asked=%s build_ms=%.1f first_frame_ms=%.1f worst_ms=%.1f over45=%d over100=%d frozen_ms=%.1f frames=%d total_ms=%.1f" % [
		round, label, str(game.island.id), target, build_ms, first_frame_ms, worst_ms, over45, over100,
		longest_run_ms, frame, total_ms])
	if log_on:
		var path := out_dir.path_join("entry-%s-r%d.csv" % [tag, round])
		var f := FileAccess.open(path, FileAccess.WRITE)
		if f:
			f.store_line("frame,t_ms,dt_ms,draws,active")
			for row in rows:
				f.store_line(row)
			f.close()
			print("ENTRY219 csv=%s rows=%d" % [path, rows.size()])
		else:
			print("ENTRY219 csv_failed=%s" % path)
	_dump_state()


## Piece 221: what a returning child can see and touch, field by field, so a
## cached zone can be compared with one that was rebuilt.
func _dump_state() -> void:
	if not is_instance_valid(game) or not is_instance_valid(game.island):
		return
	var island: IslandRuntime = game.island
	var air: Node = game.get_node_or_null("Air")
	var sun: Node = game.get_node_or_null("Sun")
	var env: Environment = air.environment if air != null else null
	var lines := PackedStringArray()
	lines.append("zone=%s hour=%s" % [island.id, island.hour.hour_key if is_instance_valid(island.hour) else "-"])
	if env != null:
		lines.append("ambient=%s energy=%.4f fog=%s density=%.6f bg=%.3f" % [
			env.ambient_light_color.to_html(false), env.ambient_light_energy,
			str(env.fog_enabled), env.fog_density, env.background_energy_multiplier])
	if sun is DirectionalLight3D:
		lines.append("sun=%s energy=%.3f rot=%s" % [
			sun.light_color.to_html(false), sun.light_energy, str(sun.rotation_degrees.snapped(Vector3.ONE * 0.01))])
	lines.append("aware=%s" % [
		"berry=%s" % str(island.berry.visible if is_instance_valid(island.berry) else "-")])
	var gate_ids := PackedStringArray()
	for key: String in island.gate_items:
		var item: Node = island.gate_items[key]
		gate_ids.append("%s:%s" % [key, str(item.visible) if is_instance_valid(item) else "freed"])
	gate_ids.sort()
	lines.append("gates=%s" % ",".join(gate_ids))
	lines.append("sparkles=%s count=%d" % [
		str(island.sparkles.visible if is_instance_valid(island.sparkles) else "-"),
		island.sparkles.multimesh.instance_count if is_instance_valid(island.sparkles) and island.sparkles.multimesh != null else 0])
	lines.append("curios=%d arrival=%s yaw=%.3f" % [
		island.curios.size(), str(game.explorer.position.snapped(Vector3.ONE * 0.01)), game.explorer.rotation.y])
	lines.append("lantern=%s next=%s" % [
		str(island.zone_lantern.zone) if is_instance_valid(island.zone_lantern) else "-",
		str(island.zone_lantern.next_zone) if is_instance_valid(island.zone_lantern) else "-"])
	# Piece 241: the two colliders the export has to carry. `--script` cannot run in
	# a packed build, so this probe's own log is the export's evidence for them.
	var rim: PackedVector2Array = island.get("rim_outline")
	lines.append("rim241 walls=%d lip=%d" % [int(island.get("rim_walls")), rim.size()])
	var sluice: Node3D = island.get("sluice")
	if is_instance_valid(sluice):
		var blocker: StaticBody3D = sluice.get("gate_blocker")
		if is_instance_valid(blocker):
			for child in blocker.get_children():
				var shape := child as CollisionShape3D
				if shape != null and shape.shape is BoxShape3D:
					var box := shape.shape as BoxShape3D
					lines.append("gate241 size=%s top=%.3f open=%s layer=%d" % [
						str(box.size), shape.global_position.y + box.size.y * 0.5,
						str(sluice.is_open), int(blocker.collision_layer)])
	var nodes := PackedStringArray()
	_walk_visible(island, island, nodes)
	nodes.sort()
	lines.append("tree=%d hash=%d" % [nodes.size(), "\n".join(nodes).hash()])
	lines.append("mem_mb=%.1f" % [OS.get_static_memory_usage() / 1048576.0])
	print("STATE221 round=%d %s" % [round, lines[0]])
	for i in range(1, lines.size()):
		print("STATE221 round=%d %s" % [round, lines[i]])
	if not out_dir.is_empty():
		var text := "\n".join(lines) + "\n--nodes--\n" + "\n".join(nodes) + "\n"
		var f := FileAccess.open(out_dir.path_join("state-%s-r%d.txt" % [tag, round]), FileAccess.WRITE)
		if f:
			f.store_string(text)
			f.close()
		else:
			print("STATE221 write_failed=%s" % out_dir)
		# Piece 227: the same node list on its own, so two runs can be compared line
		# by line for exactly which nodes differ, not only whether the hash matches.
		var nf := FileAccess.open(out_dir.path_join("nodes-%s-r%d.txt" % [tag, round]), FileAccess.WRITE)
		if nf:
			for line in nodes:
				nf.store_line(line)
			nf.close()


func _walk_visible(root: Node, node: Node, into: PackedStringArray) -> void:
	for child in node.get_children():
		if child is Node3D or child is Control or child is Node:
			var vis := true
			if child is Node3D:
				vis = (child as Node3D).visible
			elif child is Control:
				vis = (child as Control).visible
			into.append("%s|%s|%s" % [str(root.get_path_to(child)), child.get_class(), str(vis)])
		_walk_visible(root, child, into)


func _run() -> void:
	game = get_parent()
	if not is_instance_valid(game):
		print("ENTRY219 ok=false reason=no_game")
		get_tree().quit(1)
		return
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	await _seconds(0.8)
	if game.has_method("_begin_play"):
		game._begin_play()
	var deadline := Time.get_ticks_msec() + 60000
	while is_instance_valid(game.explorer) and not game.explorer.active and Time.get_ticks_msec() < deadline:
		await get_tree().process_frame
	if not (is_instance_valid(game.explorer) and game.explorer.active):
		print("ENTRY219 ok=false reason=no_control_at_boot")
		get_tree().quit(2)
		return
	await _seconds(2.0)
	var warm: bool = OS.get_environment("STARLIGHT_QA_NO_FAR_WARM") != "1"
	print("ENTRY219 start=%s zone=%s warm=%s log=%s rounds=%d" % [
		str(game.explorer.position.snapped(Vector3.ONE * 0.1)), str(game.island.id), str(warm), str(log_on), rounds])
	for i in rounds:
		await _measure("r%d" % (i + 1))
		split_times.append(first_frame_ms)
		split_worst.append(worst_ms)
		if i + 1 < rounds:
			await _seconds(1.0)
			game._travel("meadow")
			await _seconds(1.0)
	if split:
		await _split_run()
	print("ENTRY219 ok=true")
	get_tree().quit(0)


## Piece 222: what the first draw is made of, in one session.
##
## Pass 1 is already done (`rounds=1`): a cold process draws a zone it has never
## drawn, so its programs are compiled on that frame.
## Pass 2 rebuilds the same zone (`--qa-no-cache`) now that every program exists:
## the frame still uploads geometry and textures and still rasterises, but compiles
## nothing.
## Pass 3 rebuilds it again at 320x180: the same uploads, a 36th of the pixels.
##
## compilation = pass1 - pass2, upload+raster = pass2, raster(res) = pass2 - pass3.
func _split_run() -> void:
	var island: IslandRuntime = game.island
	var counts := {}
	_count_draw(island, counts)
	print("SPLIT222 zone=%s meshes=%d materials=%d shaders=%d textures=%d" % [
		island.id, counts.get("meshes", 0), counts.get("materials", 0),
		counts.get("shaders", 0), counts.get("textures", 0)])
	print("SPLIT222 rd calls=%d primitives=%d objects=%d video_mb=%.1f texture_mb=%.1f" % [
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0])
	# Piece 224: what the renderer is actually asked to build — distinct material
	# objects, material variants, shader resources, and the engine's own counters.
	var kinds := {}
	_survey_materials(island, kinds)
	print("SPLIT224 standard=%d shader_mat=%d other_mat=%d shader_resources=%d meshes=%d multimeshes=%d canvas_items=%d" % [
		int(kinds.get("standard", 0)), int(kinds.get("shader", 0)), int(kinds.get("other", 0)),
		int(kinds.get("shader_resources", 0)), int(kinds.get("meshes", 0)),
		int(kinds.get("multimeshes", 0)), int(kinds.get("canvas", 0))])
	print("SPLIT224 info buffers=%d video=%d texture=%d scene=%d" % [
		int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_BUFFER_MEM_USED)),
		int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)),
		int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)),
		int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME))])
	var keys := PackedStringArray()
	for entry in ProjectSettings.get_property_list():
		var name := str(entry.get("name", ""))
		if name.begins_with("rendering/shader_compiler") or name.begins_with("rendering/limits") or name == "rendering/renderer/rendering_method":
			keys.append("%s=%s" % [name, str(ProjectSettings.get_setting(name))])
	print("SPLIT224 settings %s" % " ".join(keys))
	var window := get_window()
	var was := window.size
	var cold := split_times[0] if not split_times.is_empty() else -1.0
	await _seconds(1.0)
	game._travel("meadow")
	await _seconds(1.0)
	await _measure("warm")
	var warm := first_frame_ms
	var warm_worst := worst_ms
	await _seconds(1.0)
	game._travel("meadow")
	await _seconds(1.0)
	window.size = Vector2i(320, 180)
	await get_tree().process_frame
	await get_tree().process_frame
	await _measure("small")
	var small := first_frame_ms
	var small_worst := worst_ms
	# Pass 4 and 5: back at full size, one more rebuild each. If full-size rebuilds
	# are cheap now, the 1.5 s in pass 2 was a one-time full-size cost (mipmaps,
	# pipelines), not per-frame fill; if they cost 1.5 s every time, it is fill.
	window.size = was
	await get_tree().process_frame
	await get_tree().process_frame
	await _seconds(1.0)
	game._travel("meadow")
	await _seconds(1.0)
	await _measure("full2")
	var full2 := first_frame_ms
	await _seconds(1.0)
	game._travel("meadow")
	await _seconds(1.0)
	await _measure("full3")
	var full3 := first_frame_ms
	print("SPLIT222 zone=%s cold=%.1f warm_upload_raster=%.1f small_320x180=%.1f compile=%.1f raster_share=%.1f full2=%.1f full3=%.1f worst_cold=%.1f worst_warm=%.1f" % [
		str(game.island.id), cold, warm, small, cold - warm, warm - small, full2, full3,
		split_worst[0] if not split_worst.is_empty() else -1.0, warm_worst])


## Piece 224: count material objects of each kind under the island.
func _survey_materials(node: Node, into: Dictionary) -> void:
	if node is MeshInstance3D:
		into["meshes"] = int(into.get("meshes", 0)) + 1
		var item := node as MeshInstance3D
		var seen := {}
		var surfaces := item.mesh.get_surface_count() if item.mesh != null else 0
		for s in surfaces:
			var material: Material = item.get_active_material(s)
			if material == null:
				continue
			seen[material.get_instance_id()] = material
		for key: int in seen:
			var material: Material = seen[key]
			var material_key := "mat:%d" % key
			if into.has(material_key):
				continue
			into[material_key] = true
			if material is ShaderMaterial:
				into["shader"] = int(into.get("shader", 0)) + 1
				var shader: Shader = (material as ShaderMaterial).shader
				if shader != null:
					into["shader:%d" % shader.get_instance_id()] = true
					into["shader_resources"] = int(into.get("shader_resources", 0)) + 1
			elif material is StandardMaterial3D:
				into["standard"] = int(into.get("standard", 0)) + 1
			else:
				into["other"] = int(into.get("other", 0)) + 1
	if node is MultiMeshInstance3D:
		into["multimeshes"] = int(into.get("multimeshes", 0)) + 1
	for child in node.get_children():
		_survey_materials(child, into)


func _count_draw(node: Node, into: Dictionary) -> void:
	if node is MeshInstance3D:
		into["meshes"] = int(into.get("meshes", 0)) + 1
		var mesh_instance := node as MeshInstance3D
		var surfaces := 0
		if mesh_instance.mesh != null:
			surfaces = mesh_instance.mesh.get_surface_count()
		for s in surfaces:
			var material: Material = mesh_instance.get_active_material(s)
			if material == null:
				continue
			into["materials"] = int(into.get("materials", 0)) + 1
			var key := str(material.get_instance_id())
			if into.has("mat:" + key):
				continue
			into["mat:" + key] = true
			into["shaders"] = int(into.get("shaders", 0)) + 1
			var textures := 0
			if material is StandardMaterial3D:
				var standard := material as StandardMaterial3D
				if standard.albedo_texture != null:
					textures += 1
				if standard.normal_enabled and standard.normal_texture != null:
					textures += 1
			into["textures"] = int(into.get("textures", 0)) + textures
	for child in node.get_children():
		_count_draw(child, into)
