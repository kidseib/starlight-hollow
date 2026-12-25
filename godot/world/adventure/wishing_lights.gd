extends Node3D
## The Hollow celebration follows the Star Tree finale. Early first-wish
## visits retain their discoveries, lesson and return arch.

signal narrated(line: Array)
signal chime(key: String)
signal changed
signal celebrated
signal credits_requested

const LANTERN := preload("res://assets/models/wishing_lantern.glb")

var save: AdventureSave
var data: Dictionary
var ground: Callable
var welcome: Node3D
var wish: Node3D
var book: Node3D
var bells: Array[Dictionary] = []
var cast: Array[StorybookCreature] = []
var garland: Node3D
var path: Array[MeshInstance3D] = []
var constellations: Node3D
var lanterns: Array[Dictionary] = []
var celebration := -1.0
var page_post: ZapTarget
var pattern_seen := false
## 560 (D35): the hourglass hint must not land on a bell-stone card. It waits
## while the "Make the bells sing  n / 3" card is up and for BELL_HINT_HOLD
## seconds after any bell rang, then fires the first quiet time the child is
## near the hourglass (IslandHour keeps its own 5.4 m radius and one-shot
## latch).
const BELL_HINT_HOLD := 2.5
var bell_hint_hold := 0.0
## 445: trimmed court, batched static pieces.
var court: Node3D = null


func build(progress: AdventureSave, height_at: Callable) -> void:
	save = progress
	# 568 (O5): the hourglass hold survives a rebuild of the Hollow (travel away
	# and back within the hold). The wall-clock end lives on the save, so a
	# rebuilt Hollow picks up what is left of it.
	# 571 (L6): a finished hold is cleared from the save object at once, so no
	# stale wall-clock end sits on it (it is never written to a save file).
	var now := Time.get_ticks_msec()
	var until := save.bell_hint_hold_until_msec
	if until > 0 and until <= now:
		save.bell_hint_hold_until_msec = 0
	bell_hint_hold = maxf(bell_hint_hold, maxf(0.0, float(until - now) / 1000.0))
	data = progress.content.finale
	ground = height_at
	welcome = _lantern(data.welcome.at, 1.05, Color("#ffcd8b"), _light_welcome)
	wish = _lantern(data.wish.at, 1.34, Color("#ffe9a8"), _send_wish)
	for spec: Dictionary in data.bells:
		_bell(spec)
	_build_cast()
	_build_court()
	_build_book()
	_refresh()
	pattern_seen = _pattern_ready()


func _point(at: Array) -> Vector3:
	var point := AdventureContent.vec(at)
	point.y += float(ground.call(point.x, point.z))
	return point


func _lit(id: String) -> bool:
	return save.ended and save.gates.has(id)


func _bell_count() -> int:
	var result := 0
	for spec: Dictionary in data.bells:
		if _lit(spec.id):
			result += 1
	return result


func objective() -> String:
	if not save.ended:
		return "Explore by moonlight"
	if save.wishing_lights_complete():
		return "Play the bells or explore the Hollow"
	if not _lit(data.welcome.id):
		return data.welcome.prompt
	if _bell_count() < bells.size():
		return "Make the bells sing   %d / %d" % [_bell_count(), bells.size()]
	if not _pattern_ready():
		return "Wake the lantern pattern in the west clearing"
	return data.wish.prompt


func prompt(at: Vector3) -> String:
	if not save.ended:
		return ""
	if save.wishing_lights_complete():
		return "✦  Read the celebration book" if at.distance_to(book.global_position) < 3.7 else ""
	if not _lit(data.welcome.id) and at.distance_to(welcome.global_position) < 4.5:
		return "✦  " + data.welcome.prompt
	if _bell_count() == bells.size() and not _pattern_ready() and at.distance_to(wish.global_position) < 5.0:
		return "✦  The wish is waiting for the lantern pattern"
	if _bell_count() == bells.size() and _pattern_ready() and at.distance_to(wish.global_position) < 5.0:
		return "✦  " + data.wish.prompt
	for entry: Dictionary in bells:
		if _lit(data.welcome.id) and not _lit(entry.spec.id) and at.distance_to(entry.node.global_position) < 2.5:
			return "Step on the bell stone"
	return ""


func guide(from: Vector3) -> Dictionary:
	if not save.ended:
		return {}
	if not _lit(data.welcome.id):
		return {"at": welcome.global_position, "line": data.lines.arrival}
	if _bell_count() < bells.size():
		var best := INF
		var next := Vector3.ZERO
		for entry: Dictionary in bells:
			var at: Vector3 = entry.node.global_position
			var gap := from.distance_squared_to(at)
			if not _lit(entry.spec.id) and gap < best:
				best = gap
				next = at
		return {"at": next, "line": data.lines.music}
	if not _pattern_ready():
		return {"at": _pattern_point(), "line": ["hollow-prompt-lanterns", "The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order."]}
	if not save.wishing_lights_complete():
		return {"at": wish.global_position, "line": data.lines.wish}
	return {"at": book.global_position, "line": data.lines.home}


func _lantern(at: Array, size: float, color: Color, action := Callable()) -> Node3D:
	var stand := Node3D.new()
	add_child(stand)
	stand.position = _point(at)
	var model := LANTERN.instantiate() as Node3D
	stand.add_child(model)
	model.scale = Vector3.ONE * size
	var paper := model.find_child("Paper", true, false) as MeshInstance3D
	var awake := Scenery.material(color, 0.62)
	var asleep := Scenery.material(color.darkened(0.61), 0.0)
	var target: ZapTarget
	if action.is_valid():
		target = ZapTarget.new(Vector3(1.25, 1.65, 1.25) * size)
		stand.add_child(target)
		target.position.y = size
		# 534: a Leafwhisk click lights the welcome lantern and sends the wish.
		target.set_meta("whisk", true)
		target.zapped.connect(action)
	lanterns.append({"paper": paper, "awake": awake, "asleep": asleep, "target": target, "stand": stand, "model": model})
	RenderStyle.blob_shadow(stand, size * 0.64, 0.17)
	return stand


func _bell(spec: Dictionary) -> void:
	var node := Node3D.new()
	add_child(node)
	node.position = _point(spec.at)
	var color := Color(spec.color)
	var awake := Scenery.material(color, 0.29)
	var asleep := Scenery.material(color.darkened(0.41))
	Scenery.column(node, 0.94, 0.14, Vector3.UP * 0.065, Scenery.material(Color("#635371")), 10)
	var surface := Scenery.column(node, 0.81, 0.12, Vector3.UP * 0.15, asleep, 10)
	var icon := Scenery.picture(node, load(spec.symbol), 0.77, Vector3.UP * 0.22, false)
	icon.rotation.x = -PI * 0.5
	var sensor := Area3D.new()
	node.add_child(sensor)
	sensor.collision_layer = 0
	sensor.collision_mask = 1
	var shape := CollisionShape3D.new()
	var sensor_shape := CylinderShape3D.new()
	sensor_shape.radius = 0.92
	sensor_shape.height = 1.50
	shape.shape = sensor_shape
	shape.position.y = 0.68
	sensor.add_child(shape)
	sensor.body_entered.connect(_ring_bell.bind(spec))
	# 594 (item 12): a warm rim light with an inner ink line so the pale bell
	# stone stands off the dark night ground.
	RenderStyle.contrast_rim(node, Vector3.ZERO, 0.89, 0.08, 0.230, 0.79, 0.06, 0.225)
	bells.append({"spec": spec, "node": node, "surface": surface, "awake": awake, "asleep": asleep})


func _build_cast() -> void:
	for spec: Dictionary in data.echoes:
		var creature := StorybookCreature.new()
		add_child(creature)
		creature.setup(spec.kind, Color(spec.color))
		creature.place(_point(spec.at))
		creature.set_mood(StorybookCreature.Mood.HAPPY)
		cast.append(creature)


func _build_court() -> void:
	var stone := Scenery.material(Color("#bd9c9e"))
	var luminous := Scenery.material(Color("#ffcf90"), 0.56)
	var quiet := Scenery.material(Color("#b2a0b5"))
	# 445: the court walk is five pavers with five embers (was nine and nine) and
	# the two decorative court lanterns stand at the wish end (was four).
	court = Node3D.new()
	court.name = "WishingCourt"
	add_child(court)
	for at: Array in [[-2,0,29.5],[-4.2,0,27],[-6.2,0,22.7],[-5.7,0,17.4],[-2.6,0,11.7]]:
		var point := _point(at)
		var paver := Scenery.column(court, 0.52, 0.09, point + Vector3.UP * 0.03, stone, 7)
		paver.scale.z = 0.78
		path.append(Scenery.orb(self, 0.096, point + Vector3(-0.49, 0.14, 0.19), quiet))
		path[-1].set_meta("warm", luminous)
	for at: Array in [[-4.7,0,10.9],[4.7,0,10.9]]:
		_lantern(at, 0.67, Color("#f9bf9a"))
	garland = Node3D.new()
	add_child(garland)
	var walnut := Scenery.material(Color("#81607b"))
	for x in [-3.8, 3.8]:
		var foot := _point([x, 0, 3.7])
		Scenery.column(garland, 0.11, 3.65, foot + Vector3.UP * 1.825, walnut, 9)
		Scenery.orb(garland, 0.13, foot + Vector3.UP * 3.69, luminous)
	var ground_y: float = ground.call(0.0, 3.7)
	for i in 8:
		var t := float(i) / 7.0
		var p := Vector3(lerpf(-3.8, 3.8, t), ground_y + 3.50 - sin(PI * t) * 0.42, 3.70)
		Scenery.orb(garland, 0.115, p, luminous)
	constellations = Node3D.new()
	add_child(constellations)
	constellations.position = wish.position + Vector3(0, 2.25, -1.45)
	for i in data.echoes.size():
		var color := Color(data.echoes[i].color)
		var offset := Vector3(-1.6 + i * 0.8, sin(PI * i / 4.0) * 1.12, -0.36)
		Scenery.picture(constellations, load("res://assets/glyphs/trail/star.svg"), 0.44, offset, false).modulate = color


func _build_book() -> void:
	book = Node3D.new()
	add_child(book)
	book.position = _point(data.credits.at)
	Scenery.column(book, 0.22, 1.12, Vector3.UP * 0.57, Scenery.material(Color("#805875")), 8)
	var cover := Scenery.material(Color("#6e4d79"))
	var paper := Scenery.material(Color("#ffe2ad"), 0.14)
	for side in [-1.0, 1.0]:
		var joint := Node3D.new()
		book.add_child(joint)
		joint.position = Vector3(0, 1.22, 0)
		joint.rotation = Vector3(-0.22, side * 0.13, side * 0.10)
		Scenery.box(joint, Vector3(0.47, 0.56, 0.073), Vector3(side * 0.24, 0, 0), cover)
		Scenery.box(joint, Vector3(0.41, 0.49, 0.052), Vector3(side * 0.24, 0, 0.057), paper)
	Scenery.picture(book, load("res://assets/glyphs/trail/star.svg"), 0.26, Vector3(0, 1.29, 0.15), false)
	page_post = ZapTarget.new(Vector3(1.20, 1.28, 0.80))
	page_post.position.y = 1.15
	book.add_child(page_post)
	page_post.set_meta("whisk", true)  # 534: a Leafwhisk click opens the book too.
	page_post.zapped.connect(func() -> void: credits_requested.emit())
	var nameplate := Label3D.new()
	nameplate.text = "Celebration book"
	nameplate.font_size = 42
	nameplate.outline_size = 11
	nameplate.pixel_size = 0.0038
	nameplate.position.y = 1.78
	nameplate.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	book.add_child(nameplate)


## 445: batch the static Hollow pieces once the island is built. Sources stay
## in the tree hidden so visibility toggles (garland, book) keep working; the
## paper of each lantern and the bell surfaces are left out because their
## material_override toggles.
func batch_static() -> void:
	if court != null:
		StaticGeometryBatch.merge_group(court)
	if garland != null:
		StaticGeometryBatch.merge_group(garland)
	if book != null:
		StaticGeometryBatch.merge_group(book)
	for entry: Dictionary in lanterns:
		var model = entry.get("model")
		var paper = entry.get("paper")
		if model is Node3D and paper != null:
			StaticGeometryBatch.merge_group(model as Node3D, false, [paper])


func _light_welcome() -> void:
	if not save.ended or _lit(data.welcome.id):
		return
	save.gates[data.welcome.id] = true
	save.write()
	_refresh()
	chime.emit("place")
	narrated.emit(data.welcome.line)
	changed.emit()


func _ring_bell(body: Node3D, spec: Dictionary) -> void:
	if not (body is Explorer) or not _lit(data.welcome.id):
		return
	chime.emit(spec.chime)
	if _lit(spec.id):
		return
	bell_hint_hold = BELL_HINT_HOLD
	save.bell_hint_hold_until_msec = Time.get_ticks_msec() + int(round(BELL_HINT_HOLD * 1000.0))
	save.gates[spec.id] = true
	save.write()
	_refresh()
	if _bell_count() == bells.size() and not save.wishing_lights_complete():
		if _pattern_ready():
			narrated.emit(data.lines.wish)
		else:
			# The wish is not ready yet. Do not play "touch the moon lantern"
			# while the target is still dark; name the last key instead.
			# Use the clip's own words exactly. The caption must mirror the audio;
			# this is the authored pattern instruction, not a rewritten sentence.
			narrated.emit(["hollow-prompt-lanterns", "The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order."])
	changed.emit()


func _send_wish() -> void:
	if not _lit(data.welcome.id) or _bell_count() != bells.size() or not _pattern_ready() or save.wishing_lights_complete():
		return
	save.gates[data.wish.id] = true
	save.write()
	celebration = 0.0
	_refresh()
	celebrated.emit()
	chime.emit("trail-motif")
	narrated.emit(data.lines.ending)
	changed.emit()


func _pattern_ready() -> bool:
	if save.wishing_lights_complete():
		return true
	return save.solved.has("hollow-lantern-pattern")


func _pattern_point() -> Vector3:
	for spec: Dictionary in save.content.zones.hollow.stations:
		if str(spec.get("id", "")) == "hollow-lantern-pattern":
			return _point(spec.at)
	return wish.global_position


func _refresh() -> void:
	var finished := save.wishing_lights_complete()
	var welcome_lit := _lit(data.welcome.id)
	var wish_ready := welcome_lit and _bell_count() == bells.size() and _pattern_ready()
	for i in lanterns.size():
		var entry: Dictionary = lanterns[i]
		var active := welcome_lit if i == 0 else finished
		if is_instance_valid(entry.paper):
			entry.paper.material_override = entry.awake if active else entry.asleep
		if is_instance_valid(entry.target):
			var enabled := (save.ended and not welcome_lit) if i == 0 else (wish_ready and not finished)
			entry.target.collision_layer = 2 if enabled else 0
	for entry: Dictionary in bells:
		entry.surface.material_override = entry.awake if _lit(entry.spec.id) else entry.asleep
	for marker in path:
		if save.ended:
			marker.material_override = marker.get_meta("warm")
	garland.visible = finished
	constellations.visible = finished
	book.visible = finished
	page_post.collision_layer = 2 if finished else 0
	for creature in cast:
		creature.visible = wish_ready
		creature.set_process(wish_ready)


## 560 (D35): seconds the hourglass hint must still hold off. The bell-stone
## card is up while the welcome lantern is lit and fewer than three bells have
## sung; after the last bell the countdown runs out the ring hold.
func hour_hint_hold() -> float:
	if not save.ended or save.wishing_lights_complete():
		return 0.0
	if not _lit(data.welcome.id):
		return 0.0
	if _bell_count() < bells.size():
		return maxf(bell_hint_hold, 0.5)
	return bell_hint_hold


func tick(delta: float, explorer: Explorer) -> void:
	bell_hint_hold = maxf(0.0, bell_hint_hold - delta)
	# 571 (L6) / 574 (A1, A6): once the wall-clock end has passed, clear it off the
	# save object and end the delta hold on the same tick, so the two timebases
	# agree at the clear. A slow frame can leave the summed delta short of the
	# wall-clock end, and before 574 the field was cleared while the hold still
	# showed a small residual.
	if save != null and save.bell_hint_hold_until_msec > 0 and Time.get_ticks_msec() >= save.bell_hint_hold_until_msec:
		save.bell_hint_hold_until_msec = 0
		bell_hint_hold = 0.0
	if not save.ended:
		return
	# A lesson solved elsewhere on the island can open the wish. Re-run the
	# target/material state on that edge, not every frame.
	var ready_now := _pattern_ready()
	if ready_now != pattern_seen:
		pattern_seen = ready_now
		_refresh()
	for creature in cast:
		if creature.visible:
			creature.set_process(not explorer.reduced_motion)
			creature.look_at_node(explorer)
	if celebration < 0.0:
		return
	if celebration == 0.0 and not explorer.reduced_motion:
		for creature in cast:
			creature.react("celebrate", 2.8)
	celebration += delta
	if explorer.reduced_motion:
		constellations.position.y = wish.position.y + 2.25
		celebration = -1.0
	else:
		constellations.position.y = wish.position.y + 2.25 + clampf(celebration / 2.5, 0.0, 1.0) * 0.89
		if celebration >= 2.5:
			celebration = -1.0
