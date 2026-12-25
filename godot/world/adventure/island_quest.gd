class_name IslandQuest
extends Node3D

signal narrated(line: Array)
signal honey_line(line: Array)
signal changed
signal fumbled
signal completed(quest: IslandQuest)
signal cue(name: String)

const PATTERN_BEAT := 0.38

const CountingWheel = preload("res://world/adventure/counting_wheel.gd")

const MODELS := {
	"letters": "res://assets/models/quest/letterling.glb",
	"wheel": "res://assets/models/quest/wheel_paddle.glb",
	"pattern": "res://assets/models/quest/rune_stone.glb",
	"story": "res://assets/models/quest/story_page.glb",
	"treasure": "res://assets/models/quest/cove_shell.glb",
	"chest": "res://assets/models/quest/treasure_chest.glb",
}

var catalog: AdventureContent
var save: AdventureSave
var definition: Dictionary
var island_id := ""
var accent := Color.WHITE
var quest_id := ""
var kind := ""
var complete := false
var carrying := ""
var placed: Dictionary = {}
var activated: Dictionary = {}
var sequence_index := 0
var item_specs: Dictionary = {}
var item_nodes: Dictionary = {}
var target_node: Node3D
var target_zap: ZapTarget
## 553: the target the current "Click ..." prompt names (null for any other
## prompt). Read by the Meadow prompt after `nearby_prompt` to name the press.
## 555: the pill's own reach anchor and range for that target.
var prompt_target: ZapTarget
var prompt_anchor := Vector3.ZERO
var prompt_range := 0.0
var wheel: CountingWheel
var chest_lid: Node3D
var socket_nodes: Array[Node3D] = []
var socket_flash := 0.0
var jam := 0.0
var carried_icon: Sprite3D
var banner: Node3D
var story_slots: Array[MeshInstance3D] = []
var story_waiting := Scenery.material(Color("#71516a"))
var story_next := Scenery.material(Color("#ffd387"), 0.21)
var story_filled := Scenery.material(Color("#9dd9bc"), 0.16)
var pattern_plates: Array[MeshInstance3D] = []
var pattern_trail: Node3D
var pattern_preview := -1.0
var pattern_shown_step := -1
var pattern_waiting := Scenery.material(Color("#564e75"))
var pattern_next := Scenery.material(Color("#fbc66b"), 0.27)
var pattern_lit := Scenery.material(Color("#75d6bd"), 0.19)
var time := 0.0
var explorer: Explorer


func setup(zone_id: String, data: AdventureContent, progress: AdventureSave, color: Color) -> void:
	island_id = zone_id
	catalog = data
	save = progress
	accent = color
	definition = data.quests.get(zone_id, {})
	if definition.is_empty():
		return
	quest_id = str(definition.get("id", ""))
	kind = str(definition.get("kind", ""))
	complete = save.quests.has(quest_id)
	for item: Dictionary in definition.get("items", []):
		item_specs[str(item.id)] = item
		if save.quest_items.has(item.id):
			placed[item.id] = true
	if kind == "pattern":
		for item: Dictionary in definition.get("items", []):
			if save.quest_items.has(item.id):
				activated[item.id] = true
		sequence_index = activated.size()


func _ready() -> void:
	if definition.is_empty():
		queue_free()
		return
	_build_target()
	_refresh_sockets()
	_refresh_story_slots()
	if is_instance_valid(wheel):
		wheel.show_progress(placed.size())
	for item: Dictionary in definition.get("items", []):
		if kind == "pattern":
			_build_pad(item)
		elif not placed.has(item.id):
			_build_item(item)
		else:
			_show_placed(item)
	if complete:
		_finish(true)
	elif QuestRules.complete(definition, placed, activated):
		_finish(false)


func tick(delta: float, player: Explorer) -> void:
	explorer = player
	time += delta
	var calm := player != null and player.reduced_motion
	if kind == "pattern":
		_tick_pattern(delta)
	else:
		for id: String in item_nodes:
			var node: Node3D = item_nodes[id]
			if is_instance_valid(node) and node.visible and not calm and kind != "treasure":
				node.position.y = float(node.get_meta("base_y", node.position.y)) + sin(time * 2.1 + float(id.hash() % 10)) * 0.08
				node.rotation.y += delta * 0.45
			if is_instance_valid(node) and node.visible and node.has_meta("cue_wisp"):
				var wisp := node.get_meta("cue_wisp") as Node3D
				if is_instance_valid(wisp):
					wisp.position.y = 0.0 if calm else sin(time * 1.8 + 0.7) * 0.07
	if is_instance_valid(wheel):
		if jam > 0.0:
			jam = maxf(0.0, jam - delta)
			if jam == 0.0:
				wheel.show_progress(placed.size())
		wheel.tick(delta, complete, jam > 0.0, calm)
	if is_instance_valid(chest_lid) and complete:
		var lid_target := -0.72 if calm else -0.72 + sin(time * 1.4) * 0.03
		chest_lid.rotation.x = move_toward(chest_lid.rotation.x, lid_target, delta * 2.4)
	if is_instance_valid(banner):
		banner.scale = banner.scale.lerp(Vector3.ONE, 1.0 - exp(-delta * 3.2))
	socket_flash = maxf(0.0, socket_flash - delta)
	if placed.size() < socket_nodes.size() and not complete:
		var waiting: Node3D = socket_nodes[placed.size()]
		var ring := waiting.get_meta("ring") as MeshInstance3D
		if is_instance_valid(ring):
			ring.scale = Vector3.ONE * (1.0 + (0.0 if calm else sin(time * 3.6) * 0.10))
			if socket_flash > 0.0:
				ring.material_override = Scenery.material(Color("#ffb066"), 0.45)


func _item_target(id: String) -> ZapTarget:
	if not item_nodes.has(id) or not is_instance_valid(item_nodes[id]):
		return null
	for child in (item_nodes[id] as Node).get_children():
		if child is ZapTarget:
			return child
	return null


func nearby_prompt(at: Vector3) -> String:
	prompt_target = null
	prompt_anchor = Vector3.ZERO
	prompt_range = 0.0
	if kind == "pattern" and is_instance_valid(target_node) and at.distance_to(target_node.global_position) < 3.4:
		return "✦  Listen to the stones" if complete else "✦  Hear the pattern here"
	if complete:
		return ""
	if is_instance_valid(target_node) and at.distance_to(target_node.global_position) < 5.0:
		if kind == "story":
			# 526: the Stage prompt names the page and the button, and says to
			# stow the Leafwhisk first when it is in hand (a click with the whisk
			# out only swings it).
			# 571 (L1): "Click" only when the named click would land; otherwise the
			# pill says to turn, move closer or find a clear view first.
			if carrying.is_empty():
				return "✦  Bring a story page to the Story Stage"
			if explorer != null and explorer.using_whisk:
				return "Q  Stow the Leafwhisk  •  then Click: place the %s page" % carrying_label()
			return _click_pill(target_zap, target_node.global_position, 5.0, "the Story Stage", "place the %s page on the Story Stage" % carrying_label(), "place the %s page on the Story Stage" % carrying_label())
		if kind == "wheel":
			if carrying.is_empty():
				return "✦  Find paddle %d" % (placed.size() + 1)
			return "✦  Fit paddle %s to the wheel" % carrying_label()
		if authored_rescues and kind == "letters":
			# 523: the Sun Arch prompt names the letter and the button, and says
			# to stow the Leafwhisk first when it is still in hand (a click with
			# the whisk out only swings it).
			if carrying.is_empty():
				return "✦  Bring a lost letter to the Sun Arch"
			if explorer != null and explorer.using_whisk:
				return "Q  Stow the Leafwhisk  •  then Click: place the letter %s" % carrying_label()
			# 568 (O8): the pill only says Click when the click would land. The
			# named target needs the child facing the arch (60 degrees), the
			# camera within 30 degrees and a clear line of sight (the 555/557
			# rules, unchanged). 571 (L4): the turn wording is kept for the
			# back-turned case; far and blocked get their own words.
			return _click_pill(target_zap, target_node.global_position, 5.0, "the Sun Arch", "place the letter %s in the Sun Arch" % carrying_label(), "place the letter %s" % carrying_label())
		if carrying.is_empty():
			# 560 (D34): the chest's own 5.0 m "Bring a lost piece" pill must
			# not hide a shell that is already in reach. A visible, un-placed
			# shell within its 4.6 m reach wins over the chest pill; with no
			# shell in reach (placed, carried or far away) the chest pill is
			# back. The ranges are unchanged.
			if kind == "treasure":
				var reach_id := _nearby_item(at)
				if not reach_id.is_empty():
					return _item_prompt(reach_id)
			return "✦  Bring a lost piece to the %s" % definition.get("target", {}).get("label", "meeting place")
		# 529/530: the treasure chest target carries the `whisk` meta (since
		# alpha.7), so a click places the shell with the Leafwhisk out or stowed.
		# One wording serves both states and names the click and the chest.
		# 571 (L1): Click only when the named click would land.
		if kind == "treasure":
			var chest_label: String = definition.get("target", {}).get("label", "chest")
			return _click_pill(target_zap, target_node.global_position, 5.0, "the %s" % chest_label, "place the %s at the %s" % [carrying_label(), chest_label], "place the %s" % carrying_label())
		return "✦  Place the %s" % carrying_label()
	var reach_id := _nearby_item(at)
	if not reach_id.is_empty():
		return _item_prompt(reach_id)
	return ""


## 560 (D34): the first visible, un-placed item within the 4.6 m item reach,
## or "". The 4.6 m item reach is unchanged.
func _nearby_item(at: Vector3) -> String:
	for id: String in item_nodes:
		var node: Node3D = item_nodes[id]
		if is_instance_valid(node) and node.visible and at.distance_to(node.global_position) < 4.6:
			return id
	return ""


## 571 (L1/L4): the pill for a named click. `Click  <click_action>` with the
## named target set only when `explorer.named_click_block` says the click would
## land; otherwise the target stays null and the pill names the reason (too far,
## blocked, or turned away) before the same click. 574 (A2): a gone target (not
## valid, not in the tree, or on layer 0 so the ray cannot see it) gives no pill
## at all, since a click on it would do nothing. With no explorer (a bare quest
## harness) it keeps the old Click pill.
func _click_pill(target: ZapTarget, anchor: Vector3, range_m: float, what: String, click_action: String, turn_action: String) -> String:
	var block := ""
	if explorer != null:
		block = explorer.named_click_block(target, anchor, range_m)
	if block.is_empty():
		prompt_target = target
		prompt_anchor = anchor
		prompt_range = range_m
		return "Click  %s" % click_action
	if block == "gone":
		prompt_target = null
		prompt_anchor = anchor
		prompt_range = range_m
		return ""
	return turn_pill(block, what, turn_action)


## 571 (L4): the words for a named click that would not land right now. The
## back-turned case keeps the 568 wording exactly (`↻  Turn to the <target>  •
## then Click: <action>`); a target out of reach or behind something solid says
## so in plain words.
static func turn_pill(block: String, what: String, action: String) -> String:
	match block:
		"far":
			return "↻  Move closer to %s  •  then Click: %s" % [what, action]
		"blocked":
			return "↻  Find a clear view of %s  •  then Click: %s" % [what, action]
	return "↻  Turn to %s  •  then Click: %s" % [what, action]


## 560 (D34): the pill for one item in reach. It is the same code and the same
## words the item loop always used, now shared with the treasure branch above.
func _item_prompt(id: String) -> String:
	var node: Node3D = item_nodes[id]
	if kind == "pattern":
		var next_id := QuestRules.next_sequence(definition, sequence_index)
		return "Step on the %s stone next" % item_specs[next_id].label
	if kind == "wheel":
		return "✦  Pick up paddle %s" % carrying_label(id)
	if kind == "story":
		if explorer != null and explorer.using_whisk:
			return "Q  Stow the Leafwhisk  •  then Click: pick up the %s page" % carrying_label(id)
		# 571 (L1): Click only when the named click would land.
		return _click_pill(_item_target(id), node.global_position, 4.6, "the %s page" % carrying_label(id), "pick up the %s page" % carrying_label(id), "pick up the %s page" % carrying_label(id))
	if authored_rescues and kind == "letters":
		return _authored_rescue_prompt(id)
	if item_specs[id].get("whisk", false) and (explorer == null or not explorer.using_whisk):
		if kind == "letters":
			return "Q  Leafwhisk  •  tickle the sleepy letter free"
		return "Q  Leafwhisk  •  swirl the buried shell free"
	if kind == "treasure":
		return "✦  Uncover the shell"
	return "✦  Rescue the %s" % carrying_label(id)


## 523: the Grove rescue prompt at a sleeping Letterling. It names the letter
## and the key, button or move that frees it; the HUD maps the words to the
## pad and to touch. Later letters wait their turn for the ordered word SUN.
func _authored_rescue_prompt(id: String) -> String:
	var label := carrying_label(id)
	if definition.get("ordered", false):
		var next_id := next_letter_id()
		if not next_id.is_empty() and id != next_id:
			# 526: when the next letter is already in hand, say what is missing:
			# the letter goes into the Sun Arch before this one can be freed.
			if carrying == next_id:
				return "✦  Place the letter %s in the Sun Arch first" % carrying_label(next_id)
			return "✦  Find the letter %s first" % carrying_label(next_id)
	match id:
		"grove-letter-u":
			return "↓  Step on the wooden lever: free the letter U"
		"grove-letter-n":
			return "↑  Hop onto the spring cap: free the letter N"
	if item_specs[id].get("whisk", false):
		if explorer != null and explorer.using_whisk:
			# 571 (L1): Click only when the named click would land.
			var whisk_anchor: Vector3 = Vector3.ZERO
			if item_nodes.has(id) and is_instance_valid(item_nodes[id]):
				whisk_anchor = (item_nodes[id] as Node3D).global_position
			return _click_pill(_item_target(id), whisk_anchor, 4.6, "the letter %s" % label, "zap the letter %s free" % label, "zap the letter %s free" % label)
		return "Q  Leafwhisk  •  then Click: free the letter %s" % label
	return "✦  Rescue the letter %s" % label


## 523: the next letter the ordered word still needs ("" when all are placed).
func next_letter_id() -> String:
	for spec in definition.get("items", []):
		var item_id := str(spec.get("id", ""))
		if not placed.has(item_id):
			return item_id
	return ""


func navigation_target(at: Vector3) -> Vector3:
	if carrying.is_empty():
		if kind == "pattern" and not complete:
			var next_id := QuestRules.next_sequence(definition, sequence_index)
			if item_nodes.has(next_id):
				return item_nodes[next_id].global_position
		if kind == "story" and not complete:
			var next_id := QuestRules.next_story_page(definition, placed)
			if item_nodes.has(next_id):
				return item_nodes[next_id].global_position
		if kind == "wheel" and not complete:
			for item: Dictionary in definition.items:
				if QuestRules.accepts(definition, item, placed):
					return _ground_point(item.at)
		return QuestRules.next_item(definition, placed, activated, at)
	if is_instance_valid(target_node):
		return target_node.global_position
	return at


func objective_text() -> String:
	if complete:
		return "The island quest is complete"
	if not carrying.is_empty():
		return "Carry the %s to the %s" % [carrying_label(), definition.get("target", {}).get("label", "meeting place")]
	match kind:
		"letters":
			return "Rescue the lost letters  •  %d / %d" % [placed.size(), item_specs.size()]
		"wheel":
			return "Find paddle %d  •  %d / %d fitted" % [placed.size() + 1, placed.size(), item_specs.size()]
		"pattern":
			var next_id := QuestRules.next_sequence(definition, sequence_index)
			return "Step on %s  •  %d / %d" % [item_specs[next_id].label, sequence_index, item_specs.size()]
		"story":
			return "Find the %s page  •  %d / %d" % [carrying_label(QuestRules.next_story_page(definition, placed)), placed.size(), item_specs.size()]
		"treasure":
			return "Find the tidewreck shells  •  %d / %d" % [placed.size(), item_specs.size()]
	return "Explore the island"


func carrying_label(id := "") -> String:
	var key := id if not id.is_empty() else carrying
	if item_specs.has(key):
		return str(item_specs[key].get("label", "piece"))
	return "piece"


func _build_target() -> void:
	var spec: Dictionary = definition.get("target", {})
	if spec.is_empty() or not spec.has("at"):
		return
	target_node = Node3D.new()
	target_node.name = "QuestTarget"
	add_child(target_node)
	target_node.position = _ground_point(spec.at)
	match kind:
		"letters":
			_word_arch()
		"wheel":
			_wheel_stand()
		"story":
			_story_stage()
		"treasure":
			_treasure_chest()
		"pattern":
			_pattern_board()
	if kind != "pattern":
		target_zap = ZapTarget.new(Vector3(2.2, 2.2, 1.3))
		target_zap.position = Vector3(0, 1.15, 0)
		# 534: the chest and the counting wheel take a Leafwhisk click as well as
		# a stowed click (explorer.gd zaps a target on a whisk swing only when
		# it carries the `whisk` meta).
		if kind == "treasure" or kind == "wheel":
			target_zap.set_meta("whisk", true)
		target_node.add_child(target_zap)
		target_zap.zapped.connect(_on_target_zapped)


func _word_arch() -> void:
	var wood := Scenery.material(Color("#8a5b3c"))
	var cream := Scenery.material(Color("#fff1cf"))
	var gold := Scenery.material(Color("#ffd36e"), 0.35)
	for side in [-1.0, 1.0]:
		Scenery.box(target_node, Vector3(0.30, 2.65, 0.30), Vector3(1.35 * side, 1.32, 0), wood)
		Scenery.orb(target_node, 0.18, Vector3(1.35 * side, 2.72, 0), gold)
	Scenery.box(target_node, Vector3(3.05, 0.28, 0.32), Vector3(0, 2.54, 0), wood)
	# 464: the cream sign board's top face sat on the beam's bottom face at
	# 0.00 mm (1,019.99 cm2). It now reaches 5 mm up into the beam.
	Scenery.box(target_node, Vector3(2.55, 0.20, 0.12), Vector3(0, 2.305, 0.18), cream)
	for i in definition.items.size():
		var socket := Node3D.new()
		socket.name = "Socket%d" % i
		target_node.add_child(socket)
		socket.position = Vector3(-0.78 + i * 0.78, 1.58, 0.12)
		var ring := Scenery.ring(socket, 0.32, 0.045, Vector3.ZERO, gold)
		ring.rotation.x = PI * 0.5
		var face := Scenery.picture(socket, catalog.glyph(0), 0.34, Vector3(0, 0, 0.04), false)
		face.visible = false
		socket.set_meta("ring", ring)
		socket.set_meta("face", face)
		socket_nodes.append(socket)
	RenderStyle.blob_shadow(target_node, 1.7, 0.22)


func _spray_water() -> void:
	if not is_instance_valid(target_node):
		return
	var spray := CPUParticles3D.new()
	spray.name = "WheelSpray"
	spray.amount = 26
	spray.lifetime = 1.1
	spray.one_shot = true
	spray.explosiveness = 0.85
	spray.local_coords = false
	spray.direction = Vector3(0.35, 1.0, 0.0)
	spray.spread = 26.0
	spray.initial_velocity_min = 1.6
	spray.initial_velocity_max = 3.2
	spray.gravity = Vector3(0, -6.5, 0)
	spray.scale_amount_min = 0.4
	spray.scale_amount_max = 1.1
	spray.color = Color("#cdeeff")
	var drop := SphereMesh.new()
	drop.radius = 0.05
	drop.height = 0.10
	drop.radial_segments = 5
	drop.rings = 3
	drop.material = Scenery.material(Color("#d8f4ff"), 0.3)
	spray.mesh = drop
	target_node.add_child(spray)
	spray.position = Vector3(0.6, 1.9, 0.2)
	spray.emitting = true
	spray.finished.connect(spray.queue_free)


func _refresh_sockets() -> void:
	for i in socket_nodes.size():
		var socket: Node3D = socket_nodes[i]
		var ring := socket.get_meta("ring") as MeshInstance3D
		var face := socket.get_meta("face") as Sprite3D
		if not is_instance_valid(ring) or not is_instance_valid(face):
			continue
		ring.scale = Vector3.ONE
		if i < placed.size():
			face.texture = catalog.glyph(int(definition.items[i].get("glyph", 0)))
			face.visible = true
			ring.material_override = Scenery.material(Color("#8fffb0"), 0.5)
		else:
			face.visible = false
			var waiting := i == placed.size()
			ring.material_override = Scenery.material(Color("#ffd36e") if waiting else Color("#b3a98f"), 0.2)


func _reveal_word() -> void:
	if not is_instance_valid(target_node) or is_instance_valid(banner):
		return
	banner = Node3D.new()
	banner.name = "WordBanner"
	target_node.add_child(banner)
	banner.position = Vector3(0, 3.10, 0.02)
	Scenery.box(banner, Vector3(2.44, 0.60, 0.09), Vector3(0, 0, -0.02), Scenery.material(Color("#8a5b3c")))
	Scenery.box(banner, Vector3(2.30, 0.48, 0.10), Vector3.ZERO, Scenery.material(Color("#fff1cf")))
	for i in definition.items.size():
		Scenery.picture(banner, catalog.glyph(int(definition.items[i].get("glyph", 0))), 0.32, Vector3(-0.66 + i * 0.66, 0, 0.07), false)
	banner.scale = Vector3(0.18, 0.18, 0.18)


func _show_carried(id: String) -> void:
	if is_instance_valid(carried_icon):
		carried_icon.queue_free()
	carried_icon = null
	if id.is_empty() or explorer == null or not is_instance_valid(explorer.camera):
		return
	var texture := _item_picture(item_specs[id])
	if texture == null:
		return
	carried_icon = Scenery.picture(explorer.camera, texture, 0.22, Vector3(0.46, -0.33, -0.86), false)
	carried_icon.no_depth_test = true
	carried_icon.render_priority = 2


func _wheel_stand() -> void:
	wheel = CountingWheel.new()
	wheel.name = "CountingWheel"
	target_node.add_child(wheel)
	wheel.build(catalog, definition.items)


func _story_stage() -> void:
	var wood := Scenery.material(Color("#81525a"))
	var brass := Scenery.material(Color("#ebba76"), 0.2)
	for x in [-1.20, 1.20]:
		Scenery.column(target_node, 0.13, 1.70, Vector3(x, 0.85, -0.10), wood, 8)
		Scenery.orb(target_node, 0.13, Vector3(x, 1.78, -0.10), brass)
	Scenery.box(target_node, Vector3(2.94, 1.04, 0.20), Vector3(0, 1.29, -0.18), wood)
	for i in definition.items.size():
		var x := float(i - 1) * 0.83
		story_slots.append(Scenery.box(target_node, Vector3(0.70, 0.74, 0.06), Vector3(x, 1.31, -0.037), story_waiting))
		Scenery.picture(target_node, _item_picture(definition.items[i]), 0.57, Vector3(x, 1.31, 0.009), false)
		for dot in i + 1:
			Scenery.orb(target_node, 0.034, Vector3(x + (dot - i * 0.5) * 0.12, 0.83, -0.015), brass)
	Scenery.box(target_node, Vector3(2.95, 0.12, 0.28), Vector3(0, 0.77, -0.13), brass)
	RenderStyle.blob_shadow(target_node, 1.5, 0.20)


func _refresh_story_slots() -> void:
	if story_slots.is_empty():
		return
	var next_id := QuestRules.next_story_page(definition, placed)
	for i in story_slots.size():
		var id: String = definition.items[i].id
		var surface := story_waiting
		if placed.has(id):
			surface = story_filled
		elif id == next_id:
			surface = story_next
		story_slots[i].material_override = surface


func _item_picture(item: Dictionary) -> Texture2D:
	if item.has("symbol"):
		return load(item.symbol) as Texture2D
	var index := int(item.get("glyph", -1))
	return catalog.glyph(index) if index >= 0 else null


func _treasure_chest() -> void:
	var chest := _model("chest")
	if chest:
		chest.scale = Vector3.ONE * 1.8
		target_node.add_child(chest)
		chest_lid = chest.find_child("lid", true, false)
	var glow := Scenery.material(accent, 0.45)
	var ring := Scenery.ring(target_node, 1.0, 0.06, Vector3(0, 0.07, 0), glow)
	ring.rotation.x = PI * 0.5
	RenderStyle.blob_shadow(target_node, 1.2, 0.24)


func _pattern_board() -> void:
	var wood := Scenery.material(Color("#735159"))
	var brass := Scenery.material(Color("#edbc75"), 0.25)
	for side in [-1.0, 1.0]:
		Scenery.column(target_node, 0.15, 1.91, Vector3(0.96 * side, 0.96, 0), wood, 8)
		Scenery.orb(target_node, 0.13, Vector3(0.96 * side, 1.97, 0), brass)
	Scenery.box(target_node, Vector3(2.27, 0.94, 0.22), Vector3(0, 1.48, 0), wood)
	Scenery.box(target_node, Vector3(2.11, 0.11, 0.36), Vector3(0, 0.98, 0), brass)
	for i in definition.sequence.size():
		var x: float = (float(i) - (definition.sequence.size() - 1) * 0.5) * 0.64
		var item: Dictionary = item_specs[definition.sequence[i]]
		pattern_plates.append(Scenery.box(target_node, Vector3(0.53, 0.62, 0.056), Vector3(x, 1.47, 0.12), pattern_waiting))
		Scenery.picture(target_node, load(item.symbol), 0.47, Vector3(x, 1.47, 0.16), false)
		for dot in i + 1:
			Scenery.orb(target_node, 0.035, Vector3(x + (dot - i * 0.5) * 0.105, 1.02, 0.21), brass)
	var preview := ZapTarget.new(Vector3(2.3, 0.98, 0.55))
	preview.position = Vector3(0, 1.48, 0.08)
	preview.set_meta("whisk", true)
	target_node.add_child(preview)
	preview.zapped.connect(_play_pattern)
	_build_pattern_trail()
	_refresh_pattern_plates()
	RenderStyle.blob_shadow(target_node, 1.2, 0.20)


func _build_pattern_trail() -> void:
	pattern_trail = Node3D.new()
	pattern_trail.name = "SingingTrail"
	add_child(pattern_trail)
	var stone := Scenery.material(Color("#b6a6b5"))
	var light := Scenery.material(Color("#a1ecd2"), 0.42)
	for i in 11:
		var x := 3.5 + sin(float(i) * 0.48) * 1.06
		var at := _ground_point([x, 0.075, 17.0 - float(i) * 0.99])
		var slab := Scenery.column(pattern_trail, 0.49, 0.12, at, stone, 6)
		slab.scale.z = 0.82
		if i % 3 == 0:
			Scenery.orb(pattern_trail, 0.11, at + Vector3(0.71, 0.14, 0), light)
	pattern_trail.hide()


func _play_pattern() -> void:
	if pattern_preview >= 0.0:
		return
	pattern_preview = 0.0
	pattern_shown_step = 0
	cue.emit("trail-motif")
	_refresh_pattern_plates()


func _tick_pattern(delta: float) -> void:
	if pattern_preview < 0.0:
		return
	pattern_preview += delta
	var index := floori(pattern_preview / PATTERN_BEAT)
	if index == pattern_shown_step:
		return
	if index >= pattern_plates.size():
		pattern_preview = -1.0
		pattern_shown_step = -1
	else:
		pattern_shown_step = index
	_refresh_pattern_plates()


func _refresh_pattern_plates() -> void:
	for i in pattern_plates.size():
		var surface := pattern_waiting
		if pattern_shown_step >= 0:
			if i == pattern_shown_step:
				surface = pattern_next
		elif i < sequence_index:
			surface = pattern_lit
		elif i == sequence_index:
			surface = pattern_next
		pattern_plates[i].material_override = surface


func _build_item(item: Dictionary) -> void:
	var node := Node3D.new()
	node.name = str(item.id)
	add_child(node)
	# `lift` is a per-item placement correction in metres: the shell models are
	# authored with their base below the origin, so a shell sits this much into
	# the sand unless it is lifted. The sweep's ground rays measured the amount.
	node.position = _ground_point(item.at) + Vector3.UP * float(item.get("lift", 0.0))
	node.set_meta("base_y", node.position.y)
	var model := _model(kind)
	if kind == "treasure":
		_shell_nook(node)
	if model:
		node.add_child(model)
		if kind == "letters":
			model.scale = Vector3.ONE * 0.82
		elif kind == "pattern":
			model.scale = Vector3.ONE * 0.92
	var texture := _item_picture(item)
	if kind == "story" and texture != null:
		# 526: the picture is mounted on a cream card with a dark plum rim so
		# it reads as a card face from 5-10 m.
		texture = _story_card_texture(texture)
	if texture != null:
		var glyph_at := Vector3(0, 0.58, 0.48)
		var glyph_width := 0.42
		if kind == "wheel":
			glyph_at = Vector3(0, 0.52, 0.16)
		elif kind == "story":
			# 526: a standing card face above the page, sized to read from 8 m.
			glyph_at = Vector3(0, 1.05, 0.06)
			glyph_width = 1.12
		elif kind == "treasure":
			glyph_at = Vector3(0, 0.60, 0.38)
		var glyph := Scenery.picture(node, texture, glyph_width, glyph_at, true)
		# 515: the in-world item glyph depth-tests like the prop it sits on.
		glyph.no_depth_test = false
	var glow := Scenery.material(accent, 0.5)
	var ring := Scenery.ring(node, 0.62, 0.055, Vector3(0, 0.06, 0), glow)
	ring.rotation.x = PI * 0.5
	if kind == "story":
		_build_story_cue(node)
	if item.get("rescue", false) and not authored_rescues:
		for i in 2:
			var cage := Scenery.ring(node, 0.70, 0.045, Vector3(0, 0.35 + i * 0.42, 0), glow)
			cage.rotation.x = PI * 0.5
	var zap := ZapTarget.new(Vector3(1.5, 2.0, 1.5))
	zap.position = Vector3(0, 0.9, 0)
	if item.get("whisk", false) or kind == "wheel":
		# 534: a paddle picks up on a Leafwhisk click too (it has no `whisk`
		# key in quests.json, which is the blaster-rescue flag for letters and
		# shells, so the prompt stays `✦  Pick up paddle %s`).
		zap.set_meta("whisk", true)
	node.add_child(zap)
	zap.zapped.connect(_on_item_zapped.bind(str(item.id)))
	item_nodes[item.id] = node


## 526: a story page's card face, composed once into one texture: a cream
## square with a dark plum rim and the page's own picture centred on it. The
## bare pale picture read as a blank square against the Glade's pale sky.
func _story_card_texture(src: Texture2D) -> Texture2D:
	var art := src.get_image()
	if art == null:
		return src
	if art.is_compressed():
		art.decompress()
	art.convert(Image.FORMAT_RGBA8)
	var side := 192
	var card := Image.create(side, side, false, Image.FORMAT_RGBA8)
	card.fill(Color(0, 0, 0, 0))
	card.fill_rect(Rect2i(6, 6, side - 12, side - 12), Color("#3a2438"))
	card.fill_rect(Rect2i(16, 16, side - 32, side - 32), Color("#fff1d0"))
	var inset := 28
	var fitted := art.duplicate() as Image
	fitted.resize(side - inset * 2, side - inset * 2, Image.INTERPOLATE_BILINEAR)
	card.blend_rect(fitted, Rect2i(0, 0, fitted.get_width(), fitted.get_height()), Vector2i(inset, inset))
	return ImageTexture.create_from_image(card)


## 526: the Storysong Glade page cue, the same model the Grove letters carry:
## a dark-tinted ring on the ground and a three-orb wisp above the page. All of
## it is a child of the page node, so taking the page hides the cue with it, and
## every material depth-tests like any other prop.
func _build_story_cue(node: Node3D) -> void:
	var cue_ring := Scenery.ring(node, 0.98, 0.07, Vector3(0, 0.07, 0), Scenery.material(accent.darkened(0.38), 0.9))
	cue_ring.rotation.x = PI * 0.5
	cue_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var wisp := Node3D.new()
	wisp.name = "PageWisp"
	node.add_child(wisp)
	# The wisp floats above the card (top of the card face is at 1.61 m) so the
	# orbs never cover the picture.
	var orbs: Array = [
		Scenery.orb(wisp, 0.14, Vector3(0, 1.98, 0), Scenery.material(accent.darkened(0.50), 0.8)),
		Scenery.orb(wisp, 0.28, Vector3(0, 2.34, 0), Scenery.material(accent.darkened(0.40), 1.0)),
		Scenery.orb(wisp, 0.12, Vector3(0, 2.68, 0), Scenery.material(accent.darkened(0.46), 0.9)),
	]
	for orb: MeshInstance3D in orbs:
		orb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var surface := orb.material_override as StandardMaterial3D
		if surface != null:
			surface.no_depth_test = false
	node.set_meta("cue_wisp", wisp)


func _shell_nook(node: Node3D) -> void:
	var sand := Scenery.material(Color("#dbb891"))
	var rock := Scenery.material(Color("#87a5ad"))
	var hummock := Scenery.orb(node, 0.86, Vector3(0, -0.015, 0), sand)
	hummock.scale = Vector3(1.0, 0.23, 0.81)
	for i in 5:
		var angle := 0.74 * i - 1.48
		var stone := Scenery.orb(node, 0.10 + i * 0.012, Vector3(sin(angle) * 0.77, 0.06, cos(angle) * 0.66), rock)
		stone.scale.y = 0.54


func _build_pad(item: Dictionary) -> void:
	var node := Node3D.new()
	node.name = str(item.id)
	add_child(node)
	node.position = _ground_point(item.at)
	var tint := Color(str(item.get("tint", "#c6afd9")))
	Scenery.column(node, 1.01, 0.15, Vector3(0, 0.065, 0), Scenery.material(Color("#696079")), 9)
	Scenery.column(node, 0.83, 0.12, Vector3(0, 0.17, 0), Scenery.material(tint), 9)
	Scenery.column(node, 0.12, 1.0, Vector3(0, 0.52, -0.48), Scenery.material(Color("#735159")), 7)
	var badge := Scenery.column(node, 0.31, 0.12, Vector3(0, 1.02, -0.30), Scenery.material(Color("#564e75")), 10)
	badge.rotation.x = PI * 0.5
	var glyph := Scenery.picture(node, load(item.symbol), 0.49, Vector3(0, 1.02, -0.19), true)
	# 515: the pad badge glyph depth-tests like the badge disc behind it.
	glyph.no_depth_test = false
	var area := Area3D.new()
	area.collision_layer = 0
	area.collision_mask = 1
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 1.35
	cylinder.height = 2.0
	shape.shape = cylinder
	shape.position.y = 0.9
	area.add_child(shape)
	node.add_child(area)
	area.body_entered.connect(_on_pad_entered.bind(str(item.id)))
	var glow := Scenery.material(tint, 0.55)
	var ring := Scenery.ring(node, 0.85, 0.06, Vector3(0, 0.24, 0), glow)
	ring.rotation.x = PI * 0.5
	if island_id == "peaks":
		# 594 (item 12): an ink outline and warm lip so the pale remembering
		# stone stands off the pink/brown ground.
		RenderStyle.contrast_ink(node, Vector3.ZERO, 0.90, 0.12, 0.245, 0.955, 0.028, 0.158)
	item_nodes[item.id] = node
	if activated.has(item.id):
		_set_pad_active(node, true)


func _show_placed(item: Dictionary) -> void:
	# Letters and pages already have picture slots. Only the mechanical pieces
	# need an additional mesh when placed.
	if kind not in ["wheel", "treasure"] or not is_instance_valid(target_node):
		return
	var model := _model(kind)
	if model == null:
		return
	match kind:
		"wheel":
			wheel.fit_paddle(int(item.order) - 1, model)
		"treasure":
			var index := _item_index(str(item.id))
			model.position = Vector3(-0.73 + index * 0.73, 0.24, 0.65)
			model.scale = Vector3.ONE * 0.55
			target_node.add_child(model)


func _item_index(id: String) -> int:
	for i in definition.get("items", []).size():
		if definition.items[i].id == id:
			return i
	return 0


func _on_item_zapped(id: String) -> void:
	_take_item(id, false)


func take_letter_after_rescue(id: String) -> void:
	if authored_rescues and item_specs.has(id) and not placed.has(id):
		_take_item(id, true)


func _take_item(id: String, physical_rescue: bool) -> void:
	if complete or carrying == id:
		return
	if not carrying.is_empty():
		narrated.emit(definition.get("hint", catalog.lines.retry))
		honey_line.emit(catalog.lines.retry)
		return
	if not physical_rescue and item_specs[id].get("whisk", false) and (explorer == null or not explorer.using_whisk):
		var hint: Array = definition.get("whisk_hint", definition.get("carry", catalog.lines.whisk))
		narrated.emit(hint)
		honey_line.emit(hint)
		return
	carrying = id
	_set_item_shown(id, false)
	_show_carried(id)
	cue.emit("rescue" if kind == "letters" else "coin")
	var line_key := "carry" if kind in ["wheel", "story"] else "step"
	narrated.emit(definition.get(line_key, catalog.lines.praise))
	honey_line.emit(catalog.lines.praise)
	changed.emit()


func _on_pad_entered(body: Node3D, id: String) -> void:
	# The island ground is also a physics body; only the explorer may stand on a pad.
	if complete or activated.has(id) or not (body is Explorer):
		return
	if QuestRules.sequence_accepts(definition, id, sequence_index):
		activated[id] = true
		sequence_index += 1
		save.quest_items[id] = true
		save.write()
		_set_pad_active(item_nodes[id], true)
		_refresh_pattern_plates()
		cue.emit(item_specs[id].chime)
		if sequence_index < pattern_plates.size():
			narrated.emit(definition.get("step", catalog.lines.praise))
		honey_line.emit(catalog.lines.praise)
		if QuestRules.complete(definition, placed, activated):
			_finish(false)
		changed.emit()
	else:
		# 594 (item 10): a wrong stone replays the song phrase on the board and
		# answers with the hint that points at the glowing picture, instead of
		# a bare "Almost! Try once more." with no clue which stone or order.
		if kind == "pattern" and pattern_preview < 0.0:
			_play_pattern()
		var hint: Array = definition.get("hint", catalog.lines.retry)
		narrated.emit(hint)
		fumbled.emit()


func _on_target_zapped() -> void:
	if complete:
		return
	if carrying.is_empty():
		narrated.emit(definition.get("hint", catalog.lines.retry))
		honey_line.emit(catalog.lines.retry)
		return
	var item: Dictionary = item_specs[carrying]
	if not QuestRules.accepts(definition, item, placed):
		_set_item_shown(carrying, true)
		carrying = ""
		_show_carried("")
		socket_flash = 0.7
		if is_instance_valid(wheel):
			jam = 0.9
			wheel.show_progress(placed.size(), true)
		narrated.emit(definition.get("hint", catalog.lines.retry))
		honey_line.emit(catalog.lines.retry)
		fumbled.emit()
		changed.emit()
		return
	var id := carrying
	carrying = ""
	_show_carried("")
	placed[id] = true
	save.quest_items[id] = true
	save.write()
	_show_placed(item)
	if is_instance_valid(wheel):
		jam = 0.0
		wheel.show_progress(placed.size())
	_set_item_shown(id, false)
	_refresh_sockets()
	_refresh_story_slots()
	cue.emit("place")
	if kind == "letters" or placed.size() < item_specs.size():
		narrated.emit(definition.get("step", catalog.lines.praise))
	honey_line.emit(catalog.lines.praise)
	if QuestRules.complete(definition, placed, activated):
		_finish(false)
	changed.emit()


func _finish(restored: bool) -> void:
	if complete and not restored:
		return
	complete = true
	if kind == "letters":
		_refresh_sockets()
		_reveal_word()
	elif kind == "story":
		# Clear the view of the main stage while keeping the finished board nearby.
		target_node.position.x -= 4.15
		target_zap.collision_layer = 0
	elif kind == "pattern":
		pattern_trail.show()
	elif kind == "wheel":
		# 538: the finished wheel leaves the clickable layer (D25) so the aim ray
		# passes through it to whatever is behind.
		target_zap.collision_layer = 0
		if not restored and (explorer == null or not explorer.reduced_motion):
			_spray_water()
	if not save.quests.has(quest_id):
		save.quests[quest_id] = true
		save.write()
	if restored:
		return
	if kind == "pattern":
		pattern_preview = -1.0
		pattern_shown_step = -1
		_refresh_pattern_plates()
		var pause_for_last_note := create_tween()
		pause_for_last_note.tween_interval(PATTERN_BEAT)
		pause_for_last_note.tween_callback(_play_pattern)
	else:
		cue.emit("win")
	var line: Array = definition.get("done", catalog.lines.praise)
	if kind == "pattern" and save.stars.has(island_id):
		line = catalog.lines.praise
	narrated.emit(line)
	completed.emit(self)


var authored_rescues := false
func item_index(id: String) -> int:
	return _item_index(id)


func reveal_item(id: String) -> void:
	_set_item_shown(id, true)
	var node: Node3D = item_nodes.get(id)
	if not is_instance_valid(node):
		return
	var ring := Scenery.ring(node, 0.95, 0.06, Vector3(0, 0.05, 0), Scenery.material(accent, 0.9))
	ring.rotation.x = PI * 0.5
	var tween := create_tween()
	tween.tween_property(ring, "scale", Vector3(0.1, 0.1, 0.1), 1.1)
	tween.tween_callback(ring.queue_free)


func item_spec(id: String) -> Dictionary:
	return item_specs.get(id, {})


func _set_item_shown(id: String, shown: bool) -> void:
	var node: Node3D = item_nodes.get(id)
	if not is_instance_valid(node):
		return
	node.visible = shown
	for child in node.get_children():
		if child is ZapTarget:
			child.collision_layer = 2 if shown else 0


func _set_pad_active(node: Node3D, active: bool) -> void:
	var ring := node.get_node_or_null("ActiveRing")
	if ring:
		ring.visible = active
		return
	var glow := Scenery.material(Color("#8fffe6"), 0.8)
	var active_ring := Scenery.ring(node, 0.98, 0.06, Vector3(0, 0.245, 0), glow)
	active_ring.name = "ActiveRing"
	active_ring.rotation.x = PI * 0.5
	active_ring.visible = active


func _model(model_kind: String) -> Node3D:
	var path: String = MODELS.get(model_kind, "")
	if path.is_empty() or not ResourceLoader.exists(path):
		return null
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	return scene.instantiate() as Node3D


func _ground_point(items: Array) -> Vector3:
	var x := float(items[0])
	var z := float(items[2])
	var y := 0.0
	if get_parent() != null and get_parent().has_method("_ground_at"):
		y = float(get_parent().call("_ground_at", x, z))
	return Vector3(x, y + float(items[1]), z)
