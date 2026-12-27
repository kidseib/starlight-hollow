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
## The verb is deliberately not chapter 1's: this lantern is not zapped once,
## it is *held* until it catches (press and keep holding on it, 1.1 s). While the
## child holds, the ember climbs from dull to white-hot, so the hand and the
## light move together. The payoff then sends the flame somewhere: it lifts off
## the post, arcs up across the meadow and wakes the sleeper on arrival, so the
## second question ends in a journey rather than a second tick.
##
## Same save shape (one story flag), no new systems, no new input. A child who
## never touches it loses nothing; the ask is a line, not a wall.

signal asked
signal hinted
signal payoff

const AT := Vector3(-6.5, 0.0, 24.0)
const ASK_RADIUS := 7.5
const HINT_RADIUS := 6.0
const HINT_AFTER := 11.0
## Before Honey says anything, the lantern already wants to be noticed: inside
## this radius the ember breathes and a slow spark circles the paper.
const ANTICIPATE_RADIUS := 12.0
## Chapter 1 is a tap. This one has to be held, and the hold has to be visible.
const HOLD_TIME := 1.1
## The flame takes this long to cross to the sleeper. Long enough to watch.
const FLIGHT_TIME := 1.8

const ASK_LINE := ["meadow-return-ask", "This little lantern is dark too. Point at it and hold, and its light will climb up to the sleeping one."]
const HINT_LINE := ["meadow-return-hint", "Point at the little lantern and hold E. Keep your hand there until it catches."]
const PAY_LINE := ["meadow-return-lit", "You did it! The light is climbing. Look, the first sleeper is waking."]

var game
var explorer: Explorer
var star_lantern: StarlightLantern
var paid := false
var asked_once := false
var hinted_once := false
var dwell := 0.0
var gate_open := false
## 0..1 while the child holds the aim on the paper. Shown by the ember, not a bar.
var hold := 0.0
var waking := false
var flight := 0.0
var time_alive := 0.0
var ember_base := 0.35
var breathe := 0.0
var near := 0.0
var paper: MeshInstance3D
var paper_soft: StandardMaterial3D
var ember: MeshInstance3D
var glow: OmniLight3D
var spark: MeshInstance3D
var mote: MeshInstance3D
var sleeper: Node3D
var target: ZapTarget
## 637: frames until the deferred payoff save flush; -1 when none is owed.
var save_due := -1
var save_marked_usec := 0


func setup(owner_game, who: Explorer, sky: StarlightLantern) -> void:
	game = owner_game
	explorer = who
	star_lantern = sky


func _ready() -> void:
	paid = bool(game.progress.story.get("meadow-return-lit", false)) if is_instance_valid(game) else false
	_build()
	# Compile the sleeper's awake halo at boot, while the veil covers it, so the
	# arrival frame is a reveal and not a shader compile.
	if is_instance_valid(star_lantern):
		star_lantern.prepare_next_want(0)
	# The payoff voice is a new Ogg stream; its first play decodes on the frame the
	# child is watching. Decode all three behind the veil instead.
	if is_instance_valid(game) and game.catalog != null:
		for clip_id: String in [ASK_LINE[0], HINT_LINE[0], PAY_LINE[0]]:
			var stream = game.catalog.clip(clip_id)
			if stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).get_length()
	if paid:
		# A returning child finds the lantern exactly as they left it: lit, and
		# with the sleeper it woke still awake. No sound, no line, no second pay.
		_apply_lit()
		if is_instance_valid(star_lantern):
			star_lantern.light_next_want(0, false)


## The terrain height under a point, and only the terrain. The first hit can be
## the child standing on the post's spot, or a prop; that lifts the lantern to
## eye height. `GroundProbe` skips all but ground.
func _ground(x: float, z: float) -> float:
	return GroundProbe.height(self, x, z)


func _build() -> void:
	position = Vector3(AT.x, _ground(AT.x, AT.z), AT.z)
	# One lantern implementation for the whole Meadow (`paper_lantern.gd`).
	var wood := PaperLantern.wood()
	var brass_material := PaperLantern.brass()
	PaperLantern.post(self, 2.15, 0.10, Vector3.ZERO, wood, brass_material, 0.34)
	var arm := Scenery.column(self, 0.07, 0.62, Vector3(0.28, 2.10, 0), wood, 6)
	arm.rotation_degrees.z = -90.0
	paper = PaperLantern.globe(self, 0.42, Vector3(0.58, 1.78, 0), PaperLantern.cold_paper(), 1.18)
	paper_soft = PaperLantern.warm_paper(0.5)
	ember = Scenery.orb(self, 0.13, Vector3(0.58, 1.78, 0), Scenery.material(Color("#ffca7a"), ember_base))
	ember.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	PaperLantern.cage(self, 0.43, 0.94, Vector3(0.58, 1.78, 0), brass_material, 0.035, 0.16)
	glow = OmniLight3D.new()
	glow.light_color = Color("#ffd489")
	glow.light_energy = 0.0
	glow.omni_range = 6.5
	glow.shadow_enabled = false
	glow.position = Vector3(0.58, 1.78, 0)
	add_child(glow)
	# Anticipation, built at boot so its first draw belongs to the covered warmup:
	# a slow spark circling the paper, and a body of light that will carry the
	# flame to the sleeper. Neither is visible until it earns the attention.
	spark = Scenery.orb(self, 0.055, Vector3(0.58, 1.78, 0), Scenery.material(Color("#ffe9b8"), 1.6))
	spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spark.scale = Vector3(0.001, 0.001, 0.001)
	mote = Scenery.orb(self, 0.26, Vector3(0.58, 1.78, 0), Scenery.material(Color("#fff0c4"), 2.6))
	mote.top_level = true
	mote.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Drawn at a thousandth of its size from boot: its pipeline and mesh upload
	# belong to the veil, not to the frame the child is looking at.
	mote.scale = Vector3(0.001, 0.001, 0.001)
	# The target is created on the frame chapter 1 pays, not at scene build.


func _process(delta: float) -> void:
	if not is_instance_valid(game):
		return
	# 637: flush the payoff checkpoint two frames after the paid frame, the same
	# rule chapter 1 uses, so the write is not on the frame the flame leaves.
	if save_due >= 0:
		save_due -= 1
		if save_due <= 0:
			save_due = -1
			var flush_started := Time.get_ticks_usec()
			game.progress.write()
			var flush_ms := float(Time.get_ticks_usec() - flush_started) / 1000.0
			print("CHAPTER2_SAVE after_payoff_ms=%.1f write_ms=%.2f" % [float(flush_started - save_marked_usec) / 1000.0, flush_ms])
	if paid:
		# The flame's own journey. Its arrival, not the button, wakes the sleeper.
		if waking:
			_flight_step(delta)
		return
	# 637: this lantern lives on the Meadow, and this node runs in every zone.
	# In Words the explorer's coordinates pass inside ASK_RADIUS of this node's
	# Meadow position (both islands share the origin area), so the ask fired in
	# Words and was used up before the child ever saw the lantern. The ask, the
	# hint, the hold and the zap target exist only while the child is in Meadow.
	if not is_instance_valid(game.island) or game.island.id != "meadow":
		if gate_open or is_instance_valid(target):
			gate_open = false
			_set_target(false)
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
	_anticipate(delta, gap)
	_hold_step(delta)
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


## Walk-up cue: the ember breathes and a spark circles the paper before the ask.
## It is deliberately quiet — something worth walking to, not a beacon.
func _anticipate(delta: float, gap: float) -> void:
	if not is_instance_valid(ember):
		return
	if gap > ANTICIPATE_RADIUS:
		near = 0.0
		breathe = 0.0
		if is_instance_valid(spark):
			spark.scale = Vector3(0.001, 0.001, 0.001)
		return
	time_alive += delta
	breathe = 0.5 + 0.5 * sin(time_alive * 2.4)
	near = clampf(1.0 - (gap - HINT_RADIUS) / (ANTICIPATE_RADIUS - HINT_RADIUS), 0.0, 1.0)
	if is_instance_valid(spark):
		spark.scale = Vector3.ONE
		var angle := time_alive * 1.5
		spark.position = Vector3(0.58 + cos(angle) * 0.30, 1.78 + sin(angle * 1.7) * 0.13, sin(angle) * 0.30)


## The hold itself: aim at the paper, keep the zap button down, and the ember
## climbs. Nothing is paid on the press; only a held hand lights it.
func _hold_step(delta: float) -> void:
	if not is_instance_valid(target) or not is_instance_valid(explorer):
		return
	var aiming := false
	if explorer.has_method("get") and explorer.get("aim") != null:
		var ray: RayCast3D = explorer.get("aim")
		aiming = ray.is_colliding() and ray.get_collider() == target
	# `zap_held()` is the one flag that knows about the touch button and the pad as
	# well as the keyboard; reading the raw action would leave touch unable to hold.
	var pressing := Input.is_action_pressed("zap")
	if explorer.has_method("zap_held"):
		pressing = bool(explorer.zap_held())
	# Same rules as every other target: the blaster pays, the gather whisk does
	# not, and nothing can be paid before the question has been asked.
	if explorer.get("using_whisk") == true:
		pressing = false
	if not asked_once:
		pressing = false
	if aiming and pressing:
		hold = minf(1.0, hold + delta / HOLD_TIME)
	else:
		hold = maxf(0.0, hold - delta * 1.6)
	# One computed value each frame, never a running maximum: the lantern is dark
	# before it is paid, warms as the hand holds, and cools when the hand leaves.
	if is_instance_valid(ember):
		var warm := ember.material_override as StandardMaterial3D
		if warm != null:
			warm.emission_enabled = true
			warm.emission = Color("#ffe6a6")
			warm.emission_energy_multiplier = ember_base + breathe * near * 0.25 + hold * 2.4
	if is_instance_valid(glow):
		glow.light_energy = breathe * near * 0.12 + hold * 1.15
	if hold >= 1.0:
		_pay()


func _pay() -> void:
	if paid:
		return
	paid = true
	hold = 1.0
	game.progress.story["meadow-return-lit"] = true
	# 637: mark it here and flush on a later frame (see _process); a quit
	# before that flush still writes it in _exit_tree.
	save_marked_usec = Time.get_ticks_usec()
	save_due = 2
	_apply_lit()
	if is_instance_valid(game.sound):
		game.sound.effect("coin")
	# The flame leaves the post and crosses to the sleeper. The child watches
	# their light travel; the sleeper wakes where it lands.
	if is_instance_valid(mote) and is_instance_valid(star_lantern) and star_lantern.next_wants.get_child_count() > 0:
		sleeper = star_lantern.next_wants.get_child(0) as Node3D
	payoff.emit()
	game._record(PAY_LINE)
	if not is_instance_valid(sleeper) or (is_instance_valid(explorer) and explorer.reduced_motion):
		_arrive()
		return
	mote.scale = Vector3(2.2, 2.2, 2.2)
	mote.global_position = global_position + Vector3(0.58, 1.78, 0)
	waking = true
	flight = 0.0


func _exit_tree() -> void:
	if save_due >= 0 and is_instance_valid(game):
		save_due = -1
		game.progress.write()


func _flight_step(delta: float) -> void:
	if not is_instance_valid(mote) or not is_instance_valid(sleeper):
		_arrive()
		return
	flight = minf(1.0, flight + delta / FLIGHT_TIME)
	var start := global_position + Vector3(0.58, 1.78, 0)
	var end := sleeper.global_position
	var eased := flight * flight * (3.0 - 2.0 * flight)
	mote.global_position = start.lerp(end, eased) + Vector3(0, sin(flight * PI) * 5.0, 0)
	# One size for the whole flight, set when it leaves: rescaling every frame
	# churns the instance data for 1.8 seconds and cost a 23 ms frame in one run.
	mote.rotate_y(delta * 2.0)
	if flight >= 1.0:
		_arrive()


func _arrive() -> void:
	waking = false
	flight = 1.0
	if is_instance_valid(mote):
		mote.scale = Vector3(0.001, 0.001, 0.001)
	if is_instance_valid(star_lantern):
		star_lantern.light_next_want(0, true)
	if is_instance_valid(game.sound):
		game.sound.effect("restore")
	if is_instance_valid(game.island) and is_instance_valid(game.island.honey):
		game.island.honey.cheer(1.6)
	# The light moved: the post keeps a soft ember, not the full flame. The soft
	# material was built at setup; allocating it here put it on the arrival frame.
	if is_instance_valid(paper) and is_instance_valid(paper_soft):
		paper.material_override = paper_soft
	if is_instance_valid(glow):
		glow.light_energy = 0.45


func _set_target(enabled: bool) -> void:
	if enabled and not is_instance_valid(target):
		target = ZapTarget.new(Vector3(1.9, 2.2, 1.9))
		add_child(target)
		target.position = Vector3(0.58, 1.80, 0)
		# `zapped` is deliberately not connected: a tap sparkles and does
		# nothing. _hold_step owns the payment.
	elif not enabled and is_instance_valid(target):
		target.queue_free()
		target = null


func _apply_lit() -> void:
	if is_instance_valid(paper):
		var warm := paper.material_override.duplicate() as StandardMaterial3D
		warm.albedo_color = Color("#ffd08a")
		warm.emission_enabled = true
		warm.emission = Color("#ffb968")
		# Warm paper, not a white ball: 1.3 clipped the whole globe to paper-white
		# at four metres, which read as a lamp-shaped hole in the frame.
		warm.emission_energy_multiplier = 0.55
		paper.material_override = warm
	if is_instance_valid(ember):
		var heart := ember.material_override.duplicate() as StandardMaterial3D
		heart.albedo_color = Color("#fff0bd")
		heart.emission_enabled = true
		heart.emission = Color("#ffe6a6")
		heart.emission_energy_multiplier = 1.6
		ember.material_override = heart
	if is_instance_valid(glow):
		glow.light_energy = 0.85
	if is_instance_valid(spark):
		spark.scale = Vector3(0.001, 0.001, 0.001)
	if is_instance_valid(target):
		target.queue_free()
		target = null
