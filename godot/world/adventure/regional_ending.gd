extends Node3D
## The story's last choice or the Cove's beacon action. Saves the outcome
## through the existing gate keys and restores the scene without replaying it.

signal finished

const AMBIENCE_RADIUS := 11.0

var quest: IslandQuest
var spec: Dictionary
var choices: Array[Dictionary] = []
var selected := ""
var actor: Node3D
var friend: Node3D
var shade: Node3D
var hat: Node3D
var shore_lights: Node3D
var chest_lens: Node3D
var elapsed := -1.0
var terrain: Callable


func setup(region_quest: IslandQuest, ground: Callable, landmark: Node3D) -> void:
	quest = region_quest
	spec = quest.definition.finale
	terrain = ground
	position = _point(spec.guide_at)
	for choice: Dictionary in spec.choices:
		_build_control(choice)
		if selected.is_empty() and quest.complete and quest.save.gates.has(choice.id):
			selected = choice.id
	if quest.kind == "story":
		_build_cast(landmark)
	else:
		_build_shore_lights()
		chest_lens = Node3D.new()
		quest.target_node.add_child(chest_lens)
		chest_lens.position = Vector3(0, 1.05, 0.2)
		_lens(chest_lens)
	quest.changed.connect(_refresh)
	_refresh()


func pending() -> bool:
	return quest.complete and selected.is_empty()


func focuses_audio(at: Vector3) -> bool:
	# Nearby practice stations remain playable, but their automatic greetings
	# must not talk over the performance or the illuminated shore path.
	return at.distance_squared_to(global_position) < AMBIENCE_RADIUS * AMBIENCE_RADIUS


func prompt(at: Vector3) -> String:
	if not quest.complete:
		return ""
	for entry: Dictionary in choices:
		if entry.post.visible and at.distance_to(entry.post.global_position) < 2.4:
			return "✦  " + (str(entry.spec.label) if pending() else "Replay the story")
	return ""


func _point(coordinates: Array) -> Vector3:
	var point := AdventureContent.vec(coordinates)
	point.y += float(terrain.call(point.x, point.z))
	return point


func _build_control(choice: Dictionary) -> void:
	var post := Node3D.new()
	add_child(post)
	post.position = to_local(_point(choice.at))
	var trim := Scenery.material(Color("#f6c772"), 0.22)
	var wood := Scenery.material(Color("#754d58"))
	Scenery.column(post, 0.40, 0.13, Vector3.UP * 0.065, wood, 8)
	Scenery.column(post, 0.12, 1.28, Vector3.UP * 0.64, wood, 8)
	var disc := Scenery.column(post, 0.44, 0.15, Vector3.UP * 1.39, trim, 12)
	disc.rotation.x = PI * 0.5
	var face := Scenery.column(post, 0.36, 0.16, Vector3(0, 1.39, 0.045), wood, 12)
	face.rotation.x = PI * 0.5
	if quest.kind == "treasure":
		var holder := Node3D.new()
		post.add_child(holder)
		holder.position = Vector3(0, 1.39, 0.19)
		_lens(holder)
	else:
		Scenery.picture(post, load(choice.symbol), 0.63, Vector3(0, 1.39, 0.14), false)
	var label := Label3D.new()
	label.text = str(choice.label)
	label.font_size = 38
	label.pixel_size = 0.004
	label.outline_size = 11
	label.position = Vector3(0, 1.99, 0.08)
	label.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	post.add_child(label)
	var target := ZapTarget.new(Vector3(0.99, 1.03, 0.56))
	target.position = Vector3(0, 1.40, 0.08)
	post.add_child(target)
	target.set_meta("whisk", true)  # 534: a Leafwhisk click chooses too.
	target.zapped.connect(_choose.bind(choice))
	choices.append({"spec": choice, "post": post, "target": target, "label": label})


func _lens(holder: Node3D) -> void:
	var frame := Scenery.material(Color("#efb768"), 0.24)
	var glass := Scenery.material(Color("#bcefe1"), 0.34)
	var lens := Scenery.orb(holder, 0.26, Vector3.ZERO, glass)
	lens.scale.z = 0.34
	var rim := Scenery.ring(holder, 0.30, 0.045, Vector3.ZERO, frame)
	rim.rotation.x = PI * 0.5
	Scenery.orb(holder, 0.057, Vector3(-0.085, 0.091, 0.09), Scenery.material(Color("#fff0bf"), 0.42))


func _build_cast(stage: Node3D) -> void:
	var ginger := Scenery.material(Color("#ce865a"))
	var ear := Scenery.material(Color("#874f41"))
	var cream := Scenery.material(Color("#ffe1ac"))
	var dark := Scenery.material(Color("#422d39"))
	var straw := Scenery.material(Color("#ffc66c"))
	var pink := Scenery.material(Color("#d5696a"))
	actor = Node3D.new()
	stage.add_child(actor)
	actor.position = Vector3(-0.6, 0.62, 0.56)
	var body := Scenery.orb(actor, 0.36, Vector3(0, 0.39, -0.10), ginger)
	body.scale = Vector3(0.85, 0.88, 1.45)
	Scenery.orb(actor, 0.33, Vector3(0, 0.83, 0.18), ginger)
	Scenery.orb(actor, 0.17, Vector3(0, 0.72, 0.43), cream)
	Scenery.orb(actor, 0.07, Vector3(0, 0.77, 0.55), dark)
	for side in [-1.0, 1.0]:
		var x: float = side * 0.25
		var floppy := Scenery.orb(actor, 0.17, Vector3(x, 0.79, 0.17), ear)
		floppy.scale = Vector3(0.68, 1.51, 0.80)
		Scenery.orb(actor, 0.033, Vector3(x * 0.48, 0.87, 0.47), dark)
		for z in [-0.41, 0.11]:
			Scenery.column(actor, 0.087, 0.34, Vector3(x * 0.76, 0.20, z), cream, 8)
	hat = Node3D.new()
	actor.add_child(hat)
	hat.position = Vector3(0, 1.12, 0.16)
	hat.rotation.z = -0.12
	Scenery.column(hat, 0.40, 0.074, Vector3.ZERO, straw, 14)
	Scenery.column(hat, 0.25, 0.22, Vector3.UP * 0.11, straw, 12)
	Scenery.column(hat, 0.253, 0.060, Vector3.UP * 0.059, pink, 12)
	friend = Node3D.new()
	stage.add_child(friend)
	friend.position = Vector3(0.59, 1.02, 0.58)
	var lavender := Scenery.material(Color("#b7a0da"))
	Scenery.orb(friend, 0.30, Vector3.ZERO, lavender)
	for side in [-1.0, 1.0]:
		var x: float = side * 0.103
		Scenery.orb(friend, 0.035, Vector3(x, 0.055, 0.275), dark)
		Scenery.orb(friend, 0.09, Vector3(x * 1.6, -0.22, 0.14), lavender)
	shade = Node3D.new()
	stage.add_child(shade)
	shade.position = Vector3(0, 0.59, 0.33)
	Scenery.column(shade, 0.07, 1.77, Vector3(-1.30, 0.90, -0.17), ear, 8)
	var canopy := Scenery.orb(shade, 1.0, Vector3(0, 1.77, -0.19), lavender)
	canopy.scale = Vector3(1.43, 0.22, 0.71)
	for x in [-0.77, 0.0, 0.77]:
		Scenery.orb(shade, 0.086, Vector3(x, 1.65, 0.36), straw)


func _build_shore_lights() -> void:
	shore_lights = Node3D.new()
	add_child(shore_lights)
	var stone := Scenery.material(Color("#87949d"))
	var glow := Scenery.material(Color("#ffce7d"), 0.57)
	for i in 7:
		var z := 16.8 - i * 1.27
		var x := 4.1 + i * 0.34
		var at := to_local(_point([x, 0, z]))
		var slab := Scenery.column(shore_lights, 0.46, 0.10, at + Vector3.UP * 0.04, stone, 7)
		slab.scale.z = 0.85
		Scenery.orb(shore_lights, 0.13, at + Vector3(0.68, 0.22, 0), glow)


func _choose(choice: Dictionary) -> void:
	if not quest.complete or (not selected.is_empty() and selected != choice.id):
		return
	var new_ending := selected.is_empty()
	if new_ending:
		selected = choice.id
		quest.save.gates[selected] = true
		quest.save.write()
		_refresh()
	elapsed = 0.0
	if new_ending:
		quest.cue.emit("win")
	var line: Array = quest.catalog.lines.praise if quest.kind == "treasure" and quest.save.stars.has(quest.island_id) else choice.line
	quest.narrated.emit(line)
	if new_ending:
		finished.emit()


func _refresh() -> void:
	for entry: Dictionary in choices:
		var live: bool = quest.complete and (selected.is_empty() or (quest.kind == "story" and entry.spec.id == selected))
		entry.post.visible = live
		entry.target.collision_layer = 2 if live else 0
		if not selected.is_empty():
			entry.label.text = "Replay the story"
	if is_instance_valid(actor):
		actor.visible = not selected.is_empty()
		friend.visible = actor.visible
		hat.visible = selected == "words-ending-hat"
		shade.visible = selected == "words-ending-shade"
	if is_instance_valid(shore_lights):
		shore_lights.visible = not selected.is_empty()
		chest_lens.visible = pending()


func tick(delta: float, reduced_motion: bool) -> void:
	if not is_instance_valid(actor) or elapsed < 0.0:
		return
	elapsed += delta
	var bouncing := elapsed < 3.0 and not reduced_motion
	actor.position.y = 0.62 + (0.20 * absf(sin(elapsed * 5.0)) if bouncing else 0.0)
	friend.position.y = 1.02 + (0.13 * absf(sin(elapsed * 6.4)) if bouncing else 0.0)
	if not bouncing:
		elapsed = -1.0
