class_name GroveStory
extends Node3D

## The Lost Letters as an authored rescue adventure: a worried Grove Guardian
## beside the arch, three Letterlings trapped in three different places, and a
## Star Seed glade that opens when the word is finished.

const StaticBatch := preload("res://world/static_geometry_batch.gd")

signal narrated(line: Array)
signal star_revealed
signal star_taken

const RESCUES := {
	"grove-letter-s": {"kind": "vines", "tint": "#d9c8ff", "grove_name": "Sunny the S"},
	"grove-letter-u": {"kind": "log", "tint": "#bfe6ff", "grove_name": "Ula the U"},
	"grove-letter-n": {"kind": "mushroom", "tint": "#ffd3bd", "grove_name": "Nim the N"},
}

## 523: the Listen key (R / pad Y / touch note) beside a sleeping Letterling
## gives this rescue hint and pulses the spot, never a lesson replay.
const RESCUE_HINTS := {
	"grove-letter-s": "The letter S sleeps in the vines. Press Q for the Leafwhisk, then Click: free the letter S.",
	"grove-letter-u": "The letter U sleeps under the log. Step on the wooden lever to free the letter U.",
	"grove-letter-n": "The letter N waits on the cap. Hop onto the spring cap to free the letter N.",
}
const LISTEN_REACH := 5.2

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
## 523: one visible light-wisp cue per un-rescued Letterling (the task's D4).
var markers_root: Node3D


func setup(host_quest: IslandQuest, content: AdventureContent, checkpoint: AdventureSave, audio: AdventureSound, explorer: Explorer) -> void:
	quest = host_quest
	catalog = content
	save = checkpoint
	sound = audio
	player = explorer


func _ready() -> void:
	met_guardian = bool(save.story.get("story-grove-arrive", false))
	_build_guardian()
	_dress_arch()
	_build_rescues()
	_build_glade()
	_build_clearing_cover()
	_batch_static_decoration()
	_build_rescue_markers()
	quest.completed.connect(_on_word_complete)
	quest.changed.connect(_on_quest_changed)


## 483: the arch dressing, the guardian's staff, the rescue alcoves, the little
## lever bases, the vines and the seed-glade furniture never move relative to
## their own roots; only the whole root is tweened, hidden or rotated (a vine
## shrinks as a node, a log slides as a node, the lever turns as a node). Each
## root merges its own static pieces so the draws drop without touching its
## animation, its collider or its visibility. Creatures (the guardian and the
## letterlings) are left whole, like every other critter in the game.
func _batch_static_decoration() -> void:
	if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1":
		return
	for child in get_children():
		if not (child is Node3D) or child is StorybookCreature:
			continue
		if child == glade:
			continue
		StaticBatch.merge_group(child as Node3D)
	if is_instance_valid(glade):
		# Direct meshes only: the curtain, the mote path, the pedestal and the
		# star are separate nodes with their own animation or visibility.
		StaticBatch.merge_group(glade, true)
		for sub in glade.get_children():
			if sub is Node3D and not (sub is MeshInstance3D) and not (sub is StaticBody3D):
				StaticBatch.merge_group(sub as Node3D, true)


func _dress_arch() -> void:
	# A plain imported rectangle framed the Sun Arch. The dressing here is all
	# non-solid: ivy, lanterns, bunting and plinth stones sit outside the walking
	# corridor and never take the answer ray.
	var arch := _arch_position()
	var yaw := float(quest.definition.get("target", {}).get("yaw", 0.0))
	var frame := Node3D.new()
	add_child(frame)
	frame.position = arch
	frame.rotation.y = yaw
	var wood := Scenery.material(Color("#6f4c36"))
	var stone := Scenery.material(Color("#9b9385"))
	var moss := Scenery.material(Color("#5f9a5b"))
	var leaf := Scenery.material(Color("#4c8a52"))
	var gold := Scenery.material(Color("#ffd88f"), 0.9)
	for side in [-1.0, 1.0]:
		var plinth := Scenery.column(frame, 0.62, 0.46, Vector3(side * 2.65, 0.23, 0), stone, 9)
		plinth.scale.z = 0.82
		Scenery.ring(frame, 0.64, 0.05, Vector3(side * 2.65, 0.46, 0), moss).scale.z = 0.82
		for i in 4:
			var angle: float = TAU * float(i) / 4.0 + side
			Scenery.orb(frame, 0.13, Vector3(side * 2.65 + cos(angle) * 0.44, 0.50, sin(angle) * 0.34), moss).scale.y = 0.5
		# Ivy climbing the post and spilling over the beam.
		for i in 5:
			var climb := Vector3(side * 2.42, 0.6 + i * 0.52, 0.12 + sin(i * 1.3) * 0.10)
			Scenery.orb(frame, 0.12, climb, leaf if i % 2 else moss).scale = Vector3(1.1, 0.7, 0.5)
		# Hanging lantern under the beam.
		Scenery.column(frame, 0.016, 0.52, Vector3(side * 1.35, 3.32, 0), stone, 4)
		Scenery.orb(frame, 0.16, Vector3(side * 1.35, 3.02, 0), gold)
		Scenery.ring(frame, 0.19, 0.03, Vector3(side * 1.35, 3.15, 0), stone)
		var lamp := OmniLight3D.new()
		lamp.light_color = Color("#ffd79a")
		lamp.light_energy = 0.45
		lamp.omni_range = 4.2
		lamp.position = Vector3(side * 1.35, 3.0, 0)
		frame.add_child(lamp)
	for i in 9:
		var x := -1.9 + i * 0.48
		var banner := Scenery.box(frame, Vector3(0.30, 0.42, 0.03), Vector3(x, 3.36 - absf(sin(i * 0.7)) * 0.10, 0.16), [moss, gold, leaf][i % 3])
		banner.rotation.z = sin(i * 1.9) * 0.10
		Scenery.column(frame, 0.012, 0.18, Vector3(x, 3.58, 0.16), wood, 4)
	for i in 6:
		var x := -2.2 + i * 0.88
		Scenery.orb(frame, 0.16, Vector3(x, 3.74, 0.0), moss).scale = Vector3(1.4, 0.45, 0.8)
	# Soft stepping stones on the approach so the threshold reads as a doorway.
	for i in 4:
		var step := Scenery.column(frame, 0.44 - i * 0.03, 0.06, Vector3(sin(i * 1.4) * 0.30, 0.03, 1.6 + i * 0.72), stone, 7)
		step.scale.z = 0.62
		step.rotation.y = i * 0.5


## The terrain height under a point, and only the terrain. The first hit can be
## the child's own body after the arch, a tree, or a bower the alcove just built;
## a prop placed on it sits at eye height. `GroundProbe` skips all but ground.
func _ground(x: float, z: float) -> float:
	return GroundProbe.height(self, x, z)


func _arch_position() -> Vector3:
	var target: Dictionary = quest.definition.get("target", {})
	var at := AdventureContent.vec(target.get("at", [0, 0, 18]))
	at.y = _ground(at.x, at.z)
	return at


func _build_guardian() -> void:
	# 444: the guardian moves 2.5 m further off the arrival axis, to the shrine side.
	# 719: the S-trail bows past this spot, so the guardian steps a further 2.3 m
	# off that lane to the shrine side. It still faces the path and stays in the
	# arrival view. Its collider is a child of the creature, so any move of the
	# guardian carries the collider with it.
	var at := _arch_position() + Vector3(-7.4, 0, 6.2)
	at.y = _ground(at.x, at.z)
	guardian = StorybookCreature.new()
	add_child(guardian)
	guardian.setup("guardian")
	guardian.place(at)
	guardian.rotation.y = 0.28
	# 719: one cylinder for the guardian's robe footprint (radius 0.55 m, height
	# 1.78 m from its feet). Layer 1, mask 0, same as the other play solids.
	var body := StaticBody3D.new()
	body.name = "GuardianBody"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = 0.55
	cyl.height = 1.78
	shape.shape = cyl
	shape.position.y = 0.89
	body.add_child(shape)
	guardian.add_child(body)
	guardian.set_mood(StorybookCreature.Mood.SAD)
	guardian.look_at_node(player if is_instance_valid(player) else null)
	# The robe, hood, bark pauldrons and leaf collar are part of the guardian
	# sculpt now, so this only adds the thing a mesh cannot: the lantern light.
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
		_build_rescue_alcove(id, entry)
		entries[id] = entry


func rescues_kind(id: String) -> String:
	return RESCUES[id].kind


## 523: a visible cue at each un-rescued Letterling, readable from the screen
## alone: a soft ring in the letter's own tint on the ground and a three-orb
## light-wisp above the sleeping egg. Built after the static batch so it keeps
## its own node and can pulse and hide; every material depth-tests like any
## other prop (515/516 rule), so trees and walls still hide it.
func _build_rescue_markers() -> void:
	markers_root = Node3D.new()
	markers_root.name = "RescueCues"
	add_child(markers_root)
	for id: String in entries:
		var entry: Dictionary = entries[id]
		if entry.done:
			continue
		var node: Node3D = entry.node
		if not is_instance_valid(node):
			continue
		var tint := Color(RESCUES[id].tint)
		var cue := Node3D.new()
		cue.name = "Cue-" + id
		markers_root.add_child(cue)
		cue.global_position = node.global_position
		# The tint is darkened before it is used as glow so albedo plus emission
		# lands on the letter's own colour instead of washing out to white.
		var ring := Scenery.ring(cue, 0.84, 0.06, Vector3(0, 0.07, 0), Scenery.material(tint.darkened(0.40), 0.9))
		ring.rotation.x = PI * 0.5
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var wisp := Node3D.new()
		wisp.name = "Wisp"
		cue.add_child(wisp)
		var orbs: Array = [
			Scenery.orb(wisp, 0.15, Vector3(0, 1.24, 0), Scenery.material(tint.darkened(0.50), 0.8)),
			Scenery.orb(wisp, 0.30, Vector3(0, 1.62, 0), Scenery.material(tint.darkened(0.42), 1.0)),
			Scenery.orb(wisp, 0.13, Vector3(0, 2.04, 0), Scenery.material(tint.darkened(0.46), 0.9)),
		]
		for orb: MeshInstance3D in orbs:
			orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			# 515/516: the cue is a world prop, so it depth-tests.
			var surface := orb.material_override as StandardMaterial3D
			if surface != null:
				surface.no_depth_test = false
		entry.marker = cue
		entry.marker_ring = ring
		entry.marker_wisp = wisp
		entry.marker_pulse = 0.0


## 523: R beside a sleeping Letterling serves the rescue: pulse its cue and
## speak a plain hint naming the letter and the action. True when a Letterling
## (or its lever / spring cap) is close enough that this is the hint the child
## meant, so the river of lesson replay stays out of the way.
func listen(at: Vector3) -> bool:
	if not is_instance_valid(quest):
		return false
	var best := ""
	var best_gap := LISTEN_REACH
	var best_done := ""
	var done_gap := LISTEN_REACH
	for id: String in entries:
		var entry: Dictionary = entries[id]
		var node: Node3D = entry.node
		if not is_instance_valid(node):
			continue
		var gap := at - node.global_position
		var flat := Vector2(gap.x, gap.z).length()
		for key in ["treadle", "spring"]:
			if entry.has(key) and is_instance_valid(entry[key]):
				var tgap: Vector3 = at - (entry[key] as Node3D).global_position
				flat = minf(flat, Vector2(tgap.x, tgap.z).length())
		if entry.done:
			# 593 (item 7): beside a completed Letterling R gives the next
			# useful hint instead of falling through to the guide line.
			if flat < done_gap:
				done_gap = flat
				best_done = id
			continue
		if flat < best_gap:
			best_gap = flat
			best = id
	if best.is_empty():
		if not best_done.is_empty():
			narrated.emit(["", _next_rescue_hint()])
			return true
		return false
	if quest.definition.get("ordered", false) and best != _next_letter():
		var next_id := _next_letter()
		var next_label := str(quest.item_specs[next_id].get("label", next_id)) if quest.item_specs.has(next_id) else "?"
		# 526: when the next letter is already carried, name what is still
		# missing: it goes into the Sun Arch first.
		if quest.carrying == next_id:
			narrated.emit(["", "Place the letter %s in the Sun Arch first." % next_label])
		else:
			narrated.emit(["", "Find the letter %s first." % next_label])
		return true
	var chosen: Dictionary = entries[best]
	chosen.marker_pulse = 1.0
	if chosen.has("marker") and is_instance_valid(chosen.marker):
		(chosen.marker as Node3D).visible = true
	narrated.emit(["", str(RESCUE_HINTS.get(best, "Zap the sleepy letter free."))])
	return true


## 593 (item 7): the next useful hint once the Letterling you stand beside is
## already free: carry to the arch, the next letter, or the seed/arch after.
func _next_rescue_hint() -> String:
	if quest.complete:
		if is_waiting_for_star():
			return "The Sun Arch is awake. Find the Star Seed beyond it."
		if save.story.get("star-shard", false):
			return "Take the Star Seed through the meadow arch."
		return "Explore Letterleaf Grove."
	if not quest.carrying.is_empty():
		return "Place the letter %s in the Sun Arch first." % quest.carrying_label()
	var next_id := _next_letter()
	if not next_id.is_empty() and quest.item_specs.has(next_id):
		return "Find the letter %s next." % str(quest.item_specs[next_id].get("label", next_id))
	return "Explore Letterleaf Grove."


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


func _build_rescue_alcove(id: String, entry: Dictionary) -> void:
	# Each Letterling waits in its own little place instead of on bare ground:
	# a vine bower, a fallen-log den and a mushroom ring. All of it is decor; no
	# solid is added near the rescue so the answer ray and the walk line stay
	# exactly as the quest tests expect.
	var spot: Vector3 = entry.spot
	var away := spot - _arch_position()
	away.y = 0.0
	away = away.normalized() if away.length() > 0.1 else Vector3(0, 0, -1)
	var side := away.cross(Vector3.UP).normalized()
	var back := spot + away * 2.5
	back.y = _ground(back.x, back.z)
	var wood := Scenery.material(Color("#6a4936"))
	var bark := Scenery.material(Color("#4f3627"))
	var leaf := Scenery.material(Color("#4d8b53"))
	var moss := Scenery.material(Color("#619a58"))
	var cream := Scenery.material(Color("#f2e2c2"))
	var red := Scenery.material(Color("#d2705c"))
	var glow := Scenery.material(Color("#ffe0a0"), 0.9)
	var base := Node3D.new()
	add_child(base)
	base.position = back
	base.rotation.y = atan2(away.x, away.z)
	match entry.kind:
		"vines":
			# A timber bower with a curtain of ivy above the sleepy letter.
			for dir in [-1.0, 1.0]:
				Scenery.column(base, 0.10, 2.9, Vector3(dir * 1.95, 1.45, 0), wood, 7)
				Scenery.orb(base, 0.13, Vector3(dir * 1.95, 2.92, 0), bark)
			Scenery.box(base, Vector3(4.15, 0.16, 0.20), Vector3(0, 2.86, 0), wood)
			for i in 11:
				var x := -1.85 + i * 0.37
				var drop := 0.55 + sin(i * 1.7) * 0.34
				Scenery.column(base, 0.026, drop, Vector3(x, 2.76 - drop * 0.5, 0.0), leaf, 5)
				Scenery.orb(base, 0.10 + (i % 2) * 0.04, Vector3(x, 2.76 - drop, 0.04), leaf).scale = Vector3(0.8, 1.25, 0.6)
			for i in 3:
				Scenery.orb(base, 0.22, Vector3(-1.5 + i * 1.5, 2.95, -0.1), moss).scale = Vector3(1.6, 0.55, 0.9)
		"log":
			# A mossy fallen trunk with a shelf of mushrooms beside the den.
			for i in 3:
				var left := Scenery.column(base, 0.46 - i * 0.06, 3.6, Vector3(-0.2, 0.44 + i * 0.42, i * 0.16), bark, 9)
				left.rotation.z = PI * 0.5
				left.rotation.y = 0.18 * i
				Scenery.orb(base, 0.36, Vector3(-1.82, 0.46 + i * 0.42, i * 0.16), wood).scale = Vector3(0.55, 1.0, 1.0)
			for i in 4:
				var cap := Scenery.orb(base, 0.16, Vector3(-1.2 + i * 0.62, 1.08, -0.42), red)
				cap.scale = Vector3(1.0, 0.42, 1.0)
				Scenery.column(base, 0.055, 0.22, Vector3(-1.2 + i * 0.62, 0.96, -0.42), cream, 6)
			for i in 6:
				Scenery.orb(base, 0.18, Vector3(-1.4 + i * 0.5, 1.02, 0.10), moss).scale = Vector3(1.4, 0.4, 0.9)
		"mushroom":
			# A tall toadstool and a ring of little ones around the sleeping N.
			Scenery.column(base, 0.30, 2.0, Vector3(0.9, 1.0, 0.2), cream, 9)
			var cap := Scenery.orb(base, 1.18, Vector3(0.9, 2.02, 0.2), red)
			cap.scale = Vector3(1.0, 0.52, 1.0)
			for i in 7:
				var angle := TAU * i / 7.0
				Scenery.orb(base, 0.14, Vector3(0.9 + cos(angle) * 0.68, 2.18, 0.2 + sin(angle) * 0.58), cream).scale = Vector3(0.8, 0.35, 0.8)
			for i in 5:
				var angle := TAU * i / 5.0 + 0.4
				var at := Vector3(0.9 + cos(angle) * 2.0, 0.0, 0.2 + sin(angle) * 1.7)
				at.y = _ground(base.global_position.x + at.x, base.global_position.z + at.z) - base.global_position.y
				Scenery.column(base, 0.10, 0.40, at + Vector3.UP * 0.20, cream, 6)
				Scenery.orb(base, 0.30, at + Vector3.UP * 0.42, red).scale = Vector3(1.0, 0.45, 1.0)
	# A small lantern and moss seat make the space read as somewhere, not anywhere.
	Scenery.column(base, 0.07, 1.5, Vector3(2.4, 0.75, 0.5) - Vector3.UP * 0.0, wood, 5)
	Scenery.orb(base, 0.13, Vector3(2.4, 1.56, 0.5), glow)
	var light := OmniLight3D.new()
	light.light_color = Color("#ffd79a")
	light.light_energy = 0.4
	light.omni_range = 3.8
	light.position = Vector3(2.4, 1.5, 0.5)
	base.add_child(light)
	var stone := Scenery.material(Color("#8f8577"))
	for i in 3:
		var step := Scenery.column(base, 0.40, 0.07, Vector3(-0.9 + i * 0.9, 0.03, 1.9 + absf(sin(i)) * 0.2), stone, 7)
		step.scale.z = 0.6
		step.rotation.y = i * 0.6


func _build_clearing_cover() -> void:
	# The imported grove floor is bare brown earth in the middle of the island,
	# which made the arrival read as a dirt car park. A terrain-following moss
	# carpet with a soft edge and about 150 tufts returns it to a forest
	# clearing without touching the imported mesh.
	await get_tree().physics_frame
	var centre := Vector2(0.0, 22.0)
	var rings := 10
	var segments := 30
	var radius := 23.0
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[Array] = []
	for ring in rings + 1:
		var row: Array[Vector3] = []
		var t := float(ring) / rings
		for segment in segments + 1:
			var angle := TAU * float(segment) / segments
			var at := centre + Vector2(cos(angle), sin(angle)) * radius * t
			var y := _ground(at.x, at.y)
			row.append(Vector3(at.x, y + 0.045, at.y))
		rows.append(row)
	var dark := Color("#5d8b4d")
	var light := Color("#78a95f")
	for ring in rings:
		var t := float(ring) / rings
		var fade := 1.0 - smoothstep(0.55, 1.0, t)
		for segment in segments:
			var a: Vector3 = rows[ring][segment]
			var b: Vector3 = rows[ring][segment + 1]
			var c: Vector3 = rows[ring + 1][segment]
			var d: Vector3 = rows[ring + 1][segment + 1]
			for vertex in [a, b, c, b, d, c]:
				var point: Vector3 = vertex
				var tint := dark.lerp(light, 0.5 + 0.5 * sin(point.x * 0.45 + point.z * 0.31))
				tint.a = 0.78 * fade * (0.86 + 0.14 * sin(point.x * 1.7 + point.z * 2.1))
				tool.set_color(tint)
				tool.add_vertex(point)
	var mesh := tool.commit()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.roughness = 1.0
	material.metallic_specular = 0.0
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.render_priority = -1
	var carpet := MeshInstance3D.new()
	carpet.name = "ClearingMoss"
	carpet.mesh = mesh
	carpet.material_override = material
	carpet.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(carpet)
	# Tufts: one MultiMesh, deterministic, kept off the arch threshold and props.
	# Three crossed tapered blades per tuft. A prism or a cone reads as a green
	# crystal at this scale; thin blades read as grass and disappear at distance.
	var tuft := _blade_tuft()
	var tuft_mat := StandardMaterial3D.new()
	tuft_mat.vertex_color_use_as_albedo = true
	tuft_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	tuft_mat.roughness = 1.0
	tuft.surface_set_material(0, tuft_mat)
	var cluster := MultiMesh.new()
	cluster.transform_format = MultiMesh.TRANSFORM_3D
	cluster.use_colors = true
	cluster.mesh = tuft
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261203
	var placements: Array[Transform3D] = []
	var colors: Array[Color] = []
	var arch := _arch_position()
	var letter_spots: Array[Vector3] = []
	for key: String in entries:
		letter_spots.append((entries[key] as Dictionary).spot)
	var spawn_at := Vector2.ZERO
	var trail_points: Array[Vector2] = []
	var spawn_data: Array = quest.definition.get("spawn", [0, 0, 0])
	spawn_at = Vector2(float(spawn_data[0]), float(spawn_data[2]))
	for point: Array in quest.definition.get("trails", []):
		trail_points.append(Vector2(float(point[0]), float(point[1])))
	for i in 620:
		if placements.size() >= 150:
			break
		var angle := rng.randf() * TAU
		var distance := sqrt(rng.randf()) * 20.5
		var x := centre.x + cos(angle) * distance
		var z := centre.y + sin(angle) * distance
		if Vector2(x - arch.x, z - arch.z).length() < 3.4:
			continue
		var blocked := false
		for spot in letter_spots:
			if Vector2(x - spot.x, z - spot.z).length() < 1.8:
				blocked = true
				break
		if not blocked:
			var here := Vector2(x, z)
			for trail_point in trail_points:
				if _segment_distance(here, spawn_at, trail_point) < 1.5:
					blocked = true
					break
		if blocked:
			continue
		var y := _ground(x, z)
		var scale := rng.randf_range(0.7, 1.25)
		placements.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(scale, scale * rng.randf_range(0.85, 1.35), scale)), Vector3(x, y + 0.01, z)))
		colors.append(Color("#4e7c3c").lerp(Color("#78a456"), rng.randf()))
	cluster.instance_count = placements.size()
	for i in placements.size():
		cluster.set_instance_transform(i, placements[i])
		cluster.set_instance_color(i, colors[i])
	var tufts := MultiMeshInstance3D.new()
	tufts.name = "ClearingTufts"
	tufts.multimesh = cluster
	tufts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(tufts)
	_build_stop_tufts(tuft, tuft_mat)


## 721: after the 719 scatter cut the floor at the station stops read plain (the
## 720 audit stop still). A small ring of tufts around each Grove station and
## puzzle stop restores near-ground cover only where the stop cameras look. Its
## own MultiMesh after the shared scatter, fixed offsets from its own seed, no
## collider and no shared-RNG draw, so the scatter count, props, trees and
## colliders do not move. The global grass density stays at 0.16.
func _build_stop_tufts(tuft: ArrayMesh, tuft_mat: StandardMaterial3D) -> void:
	const PER_STOP := 36
	const RING_MIN := 4.0
	const RING_MAX := 6.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261231
	var placements: Array[Transform3D] = []
	var colors: Array[Color] = []
	var specs: Array = []
	var zone: Dictionary = catalog.zones.get("grove", {})
	specs.append_array(zone.get("stations", []))
	specs.append_array(zone.get("puzzles", []))
	for spec: Dictionary in specs:
		if not spec.has("at"):
			continue
		var anchor := AdventureContent.vec(spec.at)
		for i in PER_STOP:
			var angle := TAU * (float(i) + 0.5 * float(i % 2)) / float(PER_STOP) + rng.randf_range(-0.05, 0.05)
			var radius := rng.randf_range(RING_MIN, RING_MAX)
			var x: float = anchor.x + cos(angle) * radius
			var z: float = anchor.z + sin(angle) * radius
			var y := _ground(x, z)
			if not is_finite(y) or y < -30.0 or y > 30.0:
				continue
			var scale := rng.randf_range(0.7, 1.25)
			placements.append(Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(scale, scale * rng.randf_range(0.85, 1.35), scale)), Vector3(x, y + 0.01, z)))
			colors.append(Color("#4e7c3c").lerp(Color("#78a456"), rng.randf()))
	var ring := MultiMesh.new()
	ring.transform_format = MultiMesh.TRANSFORM_3D
	ring.use_colors = true
	ring.mesh = tuft
	ring.instance_count = placements.size()
	for i in placements.size():
		ring.set_instance_transform(i, placements[i])
		ring.set_instance_color(i, colors[i])
	var node := MultiMeshInstance3D.new()
	node.name = "StopTufts"
	node.multimesh = ring
	node.material_override = tuft_mat
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)


func _segment_distance(point: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	if ab.length_squared() < 0.0001:
		return point.distance_to(a)
	var t := clampf((point - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return point.distance_to(a + ab * t)


func _blade_tuft() -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for blade in 3:
		var yaw := TAU * float(blade) / 3.0
		var side := Vector3(-sin(yaw), 0.0, cos(yaw)) * 0.045
		var lean := Vector3(cos(yaw), 0.0, sin(yaw)) * 0.055
		var mid := Vector3(0, 0.20, 0) + lean * 0.6
		tool.add_vertex(-side)
		tool.add_vertex(side)
		tool.add_vertex(mid)
		tool.add_vertex(-side * 0.8 + Vector3(0, 0.06, 0))
		tool.add_vertex(side * 0.8 + Vector3(0, 0.06, 0))
		tool.add_vertex(Vector3(0, 0.34, 0) + lean)
	tool.generate_normals()
	return tool.commit()


func _rescue(id: String) -> void:
	var entry: Dictionary = entries.get(id, {})
	if entry.is_empty() or entry.done:
		return
	if quest.definition.get("ordered", false) and id != _next_letter():
		return
	# A child can zap a later letterling while carrying an earlier letter.
	# Marking it rescued would hide it while the carrying slot refuses it, so
	# leave it available until the carried letter is placed.
	if not quest.carrying.is_empty() and quest.carrying != id:
		return
	entry.done = true
	if entry.has("marker") and is_instance_valid(entry.marker):
		(entry.marker as Node3D).visible = false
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
	narrated.emit(catalog.finale.lines.seed_revealed)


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
	narrated.emit(catalog.finale.lines.seed_carried)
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
			guardian.react("greet", 1.6)
			save.story["story-grove-arrive"] = true
			save.write()
			narrated.emit(catalog.zones["grove"].get("story", {}).get("intro", ["story-grove-arrive", "Letterleaf Grove has lost its letters. Listen, and help the little sounds find their homes."]))
	var calm := is_instance_valid(player) and player.reduced_motion
	for id: String in entries:
		var entry: Dictionary = entries[id]
		var creature: StorybookCreature = entry.creature
		if entry.has("marker") and is_instance_valid(entry.marker):
			var cue: Node3D = entry.marker
			if cue.visible:
				var pulse := maxf(0.0, float(entry.get("marker_pulse", 0.0)) - delta * 1.6)
				entry.marker_pulse = pulse
				var sway := 0.0 if calm else sin(time * 2.2 + float(id.hash() % 7)) * 0.09
				var wisp: Node3D = entry.get("marker_wisp")
				if is_instance_valid(wisp):
					wisp.position.y = 0.10 + sway + pulse * 0.35
					wisp.scale = Vector3.ONE * (1.0 + pulse * 0.55)
				var ring: MeshInstance3D = entry.get("marker_ring")
				if is_instance_valid(ring):
					ring.scale = Vector3.ONE * (1.0 + pulse * 0.30 + (0.0 if calm else sin(time * 3.0 + float(id.hash() % 5)) * 0.07))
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
	if quest.definition.get("ordered", false) and id != _next_letter():
		return
	var trigger: Node3D = entry.get("treadle", entry.get("spring"))
	if not is_instance_valid(trigger):
		return
	var gap := player.global_position - trigger.global_position
	var close := Vector2(gap.x, gap.z).length() < 0.72
	var activation := player.is_on_floor() if entry.has("treadle") else player.velocity.y < -0.5 and gap.y > 0.12
	if close and absf(gap.y) < 0.83 and activation and is_instance_valid(entry.get("target")):
		quest.take_letter_after_rescue(id)


func _next_letter() -> String:
	for spec in quest.definition.get("items", []):
		var item_id := str(spec.get("id", ""))
		if not quest.placed.has(item_id):
			return item_id
	return ""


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
