extends SceneTree

## Piece 490 guard: on a fresh save the child loads into Sunbeam Meadow and must
## see the way to every other land. This stands the child at the real load-in
## point, faces the gaze the game gives them, and for each of the six land
## arches measures:
##   - the arch node is in the tree and visible from the root;
##   - its art meshes are visible (not hidden by a visibility toggle or batch);
##   - its name plate is present and visible, with the right land name;
##   - the line from the child's eye to the arch centre is clear (raycast, mask 1);
##   - the arch sits within 55 degrees of the load-in gaze (inside the first frame).
## Measured numbers are printed for every arch. It fails if any arch is missing,
## hidden, renamed, blocked or behind the child. It runs headless in the suite.

const GAME := preload("res://world/meadow.tscn")
const EXPECT := [
	["grove", "Letterleaf Grove"],
	["falls", "Tallybrook Falls"],
	["peaks", "Pattern Peaks"],
	["words", "Storysong Glade"],
	["cove", "Pebblecount Cove"],
	["hollow", "Lantern Hollow"],
]
const EYE_HEIGHT := 1.15
const CONE_DEG := 55.0

var errors := 0
var checks := 0


## 633: name the binary and its hash in the log (same line as qa_base's
## PROBE_BIN); this probe extends SceneTree directly.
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


func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
	print("HUBGUARD %s %s" % ["PASS" if ok else "FAIL", label])


func _frames(n: int) -> void:
	for i in n:
		await process_frame


func _run() -> void:
	var game = GAME.instantiate()
	game.save_base = "user://hub-guard-490-%d" % Time.get_ticks_usec()
	root.add_child(game)
	await _frames(5)
	game._begin_play()
	await _frames(12)
	await physics_frame
	await physics_frame
	var explorer = game.explorer
	var here: Vector3 = explorer.global_position
	var eye: Vector3 = here + Vector3(0, EYE_HEIGHT, 0)
	var yaw: float = explorer.rotation.y
	print("HUBGUARD spawn=%s eye=%s yaw_deg=%.1f fps_ok=true" % [str(here.round()), str(eye.round()), rad_to_deg(yaw)])
	_check(game.island.id == "meadow", "Loads into Sunbeam Meadow")
	_check(absf(rad_to_deg(yaw)) <= 6.0, "The load-in gaze faces the hub axis (yaw %.1f deg)" % rad_to_deg(yaw))
	var portals: Array = []
	for p in game.island.portals:
		portals.append(p)
	_check(portals.size() == EXPECT.size(), "Six land arches exist in the hub (found %d)" % portals.size())
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	for row in EXPECT:
		var to: String = row[0]
		var want_title: String = row[1]
		var portal: Node3D = null
		for p in portals:
			if String(p.get_meta("destination", "")) == to or String(p.name).to_lower().contains(to):
				portal = p
				break
		if portal == null:
			_check(false, "Arch '%s' exists" % to)
			continue
		var at: Vector3 = portal.global_position
		var target: Vector3 = at + Vector3(0, 1.9, 0)
		var dist: float = Vector2(at.x - here.x, at.z - here.z).length()
		var bearing: float = rad_to_deg(wrapf(atan2(-(at.x - here.x), -(at.z - here.z)) - yaw, -PI, PI))
		var meshes: Array = portal.find_children("*", "MeshInstance3D", true, false)
		var vis_meshes := 0
		var vis_in_tree := portal.is_visible_in_tree()
		for m in meshes:
			if (m as MeshInstance3D).is_visible_in_tree():
				vis_meshes += 1
		var title_text := ""
		var label: Label3D = null
		for l in portal.find_children("*", "Label3D", true, false):
			var lab := l as Label3D
			if lab != null and lab.text.strip_edges() != "":
				title_text = lab.text.replace("\n", " ").replace("  ", " ").strip_edges()
				label = lab
				break
		# Ray from the eye to the arch centre. The arch's own nodes may be hit
		# (the gate under the arch), anything else before 0.5 m short of the
		# target is a blocker.
		var blocked := ""
		var hit_dist := -1.0
		var q := PhysicsRayQueryParameters3D.create(eye, target, 1)
		var hit: Dictionary = space.intersect_ray(q)
		if not hit.is_empty():
			hit_dist = eye.distance_to(hit.get("position", eye))
			var collider = hit.get("collider")
			if not portal.is_ancestor_of(collider) and hit_dist < eye.distance_to(target) - 0.5:
				blocked = str(collider.get_path()) if collider is Node else str(collider)
			else:
				hit_dist = -1.0
		var clear := blocked == ""
		print("HUBGUARD ARCH to=%s at=(%.2f,%.2f,%.2f) dist=%.2f bearing_deg=%.1f visible=%s meshes=%d/%d title='%s' label_visible=%s ray=%s" % [
			to, at.x, at.y, at.z, dist, bearing, str(vis_in_tree), vis_meshes, meshes.size(),
			title_text, str(label != null and label.is_visible_in_tree()),
			("clear" if clear else ("HIT %.1f m at %s" % [hit_dist, blocked]))])
		_check(vis_in_tree, "%s arch is visible at load-in" % want_title)
		_check(meshes.size() > 0 and vis_meshes == meshes.size(), "%s arch art is drawn (%d/%d meshes visible)" % [want_title, vis_meshes, meshes.size()])
		_check(title_text == want_title and label != null and label.is_visible_in_tree(), "%s name plate shows at load-in" % want_title)
		# 515: every layer of the arch sign depth-tests, so a tree or wall in front
		# of it hides it instead of the sign drawing over the world.
		var depth_ok: bool = label != null and not label.no_depth_test
		var plate := portal.get_meta("title_plate", null) as MeshInstance3D
		if plate != null:
			var plate_mat := plate.material_override as StandardMaterial3D
			if plate_mat == null or plate_mat.no_depth_test:
				depth_ok = false
		for fr in portal.find_children("TitleFrame", "MeshInstance3D", true, false):
			var fm := (fr as MeshInstance3D).material_override as StandardMaterial3D
			if fm == null or fm.no_depth_test:
				depth_ok = false
		_check(depth_ok, "%s name sign depth-tests every layer (title, frame, plate)" % want_title)
		_check(clear, "%s sightline from load-in eye is clear (ray %.1f m, clear=%s)" % [want_title, eye.distance_to(target), str(clear)])
		_check(absf(bearing) <= CONE_DEG, "%s sits within %.0f deg of the load-in gaze (%.1f deg)" % [want_title, CONE_DEG, bearing])
	game.queue_free()
	await _frames(2)
	print("Hub clarity guard: %d check(s), %d failure(s)" % [checks, errors])
	quit(1 if errors > 0 else 0)
