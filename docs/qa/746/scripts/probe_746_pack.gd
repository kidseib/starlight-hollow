extends "qa_base.gd"

## Piece 746 build proof FROM INSIDE THE EXPORTED PACK (engine --main-pack on the
## exported StarlightHollow.exe): packed project and version godot-alpha.11.130;
## Grove roll stand StandRing (744): 57 shapes = 2 posts + 7 base boxes (0,1,2,3,
## 9,10,11; boxes 4..8 absent) + 24 hoop + 24 lit hoop, layer 1 / mask 0, in
## camera_ignored_solids, rest state 33 enabled / 24 disabled; Hollow loads with
## 6 MoonSolid bodies. Pins and draws come from probe_731 mode world on the pack.
## Prints lines tagged QA746.

var state := "pack"


func _scenario() -> void:
	var packed := FileAccess.file_exists("res://project.binary") and not FileAccess.file_exists("res://project.godot")
	var vs: String = str(ProjectSettings.get_setting("application/config/version", "?"))
	print("QA746 pack project_binary=%s project_godot=%s template=%s version_setting=%s engine=%s display=%s image=%dx%d" % [
		str(FileAccess.file_exists("res://project.binary")), str(FileAccess.file_exists("res://project.godot")),
		str(OS.has_feature("template")), vs, str(Engine.get_version_info().get("string", "?")),
		DisplayServer.get_name(), root.get_texture().get_width(), root.get_texture().get_height()])
	_check(packed, "746 runs from the packed project (project.binary present, no project.godot)")
	_check(vs == "godot-alpha.11.130", "746 pack version string is godot-alpha.11.130 (%s)" % vs)
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_play()
		await _frames(2)
	_play()
	await _seconds(0.5)
	await _grove746()
	await _hollow746()
	_complete()


func _play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	await _frames(20)
	_play()
	game.hud.visible = false


func _to_zone(id: String) -> bool:
	if is_instance_valid(game.island) and game.island.id == id:
		return true
	game._load_island(id)
	await _wait_island(id)
	return is_instance_valid(game.island) and game.island.id == id


func _grove746() -> void:
	_check(await _to_zone("grove"), "746 pack loaded the Grove")
	var island = game.island
	var stand: Node = get_first_node_in_group("roll_stands")
	if stand == null and island != null and island.get("roll_stands") != null and (island.roll_stands as Array).size() > 0:
		stand = (island.roll_stands as Array)[0]
	_check(stand != null, "746 pack Grove roll stand present")
	if stand == null:
		return
	var R: Vector3 = stand.ring_at
	var ring_node: Node3D = stand.get_node_or_null("Ring") as Node3D
	var body: StaticBody3D = ring_node.get_node_or_null("StandRing") as StaticBody3D if ring_node != null else null
	_check(body != null, "746 pack StandRing exists under Ring")
	if body == null:
		return
	var posts := 0
	var base: Array = []
	var hoop := 0
	var lit := 0
	var other: Array = []
	var enabled := 0
	var disabled := 0
	for ch in body.get_children():
		var cs := ch as CollisionShape3D
		if cs == null:
			continue
		if cs.disabled:
			disabled += 1
		else:
			enabled += 1
		var nm := String(cs.name)
		var bx := cs.shape as BoxShape3D
		if bx == null:
			other.append(nm)
		elif absf(bx.size.x - 0.06) < 0.001 and absf(bx.size.y - 1.48) < 0.001:
			posts += 1
		elif nm.begins_with("BaseBox"):
			base.append(nm)
		elif nm.begins_with("HoopBoxLit"):
			lit += 1
		elif nm.begins_with("HoopBox"):
			hoop += 1
		else:
			other.append(nm)
	base.sort()
	var total: int = posts + base.size() + hoop + lit + other.size()
	print("QA746 grove stand ring_at=(%.2f,%.2f,%.2f) StandRing total=%d posts=%d base=%d hoop=%d lit=%d other=%s base=%s enabled=%d disabled=%d layer=%d mask=%d ignored=%s" % [
		R.x, R.y, R.z, total, posts, base.size(), hoop, lit, str(other), str(base), enabled, disabled,
		body.collision_layer, body.collision_mask, str(body.is_in_group("camera_ignored_solids"))])
	_check(total == 57 and posts == 2 and base.size() == 7 and hoop == 24 and lit == 24 and other.is_empty(),
		"746 pack StandRing: 57 shapes = 2 posts + 7 base + 24 hoop + 24 lit, nothing else")
	_check(base == ["BaseBox0", "BaseBox1", "BaseBox10", "BaseBox11", "BaseBox2", "BaseBox3", "BaseBox9"],
		"746 pack base boxes are 0,1,2,3,9,10,11 (boxes 4..8 absent, open west band)")
	_check(body.collision_layer == 1 and body.collision_mask == 0 and body.is_in_group("camera_ignored_solids"),
		"746 pack StandRing layer 1, mask 0, in camera_ignored_solids")
	_check(enabled == 33 and disabled == 24,
		"746 pack StandRing rest state: 33 enabled (2 posts + 7 base + 24 hoop), 24 lit disabled")


func _hollow746() -> void:
	_check(await _to_zone("hollow"), "746 pack loaded Lantern Hollow")
	var island = game.island
	if island == null:
		return
	var moons := 0
	for n: Node in island.find_children("*", "StaticBody3D", true, false):
		if String(n.name).begins_with("MoonSolid"):
			moons += 1
	var lights: int = island.find_children("*", "Light3D", true, false).size()
	print("QA746 hollow moon_solids=%d lights=%d" % [moons, lights])
	_check(moons == 6, "746 pack Hollow: 6 MoonSolid bodies (%d)" % moons)
