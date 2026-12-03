class_name GroveStory
extends Node3D

## The Lost Letters as an authored rescue adventure: a worried Grove Guardian
## beside the arch, three Letterlings trapped in three different places, and a
## Star Seed glade that opens when the word is finished.

signal narrated(line: Array)
signal star_revealed
signal star_taken

const RESCUES := {
	"grove-letter-s": {"kind": "vines", "tint": "#d9c8ff", "grove_name": "Sunny the S"},
	"grove-letter-u": {"kind": "log", "tint": "#bfe6ff", "grove_name": "Ula the U"},
	"grove-letter-n": {"kind": "mushroom", "tint": "#ffd3bd", "grove_name": "Nim the N"},
}

var quest: IslandQuest
var catalog: AdventureContent
var save: AdventureSave
var sound: AdventureSound
var player: Explorer
var guardian: StorybookCreature
var entries: Dictionary = {}
var star: Node3D
var star_target: ZapTarget
var glade: Node3D
var star_collected := false
var glade_open := false
var met_guardian := false
var hinted := false
var time := 0.0
var star_shine: MeshInstance3D
var glade_gate: StaticBody3D


func setup(host_quest: IslandQuest, content: AdventureContent, checkpoint: AdventureSave, audio: AdventureSound, explorer: Explorer) -> void:
	quest = host_quest
	catalog = content
	save = checkpoint
	sound = audio
	player = explorer


func _ready() -> void:
	_build_guardian()
	_build_rescues()
	_build_glade()
	quest.completed.connect(_on_word_complete)
	quest.changed.connect(_on_quest_changed)


func _ground(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else 0.0


func _arch_position() -> Vector3:
	var target: Dictionary = quest.definition.get("target", {})
	var at := AdventureContent.vec(target.get("at", [0, 0, 18]))
	at.y = _ground(at.x, at.z)
	return at


func _build_guardian() -> void:
	var at := _arch_position() + Vector3(-4.4, 0, 1.6)
	at.y = _ground(at.x, at.z)
	guardian = StorybookCreature.new()
	add_child(guardian)
	guardian.setup("guardian")
	guardian.place(at)
	guardian.rotation.y = PI - 0.35
	guardian.set_mood(StorybookCreature.Mood.SAD)
	guardian.look_at_node(player if is_instance_valid(player) else null)
	# Staff of twisted wood with a sleepy lantern, so the silhouette reads as a guardian.
	var staff := Node3D.new()
	add_child(staff)
	staff.position = at + Vector3(0.62, 0.0, 0.18)
	var wood := Scenery.material(Color("#6a4630"))
	var shaft := Scenery.column(staff, 0.055, 2.05, Vector3(0, 1.02, 0), wood, 6)
	shaft.rotation.z = -0.10
	var lantern := Scenery.orb(staff, 0.20, Vector3(0.16, 2.12, 0), Scenery.material(Color("#ffd987"), 1.4))
	Scenery.ring(staff, 0.24, 0.03, Vector3(0.16, 2.12, 0), Scenery.material(Color("#8d6a43")))
	var light := OmniLight3D.new()
	light.light_color = Color("#ffd18a")
	light.light_energy = 0.8
	light.omni_range = 4.2
	staff.add_child(light)
	light.position = Vector3(0.16, 2.12, 0)


func _build_rescues() -> void:
	for id: String in RESCUES.keys():
		if not quest.item_specs.has(id):
			continue
		var spec: Dictionary = quest.item_specs[id]
		var node: Node3D = quest.item_nodes.get(id)
		if not node is Node3D:
			continue
		var saved := save.quest_items.has(id) or bool(save.story.get("rescue-" + id, false))
		var entry := {"id": id, "kind": rescues_kind(id), "node": node, "spot": node.position, "done": saved, "placed": save.quest_items.has(id)}
		entry.vines = []
		for child in node.get_children():
			if child is ZapTarget:
				entry.target = child
				break
		var creature := StorybookCreature.new()
		add_child(creature)
		creature.setup("letterling", Color(RESCUES[id].tint))
		creature.place(node.position + Vector3(0, 0.1, 0))
		creature.visible = saved
		creature.set_mood(StorybookCreature.Mood.SCARED)
		entry.creature = creature
		if not saved:
			_build_prop(id, entry)
		elif entry.placed:
			creature.place(_socket_position(id))
		entries[id] = entry


func rescues_kind(id: String) -> String:
	return RESCUES[id].kind


func _build_prop(id: String, entry: Dictionary) -> void:
	var at: Vector3 = entry.spot
	var wood := Scenery.material(Color("#7a5238"))
	var dark := Scenery.material(Color("#32222a"))
	var green := Scenery.material(Color("#4f8c53"))
	match entry.kind:
		"vines":
			for i in 3:
				var vine := Node3D.new()
				add_child(vine)
				var angle := TAU * float(i) / 3.0
				vine.position = at + Vector3(cos(angle) * 0.62, 0.0, sin(angle) * 0.62)
				Scenery.column(vine, 0.055, 1.25, Vector3(0, 0.62, 0), green, 6)
				for j in 3:
					Scenery.orb(vine, 0.14, Vector3(cos(angle + j) * 0.16, 0.35 + j * 0.24, sin(angle + j) * 0.16), green)
				entry.vines.append(vine)
		"log":
			# The log lies beside the letterling so it frames the hiding place
			# without covering the zap target.
			var log := Node3D.new()
			add_child(log)
			log.position = at + Vector3(-1.5, 0.0, -0.4)
			log.rotation.y = 0.4
			entry.prop = log
			# A broad lever can be worked on foot. The original visual target
			# remains usable as the accessible tool alternative.
			var treadle := _lever(at + Vector3(0.95, 0, 1.35))
			entry.treadle = treadle
			var trunk := Scenery.column(log, 0.52, 2.1, Vector3(0, 0.46, 0), wood, 10)
			trunk.rotation.z = PI * 0.5
			Scenery.orb(log, 0.47, Vector3(-1.02, 0.46, 0), dark).scale = Vector3(0.55, 1.0, 1.0)
			for j in 3:
				Scenery.orb(log, 0.10, Vector3(-0.3 + j * 0.35, 1.02, 0.18), green).scale = Vector3(1.4, 0.4, 1.0)
		"mushroom":
			var cap := Node3D.new()
			add_child(cap)
			cap.position = at + Vector3(1.4, 0.0, -0.5)
			entry.prop = cap
			Scenery.column(cap, 0.26, 0.62, Vector3(0, 0.31, 0), Scenery.material(Color("#f3e8d2")), 8)
			var top := Scenery.orb(cap, 0.98, Vector3(0, 0.66, 0), Scenery.material(Color("#d9725c")))
			top.scale = Vector3(1.0, 0.48, 1.0)
			entry.spring = _lever(at + Vector3(1.55, 0, 1.35), true)
			for j in 4:
				var spot := Scenery.orb(cap, 0.13, Vector3(cos(j * 1.9) * 0.52, 0.86, sin(j * 1.9) * 0.52), Scenery.material(Color("#ffe9d0")))
				spot.scale = Vector3(1.0, 0.25, 1.0)


func _rescue(id: String) -> void:
	var entry: Dictionary = entries.get(id, {})
	if entry.is_empty() or entry.done:
		return
	entry.done = true
	save.story["rescue-" + id] = true
	save.write()
	var collected := save.quest_items.has(id) or quest.carrying == id
	var node: Node3D = entry.node
	node.visible = not collected
	if entry.has("target") and entry.target is ZapTarget:
		entry.target.collision_layer = 0 if collected else 2
	if entry.has("treadle"):
		entry.treadle.rotation.x = 0.20
	if entry.has("spring"):
		entry.spring.scale.y = 0.48
	for vine in entry.get("vines", []):
		if not is_instance_valid(vine):
			continue
		var burst := create_tween()
		burst.set_parallel(true)
		burst.tween_property(vine, "scale", Vector3(0.05, 0.05, 0.05), 0.7).set_trans(Tween.TRANS_BACK)
		burst.tween_property(vine, "position", vine.position + Vector3(0, 1.1, 0), 0.7)
		burst.chain().tween_callback(vine.hide)
	if entry.has("prop") and is_instance_valid(entry.prop):
		var prop: Node3D = entry.prop
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(prop, "position", prop.position + Vector3(0.9, -1.1, 0.2), 0.9).set_trans(Tween.TRANS_BACK)
		tween.tween_property(prop, "rotation", Vector3(0.3, 0.4, 0.6), 0.9)
		tween.chain().tween_callback(prop.hide)
	var creature: StorybookCreature = entry.creature
	creature.visible = true
	creature.set_mood(StorybookCreature.Mood.HAPPY)
	creature.react("celebrate", 1.8)
	creature.look_at_node(player)
	if is_instance_valid(sound):
		sound.effect("rescue")

	if is_instance_valid(guardian):
		guardian.react("hop", 1.2)


func _on_quest_changed() -> void:
	if is_instance_valid(guardian):
		var solved := 0
		for id: String in entries:
			if save.quest_items.has(id):
				solved += 1
		guardian.set_mood(StorybookCreature.Mood.HAPPY if solved > 0 else StorybookCreature.Mood.SAD)
	for id: String in entries:
		var entry: Dictionary = entries[id]
		if not entry.done and (quest.carrying == id or save.quest_items.has(id)):
			_rescue(id)
		if not save.quest_items.has(id):
			continue
		if entry.get("placed", false):
			continue
		entry.placed = true
		var creature: StorybookCreature = entry.creature
		if is_instance_valid(creature):
			creature.react("celebrate", 1.6)
			var socket_at := _socket_position(id)
			creature.place(creature.position)
			var tween := create_tween()
			tween.tween_property(creature, "position", socket_at, 1.4).set_trans(Tween.TRANS_SINE)
			tween.parallel().tween_property(creature, "rotation", Vector3(0, PI, 0), 1.4)


func _on_word_complete(_quest: IslandQuest = null) -> void:
	if glade_open:
		return
	glade_open = true
	if is_instance_valid(guardian):
		guardian.react("celebrate", 2.6)
		guardian.set_mood(StorybookCreature.Mood.HAPPY)
	narrated.emit(catalog.zones["grove"].get("quest_done", ["story-grove-complete", "The grove is singing again! One Starberry is yours."]))
	if is_instance_valid(sound):
		sound.effect("win")
	_reveal_glade()


func _build_glade() -> void:
	var arch := _arch_position()
	var centre := arch + Vector3(0, 0, -9.0)
	centre.y = _ground(centre.x, centre.z)
	glade = Node3D.new()
	add_child(glade)
	glade.position = centre
	# Curtain of vines that sleeps in front of the hidden hollow.
	var curtain := Node3D.new()
	glade.add_child(curtain)
	curtain.position = Vector3(0, 0, 5.0)
	for i in 9:
		var x := -2.2 + i * 0.55
		var vine := Scenery.column(curtain, 0.07, 2.6, Vector3(x, 1.3, 0), Scenery.material(Color("#3f7a4d")), 6)
		vine.rotation.z = sin(i * 1.3) * 0.14
		for j in 2:
			Scenery.orb(curtain, 0.12, Vector3(x + 0.1, 0.7 + j * 0.9, 0.05), Scenery.material(Color("#5fa05c")))
	glade.set_meta("curtain", curtain)
	# Only the passage is solid; keep ground and letter approaches unchanged.
	glade_gate = StaticBody3D.new()
	curtain.add_child(glade_gate)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(4.6, 2.5, 0.35)
	shape.shape = box
	shape.position.y = 1.25
	glade_gate.add_child(shape)
	glade_gate.collision_layer = 0 if quest.complete else 1
	_dress_seed_glade(centre)
	glade.visible = true
	# Ring of light motes leads to the pedestal.
	var path := Node3D.new()
	glade.add_child(path)
	var glow := Scenery.material(Color("#ffe9a8"), 1.3)
	for i in 7:
		var mote := Scenery.orb(path, 0.13, Vector3(sin(i) * 0.35, 0.35 + sin(i * 1.2) * 0.12, 3.6 - i * 0.55), glow)
		mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pedestal := Node3D.new()
	glade.add_child(pedestal)
	pedestal.position = Vector3(0, 0, -1.6)
	Scenery.column(pedestal, 0.42, 0.62, Vector3(0, 0.31, 0), Scenery.material(Color("#c8c2b4")), 8)
	Scenery.ring(pedestal, 0.52, 0.05, Vector3(0, 0.66, 0), glow)
	star = Node3D.new()
	pedestal.add_child(star)
	star.position = Vector3(0, 0.95, 0)
	var star_mesh := PrismMesh.new()
	star_mesh.size = Vector3(0.5, 0.66, 0.2)
	Scenery.place(star, star_mesh, Vector3.ZERO, Scenery.material(Color("#ffd280"), 1.5))
	for i in 3:
		var leaf := Scenery.orb(star, 0.11, Vector3(cos(i * 2.1) * 0.16, 0.24, sin(i * 2.1) * 0.16), Scenery.material(Color("#a8e07f"), 0.4))
		leaf.scale = Vector3(0.6, 1.3, 0.3)
		leaf.rotation.z = i * 0.9
	star_shine = Scenery.orb(star, 0.55, Vector3.ZERO, Scenery.material(Color("#fff1bd"), 0.5))
	star_shine.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	star_target = ZapTarget.new(Vector3(1.6, 2.0, 1.6))
	star.add_child(star_target)
	star_target.zapped.connect(_take_star)
	star.visible = false
	if quest.complete:
		glade_open = true
		curtain.hide()
		star.visible = not save.story.get("star-shard", false)
	_sync_star_target()


func _reveal_glade() -> void:
	glade.visible = true
	glade_gate.set_deferred("collision_layer", 0)
	star.visible = not save.story.get("star-shard", false)
	var curtain: Node3D = glade.get_meta("curtain")
	if is_instance_valid(curtain):
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(curtain, "position", curtain.position + Vector3(0, -2.8, 0), 1.6).set_trans(Tween.TRANS_SINE)
		tween.tween_property(curtain, "rotation", Vector3(0.4, 0, 0.2), 1.6)
	_sync_star_target()
	star_revealed.emit()
	narrated.emit(catalog.zones["grove"].get("glade_open", ["gate-open-7d3e9ef2", "The leaves danced off! A hollow is open behind them."]))


func _take_star() -> void:
	if star_collected:
		return
	star_collected = true
	save.story["star-shard"] = true
	save.write()
	star.visible = false
	_sync_star_target()
	if is_instance_valid(sound):
		sound.effect("coin")
	narrated.emit(catalog.zones["grove"].get("star_found", ["shard-line-4454d6c0", "A Star shard! It is a golden star. Carry it to the Star Tree!"]))
	star_taken.emit()
	_on_quest_changed()


func _sync_star_target() -> void:
	if not is_instance_valid(star_target):
		return
	var live := not star_collected and is_instance_valid(glade) and glade.visible and is_instance_valid(star) and star.visible
	star_target.collision_layer = 2 if live else 0


func is_waiting_for_star() -> bool:
	return glade_open and not save.story.get("star-shard", false)


func set_player(explorer: Explorer) -> void:
	if explorer != null:
		player = explorer


func _process(delta: float) -> void:
	if is_instance_valid(quest) and is_instance_valid(quest.explorer):
		player = quest.explorer
	if not is_instance_valid(player):
		return
	time += delta
	if is_instance_valid(star_shine):
		star_shine.scale = Vector3.ONE * (1.0 + sin(time * 2.2) * 0.12)
	if is_instance_valid(star):
		star.rotation.y += delta * 0.8
	if is_instance_valid(guardian):
		guardian.look_at_node(player)
		if guardian.global_position.distance_to(player.global_position) < 9.0 and not met_guardian:
			met_guardian = true
			guardian.set_mood(StorybookCreature.Mood.SAD)
			narrated.emit(catalog.zones["grove"].get("guardian", ["story-grove-arrive", "Letterleaf Grove has lost its letters. Listen, and help the little sounds find their homes."]))
	for id: String in entries:
		var entry: Dictionary = entries[id]
		var creature: StorybookCreature = entry.creature
		if is_instance_valid(creature) and not entry.done:
			creature.tremble = maxf(creature.tremble, 0.2)
			_work_rescue(id, entry)



func _socket_position(id: String) -> Vector3:
	return _arch_position() + Vector3(-0.9 + float(quest.item_index(id)) * 0.9, 1.15, 0.5)


func _lever(at: Vector3, spring := false) -> Node3D:
	var base := Node3D.new()
	add_child(base)
	base.position = Vector3(at.x, _ground(at.x, at.z) + 0.08, at.z)
	var gold := Scenery.material(Color("#d89156"))
	var burgundy := Scenery.material(Color("#945b63"))
	if spring:
		Scenery.column(base, 0.28, 0.23, Vector3.UP * 0.11, burgundy)
		Scenery.orb(base, 0.72, Vector3.UP * 0.33, gold).scale = Vector3(1, 0.28, 1)
		for i in 5:
			var angle := TAU * i / 5.0
			Scenery.orb(base, 0.09, Vector3(cos(angle) * 0.35, 0.49, sin(angle) * 0.35), Scenery.material(Color("#ffe4b6")))
	else:
		Scenery.box(base, Vector3(1.35, 0.16, 1.28), Vector3.UP * 0.11, burgundy)
		for i in 3:
			Scenery.box(base, Vector3(0.33, 0.13, 1.20), Vector3((i - 1) * 0.42, 0.22, 0), gold)
	return base


func _work_rescue(id: String, entry: Dictionary) -> void:
	if not player.active or not quest.carrying.is_empty():
		return
	var trigger: Node3D = entry.get("treadle", entry.get("spring"))
	if not is_instance_valid(trigger):
		return
	var gap := player.global_position - trigger.global_position
	var close := Vector2(gap.x, gap.z).length() < 0.72
	var activation := player.is_on_floor() if entry.has("treadle") else player.velocity.y < -0.5 and gap.y > 0.12
	if close and absf(gap.y) < 0.83 and activation and is_instance_valid(entry.get("target")):
		quest.take_letter_after_rescue(id)


func _dress_seed_glade(centre: Vector3) -> void:
	var stone := Scenery.material(Color("#80798e"))
	var gold := Scenery.material(Color("#d6ae73"))
	var wood := Scenery.material(Color("#6b5042"))
	# Two low piers frame the reveal without closing the approach corridor.
	for side in [-1, 1]:
		var x: float = centre.x + side * 2.5
		var z := centre.z + 5.0
		var p := Vector3(x, _ground(x, z), z) - centre
		Scenery.column(glade, 0.54, 0.30, p + Vector3.UP * 0.15, stone, 10)
		Scenery.column(glade, 0.30, 2.50, p + Vector3.UP * 1.40, wood, 10)
		Scenery.column(glade, 0.42, 0.18, p + Vector3.UP * 2.65, gold, 10)
		Scenery.orb(glade, 0.24, p + Vector3.UP * 2.99, Scenery.material(Color("#ffe1a4"), 0.22))
	var flint := Scenery.material(Color("#beb19a"))
	for i in 7:
		var x := centre.x + sin(i * 0.7) * 0.48
		var z := centre.z + 4.3 - 0.80 * i
		var p := Vector3(x, _ground(x, z) + 0.035, z) - centre
		var slab := Scenery.column(glade, 0.47, 0.08, p, flint, 8)
		slab.scale.z = 0.73
		slab.rotation.y = i * 0.58
