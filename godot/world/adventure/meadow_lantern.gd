class_name MeadowReturnLantern
extends Node3D

## Chapter 2 of the opening arc: the second ask.
##
## Chapter 1 hands the child a wick and a dark sky lantern. Its closing line
## names the sleepers, and this node is the first place that want becomes a
## thing in front of the child: a small dark lantern on a post beside the spawn
## path. Honey asks for it in words and in the world, escalates once if the
## child stands there without zapping, and the payoff is visible twice over —
## the post lantern lights, and the first sleeping lantern in the sky wakes.
##
## Same vocabulary as everything else (look, zap), same save shape (one story
## flag), no new systems. A child who never touches it loses nothing; the ask
## is a line, not a wall.

signal asked
signal hinted
signal payoff

const AT := Vector3(-6.5, 0.0, 24.0)
const ASK_RADIUS := 7.5
const HINT_RADIUS := 6.0
const HINT_AFTER := 11.0

const ASK_LINE := ["meadow-return-ask", "This little lantern is dark too. Zap it, and its light will climb up to the sleeping one."]
const HINT_LINE := ["meadow-return-hint", "Point at the little lantern and press E. Its flame is waiting for you."]
const PAY_LINE := ["meadow-return-lit", "You did it! The first sleeper is awake. Look how far its light reaches."]

var game
var explorer: Explorer
var star_lantern: StarlightLantern
var paid := false
var asked_once := false
var hinted_once := false
var dwell := 0.0
var gate_open := false
var paper: MeshInstance3D
var ember: MeshInstance3D
var glow: OmniLight3D
var target: ZapTarget


func setup(owner_game, who: Explorer, sky: StarlightLantern) -> void:
	game = owner_game
	explorer = who
	star_lantern = sky


func _ready() -> void:
	paid = bool(game.progress.story.get("meadow-return-lit", false)) if is_instance_valid(game) else false
	_build()
	if paid:
		# A returning child finds the lantern exactly as they left it: lit, and
		# with the sleeper it woke still awake. No sound, no line, no second pay.
		_apply_lit()
		if is_instance_valid(star_lantern):
			star_lantern.light_next_want(0, false)


func _ground(x: float, z: float) -> float:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60, z), Vector3(x, -60, z), 1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.position.y if not hit.is_empty() else 0.0


func _build() -> void:
	position = Vector3(AT.x, _ground(AT.x, AT.z), AT.z)
	var wood := Scenery.material(Color("#6b4a34"))
	var brass := Scenery.material(Color("#a67c46"), 0.05)
	Scenery.column(self, 0.10, 2.15, Vector3(0, 1.07, 0), wood, 7)
	var arm := Scenery.column(self, 0.07, 0.62, Vector3(0.28, 2.10, 0), wood, 6)
	arm.rotation_degrees.z = -90.0
	Scenery.ring(self, 0.34, 0.035, Vector3(0, 0.06, 0), brass)
	paper = Scenery.orb(self, 0.42, Vector3(0.58, 1.78, 0), Scenery.material(Color("#6b5540"), 0.02))
	paper.scale = Vector3(1.0, 1.18, 1.0)
	ember = Scenery.orb(self, 0.13, Vector3(0.58, 1.78, 0), Scenery.material(Color("#ffca7a"), 0.25))
	ember.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 4:
		var angle := TAU * float(i) / 4.0
		Scenery.box(self, Vector3(0.035, 0.94, 0.035), Vector3(0.58 + cos(angle) * 0.43, 1.78, sin(angle) * 0.43), brass)
	Scenery.column(self, 0.16, 0.09, Vector3(0.58, 2.24, 0), brass, 8)
	glow = OmniLight3D.new()
	glow.light_color = Color("#ffd489")
	glow.light_energy = 0.0
	glow.omni_range = 6.5
	glow.shadow_enabled = false
	glow.position = Vector3(0.58, 1.78, 0)
	add_child(glow)
	# The target is created on the frame chapter 1 pays, not at scene build.


func _process(delta: float) -> void:
	if not is_instance_valid(game) or paid:
		return
	# Chapter 2 starts when chapter 1 pays. The lantern is visible from spawn, but
	# its ask and its zap target wait for `star-lantern-lit`, or a child could wake
	# the sleeper before the sky lantern that names it is awake.
	var chapter_one_done := bool(game.progress.story.get("star-lantern-lit", false))
	if chapter_one_done != gate_open:
		# Only on the frame the gate changes: no per-frame node churn.
		gate_open = chapter_one_done
		_set_target(gate_open and not paid)
	if not chapter_one_done or not is_instance_valid(explorer) or not explorer.active:
		return
	var gap := Vector2(explorer.global_position.x - global_position.x, explorer.global_position.z - global_position.z).length()
	if not asked_once and gap < ASK_RADIUS:
		asked_once = true
		asked.emit()
		game._queue_or_record(ASK_LINE)
	if asked_once and not hinted_once:
		if gap < HINT_RADIUS:
			dwell += delta
			if dwell >= HINT_AFTER:
				hinted_once = true
				hinted.emit()
				game._queue_or_record(HINT_LINE)
		else:
			dwell = maxf(0.0, dwell - delta * 0.5)


func _pay() -> void:
	if paid:
		return
	paid = true
	game.progress.story["meadow-return-lit"] = true
	game.progress.write()
	_apply_lit()
	if is_instance_valid(game.sound):
		game.sound.effect("coin")
		game.sound.effect("restore")
	if is_instance_valid(star_lantern):
		star_lantern.light_next_want(0, true)
	if is_instance_valid(game.island) and is_instance_valid(game.island.honey):
		game.island.honey.cheer(1.6)
	payoff.emit()
	game._record(PAY_LINE)


func _set_target(enabled: bool) -> void:
	if enabled and not is_instance_valid(target):
		target = ZapTarget.new(Vector3(1.9, 2.2, 1.9))
		add_child(target)
		target.position = Vector3(0.58, 1.80, 0)
		target.zapped.connect(_pay)
	elif not enabled and is_instance_valid(target):
		target.queue_free()
		target = null


func _apply_lit() -> void:
	if is_instance_valid(paper):
		var warm := paper.material_override.duplicate() as StandardMaterial3D
		warm.albedo_color = Color("#ffd88f")
		warm.emission_enabled = true
		warm.emission = Color("#ffcf85")
		warm.emission_energy_multiplier = 1.3
		paper.material_override = warm
	if is_instance_valid(ember):
		var heart := ember.material_override.duplicate() as StandardMaterial3D
		heart.albedo_color = Color("#fff0bd")
		heart.emission_enabled = true
		heart.emission = Color("#ffe6a6")
		heart.emission_energy_multiplier = 2.2
		ember.material_override = heart
	if is_instance_valid(glow):
		glow.light_energy = 0.85
	if is_instance_valid(target):
		target.queue_free()
		target = null
