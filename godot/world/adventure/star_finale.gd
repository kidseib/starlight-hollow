class_name StarFinale
extends Node3D

## The last scene of the mystery, played where the mystery ends: at the Star
## Tree.
##
## Honey has been collecting starlight all game. The clue trail lets her confess
## it on the fifth island; this is the part she has to do with her hands. She
## brings the key of starlight out of her nest, says why she kept it, and puts it
## on the tree's lock. The child turns it — the one physical action the whole
## mystery has been saving up — and the tree wakes.
##
## Why a beat node instead of more branches in `meadow.gd`: this sequence has
## five states and a conversation, and both are easier to test when they are not
## braided into the frame loop of the hub. `FinaleRules` owns whether the scene
## exists; this file owns what it looks like.

signal narrated(line: Array)
## The key has turned. The meadow owns everything after this: the tree, the
## light, the stars and the book.
signal woke

## How close the child must be to the tree before Honey starts talking. Wide
## enough to begin on the path, close enough that the key is already in frame.
const REACH := 8.0
## The key hangs in front of the trunk, at a small child's eye height and clear
## of the trunk collider (the star tree's collision cylinder is 1.45 m around
## z = 4).
## The star tree's trunk is a big authored model centred on z = 4 and its
## painted face fills the middle of it. The plate sits on the trunk's front-right
## shoulder and the key floats a metre in front of that, so a child sees a key
## beside a lock instead of a key stuck to the tree's mouth.
# 641: the key and its lock stay 2.05 m and 1.05 m south of the tree axis.
const KEY_REST := Vector3(MeadowWorld.STAR_TREE_X + 0.55, 1.45, MeadowWorld.STAR_TREE_Z + 2.05)
const LOCK_AT := Vector3(MeadowWorld.STAR_TREE_X + 0.55, 1.34, MeadowWorld.STAR_TREE_Z + 1.05)
const POOL := "key"
const AFTER_POOL := "key_after"
const TURN_LINE := ["event-key-turn", "The key turns in the air. It has been waiting for someone small enough to notice it."]

var save: AdventureSave
var honey: Honey
var player: Node3D
var ground: Callable
var key: Node3D
var key_light: OmniLight3D
var lock: Node3D
var lock_ring: MeshInstance3D
var target: ZapTarget
var lines := HoneyLines.new()
## 0 dormant, 1 ready, 2 talking, 3 waiting for the zap, 4 turning, 5 awake.
var stage := 0
## The confession, in authoring order. Named `beats` because `script` is a
## native Node property and shadows it.
var beats: Array = []
var script_at := 0.0
var script_index := 0
var spin := 0.0
var turn_at := -1.0
var after_spoken := false
## 671: true while the story ending owns the story tree. The key takes no
## prompt, no turn and no target collider, and a turn already in flight cannot
## wake the tree inside the ending.
var locked := false
var base_y := 0.0
var calm := false
var time := 0.0


func setup(progress: AdventureSave, ground_fn: Callable) -> void:
	save = progress
	ground = ground_fn
	beats = lines.script(POOL)
	_build_lock()
	_build_key()
	if FinaleRules.armed(save.stars, save.content.star_order, save.ended):
		arm()
	else:
		key.visible = false
		target.collision_layer = 0


## True while the scene still has something to offer this save: the key is in
## the world and has not been turned.
func waiting() -> bool:
	return stage >= 1 and stage <= 4


## Re-reads the save. A normal playthrough only ever arms through `setup`, but
## a QA harness (and a developer granting stars) writes them after the tree has
## already been built, and the scene has to notice without a second copy.
func refresh() -> void:
	if stage != 0 or save == null:
		return
	if FinaleRules.armed(save.stars, save.content.star_order, save.ended):
		arm()


func arm() -> void:
	if stage != 0:
		return
	stage = 1
	key.visible = true
	if is_instance_valid(lock_ring):
		lock_ring.visible = true


## The meadow is the only island the key exists on, so the whole beat travels
## with it. Hiding the node is not enough: an invisible ZapTarget still answers
## aim assist, and a brass lock plate left visible stood in every island's grass.
func set_active(active: bool) -> void:
	visible = active
	_refresh_target()


## Honey starts talking. Called every frame the child is near; the stage guard
## makes it happen once.
func approach(at: Vector3, reduced_motion: bool) -> void:
	if not visible:
		return
	if stage != 1:
		return
	if at.distance_to(Vector3(KEY_REST.x, 0, KEY_REST.z)) > REACH:
		return
	calm = reduced_motion
	stage = 2
	script_at = 0.55
	script_index = 0
	if is_instance_valid(honey):
		# She comes down to the key rather than narrating from over the child's
		# shoulder. The confession is a thing she does, not a thing she says.
		honey.hold_at = key.global_position + Vector3(-1.20, 0.30, 0.25)
		honey.perform("wobble", 3.4)


func tick(delta: float) -> void:
	if not visible:
		return
	time += delta
	if stage >= 1 and stage <= 4:
		spin += delta * (3.4 if stage == 4 else 1.0)
		key.rotation.y = spin * 0.9
		if stage < 3:
			key.position.y = base_y + (0.0 if calm else sin(spin * 1.7) * 0.10)
	# Honey is staged at the key while the scene is live. If the child wanders
	# off to the market or the garden, she goes with them: a companion parked at
	# the tree for the rest of the session is a bug a child feels.
	if stage >= 1 and stage <= 4 and is_instance_valid(player) and is_instance_valid(honey) and is_instance_valid(key):
		if player.global_position.distance_to(key.global_position) > 12.0:
			honey.hold_at = Vector3.INF
	if stage == 2:
		script_at -= delta
		if script_at <= 0.0:
			_next_line()
	elif stage == 3:
		if is_instance_valid(key_light):
			key_light.light_energy = 2.1 + sin(time * 3.1) * 0.45
	elif stage == 4:
		# 674: the turn's flight and its wake beat wait while the child is out
		# of control (the pause card up, or back at the title). No line starts
		# under a pause or outside play.
		if is_instance_valid(player) and not player.active:
			return
		turn_at -= delta
		if turn_at <= 0.0 and not locked:
			_wake()



func prompt(at: Vector3) -> String:
	if locked or not visible or stage != 3 or not is_instance_valid(key):
		return ""
	if at.distance_to(key.global_position) > 6.5:
		return ""
	return "✦  Turn the key of starlight"


## The child zapped the key. One turn, one tree, one save.
func turn() -> void:
	if locked or stage != 3:
		return
	stage = 4
	target.collision_layer = 0
	narrated.emit(TURN_LINE.duplicate())
	# The tree wakes when the sentence about the key has finished, not on a
	# fixed timer: waking it at 1 s cut the narrator off mid-line, which is the
	# same defect the island commentary was fixed for. The key still flies into
	# the lock immediately, so the child sees their action answered at once.
	turn_at = clampf(_clip_length(String(TURN_LINE[0])) + 0.15, 1.0, 7.2)
	if is_instance_valid(honey):
		honey.perform("warm", 3.0)
	if is_instance_valid(key_light):
		key_light.light_energy = 3.4
		key_light.omni_range = 9.0
	if is_instance_valid(lock_ring):
		lock_ring.visible = false
	var into := Vector3(LOCK_AT.x, _height(LOCK_AT.x, LOCK_AT.z) + LOCK_AT.y, LOCK_AT.z + 0.10)
	if calm:
		key.position = into
		key.scale = Vector3.ONE * 0.32
	else:
		var flight := create_tween()
		flight.set_parallel(true)
		flight.tween_property(key, "position", into, 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		flight.tween_property(key, "scale", Vector3.ONE * 0.32, 0.55)


## The meadow calls this the moment the tree wakes. Her last word is queued
## immediately behind the ending and invitation, so it cannot be deferred to
## another visit by a child who travels during the ceremony.
func after() -> void:
	if after_spoken:
		return
	_speak_after()


func _next_line() -> void:
	if script_index >= beats.size():
		_offer_key()
		return
	var entry: Array = beats[script_index]
	script_index += 1
	var text := String(entry[0])
	if is_instance_valid(honey):
		honey.perform(String(entry[1]), 3.4)
	narrated.emit([lines.clip_id(text), text])
	script_at = _clip_length(lines.clip_id(text)) + 0.45


## The last line has been said. The key comes down to the lock and becomes
## zappable: from here the child can act at any time, or wander off and come
## back, because the stage is not on a timer.
func _offer_key() -> void:
	stage = 3
	var landing := Vector3(LOCK_AT.x, _height(LOCK_AT.x, LOCK_AT.z) + LOCK_AT.y + 0.04, LOCK_AT.z + 0.62)
	base_y = landing.y
	if calm:
		key.position = landing
	else:
		var drop := create_tween()
		drop.tween_property(key, "position", landing, 0.80).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_refresh_target()


## One owner for the key's collision: it answers only when the key is in the
## world, on the meadow, and waiting to be turned.
func _refresh_target() -> void:
	if is_instance_valid(target):
		target.collision_layer = 2 if visible and stage == 3 and not locked else 0


func _wake() -> void:
	stage = 5
	if is_instance_valid(key):
		key.visible = false
	woke.emit()


func _speak_after() -> void:
	after_spoken = true
	if is_instance_valid(honey):
		honey.hold_at = Vector3.INF
	var pool: Array = lines.script(AFTER_POOL)
	if pool.is_empty():
		return
	var entry: Array = pool[0]
	if is_instance_valid(honey):
		honey.perform(String(entry[1]), 3.6)
	# Third element: this waits for the narrator's ending and invitation instead
	# of cutting them off.
	narrated.emit(SpeechPolicy.waiting([lines.clip_id(String(entry[0])), String(entry[0])]))


func _clip_length(id: String) -> float:
	var clip: AudioStream = save.content.clip(id) if save != null else null
	return clip.get_length() if clip != null else 3.4


func _height(x: float, z: float) -> float:
	return float(ground.call(x, z)) if ground.is_valid() else 0.0


func _build_lock() -> void:
	var brass := Scenery.material(Color("#c9a35c"), 0.10)
	var dark := Scenery.material(Color("#2f272e"))
	lock = Node3D.new()
	add_child(lock)
	lock.position = Vector3(LOCK_AT.x, _height(LOCK_AT.x, LOCK_AT.z) + LOCK_AT.y, LOCK_AT.z)
	# A brass plate with a real keyhole, not a glowing symbol: the key is going
	# somewhere, and a child should be able to see where.
	var plate := Scenery.column(lock, 0.29, 0.07, Vector3.ZERO, brass, 14)
	plate.rotation.x = PI * 0.5
	Scenery.orb(lock, 0.058, Vector3(0, 0.055, 0.045), dark)
	Scenery.box(lock, Vector3(0.055, 0.13, 0.02), Vector3(0, -0.045, 0.045), dark)
	for side in [-1.0, 1.0]:
		Scenery.orb(lock, 0.026, Vector3(0.195 * side, 0.015, 0.052), brass)
	var halo := Scenery.material(Color("#ffe6a6"), 0.65)
	lock_ring = Scenery.ring(lock, 0.38, 0.020, Vector3(0, 0, 0.012), halo)
	lock_ring.visible = false


func _build_key() -> void:
	key = Node3D.new()
	add_child(key)
	key.position = Vector3(KEY_REST.x, _height(KEY_REST.x, KEY_REST.z) + KEY_REST.y, KEY_REST.z)
	base_y = key.position.y
	var gold := Scenery.material(Color("#ffe08a"), 0.75)
	Scenery.column(key, 0.055, 0.62, Vector3(0, 0.18, 0), gold, 8)
	var ring := Scenery.orb(key, 0.17, Vector3(0, -0.20, 0), gold)
	ring.scale = Vector3(1.0, 0.26, 1.0)
	Scenery.box(key, Vector3(0.15, 0.055, 0.055), Vector3(0.10, 0.44, 0), gold)
	Scenery.box(key, Vector3(0.10, 0.055, 0.055), Vector3(0.075, 0.33, 0), gold)
	key_light = OmniLight3D.new()
	key_light.light_color = Color("#ffe2a0")
	key_light.light_energy = 1.5
	key_light.omni_range = 5.5
	key.add_child(key_light)
	target = ZapTarget.new(Vector3(1.6, 1.7, 1.6))
	target.position = Vector3(0, 0.1, 0)
	key.add_child(target)
	target.set_meta("whisk", true)  # 534: a Leafwhisk click turns the key too.
	target.zapped.connect(turn)
	target.collision_layer = 0
	var halo := Scenery.material(Color("#ffe6b0"), 0.5)
	halo.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	halo.albedo_color.a = 0.22
	Scenery.ring(key, 0.42, 0.03, Vector3(0, 0.1, 0), halo).rotation.x = PI * 0.5
