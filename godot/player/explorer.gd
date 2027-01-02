class_name Explorer
extends CharacterBody3D

signal narration_requested
signal pause_requested
signal target_changed(target: ZapTarget)
signal tool_changed(is_whisk: bool)
signal codex_requested
## A tap or press that is not on a control: advance the line that is up.
signal advance_requested
signal zap_fired
signal jumped
signal landed
signal wall_touched(normal: Vector3)
## One pull-up over a stone lip: the only way onto a ledge that is higher
## than a jump's feet height.
signal pulled_up
## A leaf pad threw the child. The game answers with a boing.
signal bounced(pad_name: String)
## The wind column caught the glide, or let it go.
signal wind_caught
signal wind_released
signal view_changed(third_person: bool)
## The sail opened, and closed again. The wind loop starts and stops with these,
## so the sound cannot outlive the move.
signal glide_started
signal glide_ended
## The first time she is in the air with room to glide and has not used it yet.
## The HUD answers with one short line, once; the world never asks twice.
signal glide_hint
## 689a: a fall with room while the hands are full (a carried lesson stone, the
## carried lantern or a beat). One short line, on a cooldown; it never spends
## the one-time glide hint, which is not saved.
signal glide_blocked_hint
## 287: the leaf gun's second action left it, a wind puff. `lifted` is true when
## the puff also gave the child her one lift for this air time. 316 adds `found`,
## how many things the puff moved, so the world can answer a hit and a miss with
## two different sounds instead of the same gust twice.
signal puffed(lifted: bool, found: int)

## Radians a single mouse pixel asks the look chain for, before the comfort
## sensitivity is applied. One shipped value: a probe that aims by injecting
## pixels reads it through `look_gain_per_pixel()` rather than restating it, so
## a probe measures what ships (piece 247).
const LOOK_STEP := 0.0027
## 606: the comfort slider's 594 default (2.0) and range were set for the mouse.
## The pad stick and the touch drag share `_look()`, so the same slider doubled
## them too: full stick went 2.1 -> 4.2 rad/s and a touch drag 0.005 -> 0.010
## rad/canvas px. These call-site scales put the 2.0 default back at the old
## rates (full stick 2.1 rad/s, inside the 2-3 rad/s comfort band; touch 0.005
## rad/canvas px) while the slider still scales every input and the mouse keeps
## its 594 gain (2.0 -> 0.2785 deg/px in a 1280x720 window).
const PAD_LOOK_SCALE := 0.5
const TOUCH_LOOK_SCALE := 0.5
## The look input's own limit, and now the aim ray's too. Before piece 253 the
## input ran to 1.32 while the aim ray and the chase offset stopped at 0.9, so
## the top 0.42 rad of the child's look pointed the ray at nothing and the view
## rose no further than 0.50.
const LOOK_PITCH_LIMIT := 1.32
## The chase camera's orbit stops here. Past it the offset would swing the
## camera in front of her, and the ground cast already holds it at head height.
## The view itself follows `look_pitch` above this (see _update_chase_camera).
const CHASE_ORBIT_LIMIT := 0.9
## What the aim ray and the aim assist both reach. The tallest interaction is
## the golden bud, 16.2 m up: the old 12 m ray stopped 3 m short of it at every
## stance, whatever the pitch (piece 253).
const AIM_REACH := 16.0
## 491: how far past the head along the camera line the third-person shot ray
## starts, so the cast does not begin inside the child and still reaches
## AIM_REACH beyond the head.
const AIM_PAST_HEAD := 0.45
## 545: one press tolerance window, shared by every click (page pickups, Stage
## and chest clicks, book and card opens). A press made while no target is under
## the reticle is kept this long, so it still counts when the reticle lands; a
## target stays clickable this long after it leaves the reticle, so a press a
## moment late still counts. A press never repeats: it fires at most one target,
## once.
const ZAP_TOLERANCE := 0.30

@onready var camera: Camera3D = $Camera
@onready var blaster: Node3D = $Camera/Blaster
@onready var aim: RayCast3D = $Camera/Aim
@onready var body: Node3D = $PlayerBody
var body_player: AnimationPlayer
var body_skeleton: Skeleton3D
var third_person := true
var look_pitch := 0.0
var current_clip := ""
## The clip actually playing: the hold twin when a tool is in the hand.
var current_playing := ""
## QA only: the body is frozen on a test pose and the state machine stays off it.
var qa_hold_pose := false
var land_timer := 0.0
var interact_timer := 0.0
var camera_blocked := false
var camera_distance := 4.0
## 489: smoothed boom extension (0..1 of the wanted arm) and body hide hysteresis.
var _cam_safe := 1.0
var _body_close := false
var _chase_started := false
var _cam_sphere: SphereShape3D
var active := false
var touch_mode := false
## 520: drop the first captured-pointer motion event after the pointer is
## grabbed again (pause resume, console close, first Play). The re-capture can
## deliver one big relative delta from where the pointer was (for example the
## off-centre "Keep exploring" button) to the capture point; applying it as
## look swung the view heading on resume (519 D2). Cleared by the first motion.
var look_capture_grace := false
var move_finger := -1
var look_finger := -1
var zap_finger := -1
var thumb := Vector2.ZERO
var current_target: ZapTarget
## 553: the target the on-screen "Click ..." pill names, and the process frame
## it was named on. A press lands on it even when a nearer clickable takes the
## centre ray (the workshop ornament hooks stand in front of the Star Seed).
## 555: the pill's own reach anchor and range, so the named target only wins
## inside the pill's range, in front of the camera and in line of sight.
var prompt_target: ZapTarget
var prompt_target_frame := -100
var prompt_target_anchor := Vector3.ZERO
var prompt_target_range := 0.0
## 555: the named target must sit within this many degrees of the camera
## forward direction (30 deg, cos = 0.8660). 557: it must also sit in front
## of the child, within 60 degrees of the child's own forward (cos = 0.5), so a
## target behind the child's back never wins just because the chase camera,
## 4 m behind the child, happens to see it. A line-of-sight blocker is ignored
## only when it is explicitly marked small scenery (group NAMED_SMALL_GROUP)
## or is a clickable target (ZapTarget): an unmarked solid always blocks.
const NAMED_PROMPT_COS := 0.8660254
const NAMED_CHILD_FACING_COS := 0.5
const NAMED_SMALL_GROUP := "named_small_scenery"
## 491 / 647c: third-person shot point. `aim_point` is where the shot ray from
## the child's head lands, aimed at the point the reticle is on (a target, a
## blocking surface, or the range end); `aim_hit_valid` says the ray hit
## something, `aim_blocked` says a non-target surface stopped it before the look
## point 16 m out, and `aim_locked` is the clear reticle state (a target is
## under the dot and nothing blocks it).
var aim_point := Vector3.ZERO
var aim_hit_valid := false
var aim_blocked := false
var aim_locked := false
## 491: point on the child's look ray the chase camera aims at (the head-look
## raycast result or its 16 m end), so the camera turns with the look input.
var aim_focus_point := Vector3.ZERO
var pending_zap := false
## 545: seconds left on a kept press that has no target yet, and seconds left on
## the last target under the reticle after it left.
var zap_buffer := 0.0
var zap_reach_target: ZapTarget
var zap_reach_left := 0.0
## True on the tick a press lands on the target that just left the reticle, so
## the hit sound still plays for it.
var zap_grace_fired := false
var pending_jump := false
var recoil := 0.0
var whisk: Node3D
var fan: Node3D
var using_whisk := false
var sensitivity := 1.0
var reduced_motion := false
var aim_assist := true
var rainbow := false
var jump_buffer := 0.0
var floor_grace := 0.0
var coyote := 0.0
var head_bob := 0.0
var landing_dip := 0.0
var was_grounded := false
var look_velocity := Vector2.ZERO
# QA can restore the look chain when the real window loses mouse capture. The
# injected motion then travels through the same _look() path as a captured
# mouse instead of writing rotation from the harness.
var qa_look_input := false
var jump_hold := false
var jump_finger := -1
## 340: hold-to-crouch. The state is only true on the floor; the blend eases
## the body down in 0.12 s and back up in the same short beat. `crouch_finger`
## holds the touch button under a finger, like `jump_finger`.
var crouching := false
var crouch_blend := 0.0
var crouch_finger := -1
var whisk_swing := 0.0
var whisk_particles: CPUParticles3D
var hit_burst: CPUParticles3D
var dust: CPUParticles3D
var body_base_scale := Vector3.ONE
## The same Starbolt the first-person camera holds, carried by the child's right
## hand so the tool reads from behind. Empty in first person, where the view
## model takes over; the two are never both on screen.
var held_blaster: Node3D
var held_whisk: Node3D
var held_blaster_bone: BoneAttachment3D
## The hand bone's pose is not final until the first animation frame, so the
## props are seated on the frame after the body starts playing.
var held_placed := false
var land_squash := 0.0
var stride := 0.0
var turn_rate := 0.0
var turn_cooldown := 0.0
var prev_yaw := 0.0
# Counts rumble starts so the probes can prove the calls happened without a
# pad attached; the pad itself is silent in the harness.
var rumble_events := 0
# Land rumbles only, so one land can be asked for exactly one.
var land_rumbles := 0
# A land rumbles only when a jump came before it; the spawn settle has none.
var jumped_since_land := false
# Counts dust puffs for the same reason.
var puff_events := 0
var muzzle: Node3D
var muzzle_glow: MeshInstance3D
var blaster_home := Vector3(0.42, -0.36, -0.92)
var blaster_rest_yaw := -0.279
## 435: the Leafwhisk view model's rest place, plus the smoothed first-person
## answer to a jump, a fall and the sail, so both tools move with the move.
var whisk_home := Vector3(0.52, -0.41, -0.79)
var whisk_rest_yaw := 0.48
var view_lag := 0.0
var view_sail := 0.0
## 435: the seat of each held prop in hand.R bone space, kept so the prop can be
## written back with the body's crouch/land squash removed.
var held_seat := {}
var look_sway := Vector2.ZERO
var fov_kick := 0.0
var fun_kick := 0.0
## A slow widening the world can ask for at a vista, on top of the walk and fun
## kicks. It lives here because this is the only place that writes `camera.fov`;
## anything else that tweened the camera directly would be overwritten each frame.
var vista_kick := 0.0
var vista_target := 0.0
var vista_hold := 0.0
var vista_rate := 5.0
var camera_lead_yaw := 0.0
var wall_cooldown := 0.0
var grab_grace := 0.0
## Read once. The loop stays free of environment lookups; QA may set it directly.
var ledge_catch := OS.get_environment("STARLIGHT_QA_NO_LEDGE") != "1"
var ledge_log := OS.get_environment("STARLIGHT_QA_LEDGE_LOG") == "1"
var grab_state := 0
var grab_t := 0.0
var grab_from := Vector3.ZERO
var grab_rise := 0.0
var grab_shelf: Node3D = null
var last_jump_usec := 0
var grab_latency_ms := -1.0
var gliding := false
## The sail in her free hand: built once, shown only while gliding.
var sail: Node3D
## The bone the sail is held by; only its position is read, so the sail can stay
## upright while the arm swings out in the glide pose.
var sail_hand := -1
## Counts sail openings so a probe can prove the move ran without a picture.
var glide_starts := 0
## Set by the world while a beat owns her hands: the carried lantern, a travel
## veil, or anything that already deactivates her. The sail stays furled.
var glide_blocked := false
## The one-time hint has been given. Once a session, not once a fall.
var glide_hinted := false
## 689a: cooldown of the hands-full hint, seconds.
var glide_blocked_hint_cool := 0.0
var was_gliding := false
## The wind: one force on top of the glide, never a retune of it.
var in_wind := false
var wind_catches := 0
var wind_releases := 0
## Leaf pads. `pad_launch_y` and `pad_peak_y` are what the probes read to quote
## the launch height; `last_bounce_height` is the last full flight.
var pad_launches := 0
var pad_launch_y := 0.0
var pad_peak_y := 0.0
var last_bounce_height := 0.0
## The launch camera: a dip then a rise, driven as a damped spring so it can
## never snap. Metres, added to the eye and to the chase camera's head.
var pad_bob := 0.0
var pad_bob_v := 0.0
## True from a pad launch until she touches the floor: the jump-cut looks at the
## jump button, and a pad must not be cut short by a child who let go.
var spring_air := false
## The horizontal speed a shelf pad's arc carries while she flies. Zero for a
## straight-up pad, so only an aimed pad changes how the air treats her.
var pad_carry := Vector3.ZERO
var glide_time := 0.0
## 686: seconds of glide used since the last landing or pad launch, and true
## once the leaf is closed for this air time (release, the limit, or a beat).
var glide_held := 0.0
var glide_spent := false
## 686: the flat leaf under her feet and the one-MultiMesh mote trail.
var glide_leaf: Node3D
var glide_motes: MultiMeshInstance3D
var _glide_leaf_t := 0.0
## 287: the puff. One button, one gust in front of her, and — only in the air
## and only once per air time — one short lift. `puff_air_used` is cleared by
## the floor and by nothing else, so a jump buys exactly one lift.
var pending_puff := false
var puff_air_used := false
## Counts wind puffs, not the dust `puff_events` already counts.
var wind_puffs := 0
var puff_lifts := 0
var wind: WindPuff
const PUFF_LIFT_SPEED := 5.6
var feedback_events := 0
## 331: a short camera beat for the relight/portal moment. It keeps the child
## active (so the world keeps ticking) but ignores movement, jump and zap and
## eases yaw/pitch onto the lantern; reduced motion skips it entirely.
var beat_look_time := 0.0
var beat_look_target := Vector3.ZERO
var beat_look_starts := 0
var beat_look_ends := 0
var camera_push := Vector3.ZERO
var _camera_probe: SphereShape3D
## Movement targets, kept here so the feel harness and the game cannot drift.
## 6.8 m/s is a run a child can steer, not a walk. 629: 58 m/s^2 took 0.117 s
## and 0.451 m to reach 90% of it; 78 takes 0.083 s and 0.325 m (qa_629_movement).
## 630: GROUND_FRICTION 62 -> 110 takes the stop from 0.117 s and 0.318 m to
## 0.067 s and 0.157 m (4 physics frames at 60 Hz), the same top speed, start
## ramp, jump, gravity, glide and air steering. The earlier 72/80/88/95 trials
## failed qa_third_person's Falls ledge camera check; 630 traced that to the camera
## not updating during the grab (it rode the snapped body through rock) and
## fixed it in _begin_grab / _physics_process, not in the check.
const WALK_SPEED := 6.8
## 340: crouch. Slightly slower walk (0.70x), a visibly lower body (0.62x tall,
## 1.10x wide) blended over 0.12 s, and a 0.45 m lower first-person eye. No new
## movement physics: acceleration, friction, jump and glide are unchanged.
const CROUCH_SPEED_MULT := 0.70
const CROUCH_BLEND_TIME := 0.12
const CROUCH_SCALE_Y := 0.62
const CROUCH_SCALE_WIDE := 1.10
const CROUCH_EYE_DROP := 0.45
## 435: the grab clip is 0.267 s; the hang lasts it whole so the pull-up never
## blends in from a half-raised arm.
const GRAB_MIN_HANG := 0.28
const GROUND_ACCEL := 78.0
const AIR_ACCEL := 34.0
const GROUND_FRICTION := 110.0
const GRAVITY := 16.5
const JUMP_SPEED := 7.4
const JUMP_CUT := 0.55
const APEX_GRAVITY := 0.58
const APEX_WINDOW := 1.25
const COYOTE_TIME := 0.20
const JUMP_BUFFER_TIME := 0.20
const GLIDE_FALL := -1.35
const GLIDE_GRAVITY := 5.2
const GLIDE_CARRY := 7.8
const GLIDE_MIN_AIR := 0.18
## Air steering while the sail is open, a little sharper than the ground's own
## 58 m/s^2 so a child can curve her drift. The rest of the air keeps AIR_ACCEL.
const GLIDE_STEER := 66.0
## How far the ground below has to be, and for how long she has to have been
## airborne, before the one-time hint is worth showing.
const GLIDE_HINT_AIR := 0.30
const GLIDE_HINT_ROOM := 0.90
## 689a: seconds before the hands-full hint may show again.
const GLIDE_BLOCKED_HINT_COOL := 6.0
## 686: the Wind Glide holds a gentle sink and a forward carry for at most
## GLIDE_MAX_TIME seconds of glide per air time. 2.4 s x 7.8 m/s = 18.7 m of
## carry from the apex at most; the arc is measured by tools/qa/qa_glide.gd.
## Release, the limit and landing all close the leaf for the rest of that air
## time. After the limit the ordinary fall takes over.
const GLIDE_MAX_TIME := 2.4
## 686: the leaf under her feet and its leaf motes (one MultiMesh, one draw
## call). Both hidden under reduced motion except the leaf itself.
## 689a: the leaf sits this far ahead of her feet (body local -Z) so the chase
## camera sees it past her body; measured in docs/qa/689a-glide-fix.md.
const GLIDE_LEAF_FORWARD := -0.62
const GLIDE_MOTES := 12
const CAMERA_CLEARANCE := 0.17
## The chase camera: 4 m behind, 1.8 m up, 0.85 m to the side (about 12 deg).
## The side offset is what lets the stride read past the cape and keeps the
## reticle off the child's head.
const CAM_DISTANCE := 4.0
const CAM_HEIGHT := 1.8
const CAM_SIDE := 0.85
const CAM_MIN_BODY := 1.1
## 508: layer 8 (bit 128) holds camera-only occluders: the bridge parapets and
## the tall reed clumps. The child walks through them (her body mask is layer
## 1); the chase sphere cast below sees them too and pulls the camera in.
const CAMERA_OCCLUDER_LAYER := 128
## 735/737: layer-1 solids the walking body still hits but the chase arm cast
## and eye camera ignore (the six Hollow moon stones). The boom stays open where
## it only passes near a stone; a sightline rule (chase_camera_stone_fraction)
## still stops it on the near side of a stone that would sit between the camera
## and the child. The stones stay solid for feet and for the aim ray.
const CAMERA_IGNORED_GROUP := "camera_ignored_solids"
## 735/737: the inside-box path (below) fires only when the camera forward ray
## hits the visible landmark geometry: the moon orb sphere and its ring orbs
## (metadata set by LandmarkArt on the landmark). 737 replaced the 20-degree
## cone around the invisible box centre, which missed most of the visible moon
## in first person, with this real-geometry ray test. A camera turned away from
## the visible moon fires nothing. INSIDE_FACING_COS is only the fallback cone
## for an opt-in target that carries no visible-geometry metadata.
const INSIDE_FACING_COS := 0.9396926
## 737: ball radius padding for the visible aim spheres, covers an aimed shot
## on the silhouette edge (the lower rim) and float error.
const INSIDE_FACE_MARGIN := 0.05
## 489: the chase arm pulls in at once when scenery crosses the line of sight
## and eases back out over about a second. Before, the push-out snapped back
## in four frames, so turning past a post made the camera bounce in and out.
const CAM_EXTEND_RATE := 3.5


## 526: the Falls pool bank stop lives on its own layer so the walking body
## stops at the water while the aim ray passes over the bank to the props there.
const BANK_LAYER := 16

func _ready() -> void:
	add_to_group("explorer")
	collision_mask |= BANK_LAYER
	_cam_sphere = SphereShape3D.new()
	_cam_sphere.radius = 0.22
	body_player = body.find_child("AnimationPlayer", true, false)
	body_skeleton = body.find_child("Skeleton3D", true, false)
	body_base_scale = body.scale
	prev_yaw = rotation.y
	if body_player != null:
		# A glb carries no loop flag; the sustained states loop here, both the
		# plain clips and their hold twins.
		for clip_name in ["idle", "run", "fall", "glide", "idle_hold", "run_hold", "fall_hold", "glide_hold"]:
			var anim := body_player.get_animation(clip_name)
			if anim != null:
				anim.loop_mode = Animation.LOOP_LINEAR
		body_player.play("idle")
		# 491: the body clip is advanced in _drive_body, then the idle aim pose
		# is written over the right arm. Manual mode keeps the animation from
		# overwriting that arm pose later in the frame.
		body_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	# 491 / 647c: the third-person aim ray starts at the child's head and must
	# never hit the child's own walking capsule.
	aim.add_exception(self)
	_build_held_blaster()
	_build_sail()
	_build_glide_leaf()
	wind = WindPuff.new()
	wind.name = "WindPuff"
	add_child(wind)
	_apply_view()
	_camera_probe = SphereShape3D.new()
	_camera_probe.radius = CAMERA_CLEARANCE
	floor_snap_length = 0.45
	floor_max_angle = deg_to_rad(52.0)
	floor_constant_speed = true
	# 637: a touchscreen Windows host boots in keyboard and mouse, not touch mode.
	# Touch controls turn on with the first real touch and turn off again with
	# the first key or pad press, so the active device follows the child.
	touch_mode = OS.has_feature("mobile")
	whisk = load("res://assets/models/leafwhisk.glb").instantiate()
	camera.add_child(whisk)
	whisk_home = Vector3(0.52, -0.41, -0.79)
	whisk_rest_yaw = 0.48
	whisk.position = whisk_home
	whisk.rotation.y = whisk_rest_yaw
	whisk.hide()
	fan = whisk.find_child("IntakeFan", true, false)
	whisk_particles = CPUParticles3D.new()
	whisk_particles.amount = 22
	whisk_particles.lifetime = 0.55
	whisk_particles.local_coords = false
	whisk_particles.direction = Vector3(0, 0, -1)
	whisk_particles.spread = 18.0
	whisk_particles.initial_velocity_min = 1.2
	whisk_particles.initial_velocity_max = 2.8
	whisk_particles.gravity = Vector3.ZERO
	whisk_particles.scale_amount_min = 0.35
	whisk_particles.scale_amount_max = 0.85
	whisk_particles.color = Color("#d9fff2")
	var mote := SphereMesh.new()
	mote.radius = 0.035
	mote.height = 0.07
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#e9fff6"), 1.5)
	whisk_particles.mesh = mote
	_build_hit_burst()
	whisk_particles.emitting = false
	whisk.add_child(whisk_particles)
	whisk_particles.position = Vector3(0, 0, -0.55)
	# The Starbolt model used to be hidden at boot and never shown, so every zap
	# came out of empty air. Keep the authored model on screen for the whole run
	# and dress its muzzle with an unshaded spark that reads on every island.
	blaster_home = blaster.position
	blaster_rest_yaw = blaster.rotation.y
	for part: Node in blaster.find_children("*", "MeshInstance3D", true, false):
		var mesh := part as MeshInstance3D
		if mesh != null:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	muzzle = Node3D.new()
	muzzle.name = "Muzzle"
	blaster.add_child(muzzle)
	# Sit the spark just past the muzzle ring (z -0.60) so it reads as a live
	# emitter instead of hiding inside the model's mouth.
	muzzle.position = Vector3(0, 0.005, -0.71)
	muzzle_glow = Scenery.orb(muzzle, 0.072, Vector3.ZERO, Scenery.material(Color("#ffe6a1"), 2.4))
	muzzle_glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	muzzle_glow.scale = Vector3.ONE * 0.72
	# The authored body is cream, which can disappear against sunlit grass. A
	# thin aqua emitter ring at the muzzle gives the held tool a readable
	# silhouette without repainting the model.
	var muzzle_ring := Scenery.ring(blaster, 0.118, 0.026, Vector3(0, 0.005, -0.655), Scenery.material(Color("#7dfff0"), 1.8))
	muzzle_ring.name = "MuzzleRing"
	muzzle_ring.rotation.x = PI * 0.5
	muzzle_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A child-sized toy blaster carried by the right hand. It rides the `hand.R`
## bone, so the run, jump, land, glide, grab and interact clips carry it with no
## hand animation of its own. Authored for the first-person eye at 0.64 scale
## (0.56 m long); at 0.50 in a 1.65 m child's mitten it is 0.44 m, a toy the
## size of the child's forearm.
func _build_held_blaster() -> void:
	if body_skeleton == null or body_skeleton.find_bone("hand.R") < 0:
		push_warning("Explorer: no hand.R bone, the child cannot hold the Starbolt")
		return
	held_blaster_bone = BoneAttachment3D.new()
	held_blaster_bone.name = "HeldToolBone"
	held_blaster_bone.bone_name = "hand.R"
	body_skeleton.add_child(held_blaster_bone)
	held_blaster = load("res://assets/models/blaster.glb").instantiate()
	held_blaster.name = "HeldBlaster"
	held_blaster_bone.add_child(held_blaster)
	held_blaster.scale = Vector3.ONE * 0.62
	for part: Node in held_blaster.find_children("*", "MeshInstance3D", true, false):
		var mesh := part as MeshInstance3D
		if mesh != null:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	held_blaster.visible = false
	# The Leafwhisk is the second tool the child can hold. It rides the same bone
	# and the same seat, so switching tools swaps one prop for the other in place.
	held_whisk = load("res://assets/models/leafwhisk.glb").instantiate()
	held_whisk.name = "HeldWhisk"
	held_blaster_bone.add_child(held_whisk)
	held_whisk.scale = Vector3.ONE * 0.52
	for part: Node in held_whisk.find_children("*", "MeshInstance3D", true, false):
		var mesh := part as MeshInstance3D
		if mesh != null:
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	held_whisk.visible = false


## The sail rides the free left hand, so the Starbolt in the right hand stays in
## her grip. It is a paper boat's sail on a short stick: three primitives, three
## shared materials, no texture and no new animation file. It is hidden on every
## frame she is not gliding, so a walk, a jump and a landing cost nothing.
func _build_sail() -> void:
	if body_skeleton == null or body_skeleton.find_bone("hand.L") < 0:
		push_warning("Explorer: no hand.L bone, the child cannot hold the sail")
		return
	sail_hand = body_skeleton.find_bone("hand.L")
	sail = PaperSail.new()
	add_child(sail)
	sail.visible = false


## One place for everything the move looks like: the sail's visibility, the
## body's lean, and the bank into the steer. Visibility is written in the same
## physics frame the state changes, so the sail is gone the frame the glide ends.
func _set_glide_look(delta: float) -> void:
	var on := gliding and active
	if gliding != was_gliding:
		was_gliding = gliding
		if gliding:
			glide_starts += 1
			glide_started.emit()
		else:
			glide_ended.emit()
	if is_instance_valid(sail):
		# 435: the sail is the third-person prop in her visible left hand; in
		# first person the body is hidden, so the sail must not float alone.
		sail.visible = on and third_person
		if sail.visible and sail_hand >= 0 and body_skeleton != null:
			# Seated at the hand, held upright: a mast that lay along the swinging
			# arm would read as a wing, not a sail.
			sail.global_position = body_skeleton.global_transform * body_skeleton.get_bone_global_pose(sail_hand).origin
			# Turned a third of a right angle off her own heading so the chase camera,
			# which sits behind her, sees the paper and not only its edge.
			sail.global_basis = Basis(Vector3.UP, rotation.y + 0.55) * Basis(Vector3.RIGHT, -0.20)
	_update_glide_leaf(on, delta)
	if not is_instance_valid(body):
		return
	# The fall pose is the clip; this is the shape it is held in. The lean is
	# small enough that the chase camera's aim does not change, and the bank is
	# read from the sideways speed so a turn curves the whole child.
	# 686: reduced motion keeps the glide (same sink, same carry) with no lean
	# and no bank, so the body and the camera stay level.
	var lean := -0.24 if on and not reduced_motion else 0.0
	var bank := clampf(-velocity.dot(basis.x) * 0.055, -0.42, 0.42) if on and not reduced_motion else 0.0
	var k := 1.0 - exp(-delta * (7.0 if on else 12.0))
	body.rotation.x = lerp_angle(body.rotation.x, lean, k)
	body.rotation.z = lerp_angle(body.rotation.z, bank, k)


## Where the fist closes on each prop, in the prop's own space, and how far down
## the fingers that point sits. The prop's -Z is its forward (the blaster's
## muzzle, the whisk's brush).
## Per tool: the grip point in the prop's own space, the prop-local direction
## that should run out along the fingers, and a roll about that axis.
const GRIP_TABLE := {
	"blaster": [Vector3(0.0, -0.17, 0.0), Vector3(0.0, 0.0, -1.0), 0.0],
	"whisk": [Vector3(0.0, -0.16, 0.0), Vector3(0.0, 1.0, 0.0), 0.0],
}
const HAND_GRIP_DEPTH := 0.04


## Seat both props in the mitten. The old seat put them at a point in the body's
## own frame, 0.31 m from the hand bone, so the tool hung in the air while the
## arm swung. This seat is written once in the hand bone's own space: the grip
## point lands 0.04 m from the bone origin, inside the fist, and the prop's own
## outward axis is turned onto the hand's down-the-fingers axis, which is the
## forearm axis.
func _seat_held_tools() -> void:
	if held_blaster_bone == null or body_skeleton == null:
		return
	if body_skeleton.find_bone("hand.R") < 0:
		return
	# Bone space: X crosses the palm, Y runs from the wrist down the fingers,
	# Z is the palm's back. Each prop's own outward axis is turned onto +Y, so
	# the tool runs along the forearm, and its grip point is pinned a fist's
	# depth down that axis.
	_seat_one(held_blaster, "blaster")
	_seat_one(held_whisk, "whisk")
	held_placed = true


func _seat_one(prop: Node3D, tool: String) -> void:
	if prop == null or not GRIP_TABLE.has(tool):
		return
	var row: Array = GRIP_TABLE[tool]
	var grip: Vector3 = row[0]
	var axis: Vector3 = row[1]
	var roll: float = row[2]
	var keep: float = prop.scale.x
	var basis := Basis(Quaternion(axis.normalized(), Vector3.UP))
	if not is_zero_approx(roll):
		basis = Basis(Vector3.UP, roll) * basis
	var seat := Transform3D(basis * keep, Vector3(0.0, HAND_GRIP_DEPTH, 0.0) - basis * (grip * keep))
	prop.transform = seat
	held_seat[tool] = seat


## 435: the body squashes for a crouch and a landing. A prop parented under a
## body with a non-uniform scale inherits that squash (the Starbolt read 0.68 x
## 0.49 x 0.61 m in a full crouch), so the tool flattens with the child. Rewrite
## each held prop from the hand bone with the body scale removed: the tool keeps
## its own rigid size and still rides the animated hand.
func _keep_tools_rigid() -> void:
	if body_skeleton == null or held_seat.is_empty():
		return
	var hand_bone := body_skeleton.find_bone("hand.R")
	if hand_bone < 0:
		return
	var socket: Transform3D = body_skeleton.global_transform * body_skeleton.get_bone_global_pose(hand_bone)
	var rigid := socket.basis.orthonormalized()
	var origin := socket.origin
	for tool in ["blaster", "whisk"]:
		if not held_seat.has(tool):
			continue
		var prop: Node3D = held_whisk if tool == "whisk" else held_blaster
		if not is_instance_valid(prop):
			continue
		var seat: Transform3D = held_seat[tool]
		prop.global_transform = Transform3D(rigid * seat.basis, origin + rigid * seat.origin)
	# 491: in third person the held tool points where the shot goes: its
	# muzzle axis turns onto the camera aim point while its grip stays in the
	# palm, so the model and the bolt agree even when the arm clip swings.
	if third_person and active:
		_aim_held_tool()


## 491: turn the active third-person prop about its grip so its forward (-Z,
## the muzzle axis) points at the camera aim point. The grip point stays exactly
## in the mitten (qa_435 grip), the size stays rigid (qa_435 crouch), and the
## body clips keep their motion.
func _aim_held_tool() -> void:
	var tool := "whisk" if using_whisk else "blaster"
	if not held_seat.has(tool):
		return
	var prop: Node3D = held_whisk if tool == "whisk" else held_blaster
	if not is_instance_valid(prop):
		return
	var row: Array = GRIP_TABLE[tool]
	var grip_local: Vector3 = row[0]
	var grip_world: Vector3 = prop.global_transform * grip_local
	if aim_point.distance_squared_to(grip_world) < 0.04:
		return
	# The grip sits below the barrel, so pointing the grip-to-aim line along the
	# prop axis leaves the muzzle a few degrees off. Turn about the grip so the
	# muzzle point itself points at the aim point (three passes converge).
	var muzzle_local := Vector3(0.0, 0.0, -0.55) if tool == "whisk" else Vector3(0.0, 0.005, -0.71)
	var keep: float = (held_seat[tool] as Transform3D).basis.get_scale().x
	var forward := (aim_point - grip_world).normalized()
	var orient := Basis.looking_at(forward, Vector3.UP)
	var new_basis := orient * Basis.from_scale(Vector3(keep, keep, keep))
	for _pass in 3:
		var muzzle_world := grip_world + new_basis * (muzzle_local - grip_local)
		var to_aim := aim_point - muzzle_world
		if to_aim.length_squared() < 0.0001:
			break
		orient = Basis.looking_at(to_aim.normalized(), Vector3.UP)
		new_basis = orient * Basis.from_scale(Vector3(keep, keep, keep))
	prop.global_transform = Transform3D(new_basis, grip_world - new_basis * grip_local)


## 491: bring the right arm onto the shot line while the child stands in third
## person. The idle clip stays the base pose; the shoulder turns so the arm
## (elbow bend and all) points at the camera aim point, and the hand then holds
## the tool there. Run, jump, glide and grab keep their authored swing so the
## walk and air poses are untouched (qa_435 right-arm swing and reach).
func _aim_right_arm() -> void:
	if body_skeleton == null or aim_point == Vector3.ZERO:
		return
	var upper := body_skeleton.find_bone("upper_arm.R")
	var hand := body_skeleton.find_bone("hand.R")
	if upper < 0 or hand < 0:
		return
	var skel_inv := body_skeleton.global_transform.affine_inverse()
	var target := skel_inv * aim_point
	var shoulder: Vector3 = body_skeleton.get_bone_global_pose(upper).origin
	var hand_at: Vector3 = body_skeleton.get_bone_global_pose(hand).origin
	var to_hand := hand_at - shoulder
	var to_target := target - shoulder
	if to_hand.length() < 0.01 or to_target.length() < 0.08:
		return
	var delta := Quaternion(to_hand.normalized(), to_target.normalized())
	var upper_global := body_skeleton.get_bone_global_pose(upper)
	var wanted := Transform3D(Basis(delta) * upper_global.basis, upper_global.origin)
	var parent := body_skeleton.get_bone_parent(upper)
	if parent >= 0:
		wanted = body_skeleton.get_bone_global_pose(parent).affine_inverse() * wanted
	body_skeleton.set_bone_pose_rotation(upper, wanted.basis.get_rotation_quaternion())
	if body_skeleton.has_method("force_update_all_bone_transforms"):
		body_skeleton.force_update_all_bone_transforms()


## 599: unchanged since boot means touch on a touch handheld, else keyboard.
var input_device := "keyboard_mouse"
var input_device_seen := false
## 637: the held zap state from each real device, kept apart from the merged
## action state so an emulated mouse click from a touchscreen can never count
## as a held zap and a pad or key hold still counts while touch controls are up.
var zap_key_held := false
var zap_pad_held := false
var zap_mouse_held := false


func set_active(value: bool) -> void:
	active = value
	if not value and was_gliding:
		# The hand is taken (a pause, a menu, a beat): the sail closes and its
		# loop goes with it, on the frame she loses control, not on the frame she
		# gets it back.
		was_gliding = false
		glide_ended.emit()
	gliding = false
	if is_instance_valid(sail):
		sail.visible = false
	_hide_glide_leaf()
	_apply_view()

	var force_visible := OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") == "1"
	var wanted_mode: int = Input.MOUSE_MODE_CAPTURED if value and not touch_mode and not force_visible else Input.MOUSE_MODE_VISIBLE
	if wanted_mode == Input.MOUSE_MODE_CAPTURED and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		# 520: every pointer grab (pause card, console close, first Play) gets
		# one free motion event so the re-capture delta never turns the view.
		look_capture_grace = true
	Input.mouse_mode = wanted_mode
	move_finger = -1
	look_finger = -1
	zap_finger = -1
	zap_key_held = false
	zap_pad_held = false
	zap_mouse_held = false
	jump_finger = -1
	crouch_finger = -1
	crouching = false
	crouch_blend = 0.0
	if is_instance_valid(body):
		body.scale = body_base_scale * Vector3(1.0 + 0.065 * land_squash,
			1.0 - 0.13 * land_squash, 1.0 + 0.065 * land_squash)
	thumb = Vector2.ZERO
	pending_zap = false
	zap_buffer = 0.0
	zap_reach_target = null
	zap_reach_left = 0.0
	pending_jump = false
	pending_puff = false
	jump_hold = false
	velocity = Vector3.ZERO


func controls() -> Dictionary:
	var frame := get_viewport().get_visible_rect().size
	return {
		"move": Vector2(92, frame.y - 96),
		"zap": frame - Vector2(78, 100),
		"jump": frame - Vector2(182, 66),
		"replay": Vector2(frame.x - 52, 51),
		"pause": Vector2(frame.x - 135, 51),
		"codex": Vector2(frame.x - 52, 102),
		"tool": frame - Vector2(77, 221),
		"view": frame - Vector2(77, 300),
		"puff": frame - Vector2(168, 178),
		"crouch": frame - Vector2(248, 178),
	}


func _input(event: InputEvent) -> void:
	# 599/637: the device of the most recent real input decides the active
	# input, the HUD words and whether the touch controls are up. Emulated
	# mouse events from a touchscreen (DEVICE_ID_EMULATION) never take
	# ownership: a touch tap or drag stays "touch", and the emulated mouse
	# event can even arrive before its own touch event. A zero-length mouse
	# motion (the pointer recapture the engine sends when a card opens) is not
	# a device change.
	var emulated := event.device == InputEvent.DEVICE_ID_EMULATION
	var was_touch := touch_mode
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		input_device = "touch"
		input_device_seen = true
		touch_mode = true
	elif event is InputEventJoypadButton:
		input_device = "pad"
		input_device_seen = true
		touch_mode = false
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > 0.35:
			input_device = "pad"
			input_device_seen = true
			touch_mode = false
	elif event is InputEventKey:
		input_device = "keyboard_mouse"
		input_device_seen = true
		touch_mode = false
	elif event is InputEventMouseButton:
		if not emulated:
			input_device = "keyboard_mouse"
			input_device_seen = true
			touch_mode = false
	elif event is InputEventMouseMotion:
		if not emulated and (event as InputEventMouseMotion).relative.length_squared() > 0.25:
			input_device = "keyboard_mouse"
			input_device_seen = true
			touch_mode = false
	if not active:
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if Input.mouse_mode != Input.MOUSE_MODE_VISIBLE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif was_touch and not touch_mode:
		# Leaving touch mode in play gives the desktop pointer its capture back,
		# with the same one free motion event a re-capture gets.
		if OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") != "1":
			look_capture_grace = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# 637: the held zap state per real device, so a pad X hold or a key E hold
	# works on a touchscreen host while the touch controls are also on screen.
	if event is InputEventKey and event.is_action("zap"):
		zap_key_held = event.pressed
	elif event is InputEventJoypadButton and event.is_action("zap"):
		zap_pad_held = event.pressed
	elif event is InputEventMouseButton and not emulated and event.is_action("zap"):
		zap_mouse_held = event.pressed
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		_handle_touch(event)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or qa_look_input):
		# 520: the first real motion after the pointer is grabbed again can carry
		# the jump from the old pointer spot to the capture point. Drop that one
		# delta on the real captured path so resume keeps the heading; injected
		# look (qa_look_input) keeps its exact pixel-to-angle gain. A zero-length
		# motion (the engine's own capture reset) does not spend the grace.
		if look_capture_grace:
			if event.relative.length_squared() <= 0.25:
				if not qa_look_input:
					get_viewport().set_input_as_handled()
				return
			look_capture_grace = false
			if not qa_look_input:
				get_viewport().set_input_as_handled()
				return
		_look(event.relative * LOOK_STEP)
	elif event.is_action_pressed("view"):
		toggle_view()
	elif event.is_action_pressed("pause"):
		pause_requested.emit()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("tool"):
		_switch_tool()
	elif event.is_action_pressed("replay"):
		narration_requested.emit()
	elif event.is_action_pressed("codex"):
		codex_requested.emit()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("zap") and not (event is InputEventMouseButton and touch_mode):
		pending_zap = true
	elif event.is_action_pressed("puff"):
		pending_puff = true
	elif event.is_action_pressed("jump"):
		pending_jump = true


func _handle_touch(event: InputEvent) -> void:
	var spots := controls()
	if event is InputEventScreenTouch:
		if not event.pressed:
			if event.index == move_finger:
				move_finger = -1
				thumb = Vector2.ZERO
			if event.index == zap_finger:
				zap_finger = -1
			if event.index == jump_finger:
				jump_finger = -1
				jump_hold = false
			if event.index == crouch_finger:
				crouch_finger = -1
			if event.index == look_finger:
				look_finger = -1
			return
		if event.position.distance_to(spots.zap) < 54 and zap_finger == -1:
			zap_finger = event.index
			pending_zap = true
		elif event.position.distance_to(spots.view) < 34:
			toggle_view()
		elif event.position.distance_to(spots.tool) < 39:
			_switch_tool()
		elif event.position.distance_to(spots.jump) < 42:
			jump_finger = event.index
			jump_hold = true
			pending_jump = true
		elif event.position.distance_to(spots.puff) < 40:
			pending_puff = true
		elif event.position.distance_to(spots.crouch) < 38:
			crouch_finger = event.index
		elif event.position.distance_to(spots.replay) < 38:
			narration_requested.emit()
		elif event.position.distance_to(spots.pause) < 38:
			pause_requested.emit()
		elif event.position.distance_to(spots.codex) < 38:
			codex_requested.emit()
		elif event.position.distance_to(spots.move) < 105 and move_finger == -1:
			move_finger = event.index
			thumb = ((event.position - Vector2(spots.move)) / 56.0).limit_length()
		elif look_finger == -1:
			look_finger = event.index
			advance_requested.emit()
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			thumb = ((event.position - Vector2(spots.move)) / 56.0).limit_length()
		elif event.index == look_finger:
			_look(event.relative * 0.005 * TOUCH_LOOK_SCALE)


func _begin_grab(shelf: Node3D, rise := 0.0) -> void:
	grab_shelf = shelf
	grab_state = 1
	gliding = false
	crouching = false
	crouch_blend = 0.0
	if is_instance_valid(body):
		body.scale = body_base_scale * Vector3(1.0 + 0.065 * land_squash,
			1.0 - 0.13 * land_squash, 1.0 + 0.065 * land_squash)
	grab_t = 0.0
	grab_rise = rise
	grab_from = global_position
	velocity = Vector3.ZERO
	if rise <= 0.0:
		global_position = shelf.hang_point()
	var f: Vector3 = shelf.face
	rotation.y = atan2(-f.x, -f.z)
	# 630: the body now faces the cliff. The chase camera is a child of the body,
	# so without a reset the old boom offset is rotated through the ledge rock and
	# the grab has no camera update. Re-seat the boom on the next chase tick from
	# the cast-safe point instead.
	_chase_started = false
	grab_latency_ms = (Time.get_ticks_usec() - last_jump_usec) / 1000.0 if last_jump_usec > 0 else -1.0
	_rumble(0.16, 0.24, 80)
	if ledge_log:
		print("LEDGE_GRAB at=%s latency_ms=%.1f" % [str(global_position.round()), grab_latency_ms])


## Hang for a heartbeat so the catch is felt, then ease up onto the top.
func _grab(delta: float) -> void:
	grab_t += delta
	if grab_state == 1:
		var hang: Vector3 = grab_shelf.hang_point()
		var span := grab_rise if grab_rise > 0.0 else 0.10
		var catch := clampf(grab_t / span, 0.0, 1.0)
		global_position = grab_from.lerp(hang, catch * catch * (3.0 - 2.0 * catch))
		if catch >= 1.0 and grab_t >= maxf(span + 0.08, GRAB_MIN_HANG):
			grab_state = 2
			grab_t = 0.0
			grab_from = global_position
		return
	var k := clampf(grab_t / 0.42, 0.0, 1.0)
	global_position = grab_from.lerp(grab_shelf.top_point(), k * k * (3.0 - 2.0 * k))
	if k >= 1.0:
		grab_state = 0
		velocity = Vector3.ZERO
		grab_shelf = null
		grab_grace = 0.15
		jump_buffer = 0.0
		pending_jump = false
		landing_dip = -0.03
		fun_feedback(0.5, "land")
		pulled_up.emit()
		if ledge_log:
			print("LEDGE_TOP at=%s" % str(global_position.round()))

func _physics_process(delta: float) -> void:
	if not active:
		return
	if grab_state > 0:
		zap_buffer = 0.0
		_grab(delta)
		_set_glide_look(delta)
		_drive_body(delta)
		# 630: keep the chase camera casting and following while she hangs and
		# climbs, instead of letting it ride the snapped body through the rock.
		if third_person:
			_update_chase_camera(delta)
		return
	var holding_beat := beat_look_time > 0.0
	if holding_beat:
		beat_look_time = maxf(0.0, beat_look_time - delta)
		pending_jump = false
		pending_zap = false
		zap_buffer = 0.0
		pending_puff = false
		jump_hold = false
		jump_buffer = 0.0
		var beat_eye := global_position + Vector3(0, 1.45, 0)
		var to_look := beat_look_target - beat_eye
		if to_look.length_squared() > 0.01:
			var want_yaw := atan2(-to_look.x, -to_look.z)
			var want_pitch := clampf(atan2(to_look.y, Vector2(to_look.x, to_look.z).length()), -0.55, 0.65)
			var ease := 1.0 - exp(-delta * 9.0)
			rotation.y = lerp_angle(rotation.y, want_yaw, ease)
			look_pitch = lerp(look_pitch, want_pitch, ease)
		camera_lead_yaw = lerp(camera_lead_yaw, 0.0, 1.0 - exp(-delta * 12.0))
		if not third_person:
			camera.rotation.x = look_pitch
			camera.rotation.y = camera_lead_yaw
		if beat_look_time <= 0.0:
			beat_look_ends += 1
	var move := Vector2.ZERO
	if not holding_beat:
		move = Input.get_vector("left", "right", "forward", "back") + thumb
		var joy := Input.get_connected_joypads()
		if not joy.is_empty():
			move += _stick(joy[0], JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
			_look(_stick(joy[0], JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y) * delta * 2.1 * PAD_LOOK_SCALE)
		move = move.limit_length()
	var direction := Vector3.ZERO
	if not holding_beat:
		direction = basis * Vector3(move.x, 0, move.y)
	var grounded := is_on_floor()
	var crouch_held := Input.is_action_pressed("crouch") or crouch_finger >= 0
	crouching = grounded and crouch_held and not holding_beat
	# A jump that meets a stone lip pulls the child up. No button of its own:
	# the lip is caught while the child is in the air, which is the moment
	# their hands are already there.
	if not grounded and ledge_catch:
		for shelf in get_tree().get_nodes_in_group("ledge_shelves"):
			if shelf.can_grab(global_position):
				_begin_grab(shelf)
				return
	# The ground keeps its 78 m/s^2 (629) and the plain air its 34; a glide steers
	# a little sharper than a walk so the sail can be curved where it is going.
	var accel := GROUND_ACCEL if grounded else (GLIDE_STEER if gliding else AIR_ACCEL)
	if direction.length_squared() > 0.001:
		var target_speed := WALK_SPEED * (1.12 if gliding else 1.0)
		if crouching:
			target_speed *= CROUCH_SPEED_MULT
		velocity.x = move_toward(velocity.x, direction.x * target_speed, accel * delta)
		velocity.z = move_toward(velocity.z, direction.z * target_speed, accel * delta)
	else:
		var drag := GROUND_FRICTION if grounded else AIR_ACCEL * 0.35
		velocity.x = move_toward(velocity.x, 0.0, drag * delta)
		velocity.z = move_toward(velocity.z, 0.0, drag * delta)
	# A shelf pad's arc carries its own horizontal speed for the whole flight,
	# so the pad lands her where it aimed even with no hands on the controls. It
	# is the pad's throw, not a movement change: it starts at the launch and ends
	# on the landing, and a pad with no aim leaves it at zero.
	if spring_air and pad_carry != Vector3.ZERO:
		velocity.x = pad_carry.x
		velocity.z = pad_carry.z
	coyote = COYOTE_TIME if grounded else maxf(0.0, coyote - delta)
	jump_buffer = JUMP_BUFFER_TIME if pending_jump else maxf(0.0, jump_buffer - delta)
	if not grounded:
		glide_time += delta
		glide_blocked_hint_cool = maxf(0.0, glide_blocked_hint_cool - delta)
		# A beat that takes her hands mid-glide closes the sail there and then; a
		# sail held open over a fall is the one thing this move must never show.
		if glide_blocked:
			gliding = false
		var holding_jump := jump_hold or Input.is_action_pressed("jump")
		# 686: letting go of jump ends the glide, and so does a spent one; the
		# leaf stays closed until she lands (or a pad launches her again).
		if not holding_jump or glide_spent:
			if gliding:
				glide_spent = true
			gliding = false
		var column: Node3D = _wind_at(global_position)
		if column != null and holding_jump and not glide_blocked and velocity.y < column.LIFT_SPEED:
			# The wind outranks the sink while she holds the glide inside it: the
			# same glide climbs at the column's own rate. It stops at the cap,
			# because `contains` is false above it, and the sink resumes there.
			gliding = true
			if not in_wind:
				column.caught()
			velocity.y = move_toward(velocity.y, column.LIFT_SPEED, column.LIFT_ACCEL * delta)
			# The air holds her over the column's own axis instead of carrying
			# her forward out of it. It is gentle: a child who steers still
			# leaves, and the moment she is outside `contains` the lift is gone.
			var to_axis := Vector3(column.position.x - global_position.x, 0.0, column.position.z - global_position.z)
			velocity.x = move_toward(velocity.x, to_axis.x * 1.2, AIR_ACCEL * 0.5 * delta)
			velocity.z = move_toward(velocity.z, to_axis.z * 1.2, AIR_ACCEL * 0.5 * delta)
		elif velocity.y > 0.0 and not holding_jump and not spring_air:
			# 629: letting go of jump while rising cuts the rise (11.18's
			# JUMP_CUT). It used GRAVITY * JUMP_CUT, which softened gravity to
			# 0.55x while released, so a short tap floated higher and longer than
			# a full hold (2.98 m and 1.47 s at 17 ms against 1.75 m and 1.03 s).
			# The cut is the sharper gravity: 1 / JUMP_CUT = 1.82x.
			var cut_apex := APEX_GRAVITY if absf(velocity.y) < APEX_WINDOW else 1.0
			velocity.y -= GRAVITY * cut_apex / JUMP_CUT * delta
		elif velocity.y <= 0.0 and holding_jump and not spring_air and not glide_blocked and glide_time >= GLIDE_MIN_AIR and not glide_spent:
			gliding = true
			velocity.y = move_toward(velocity.y, GLIDE_FALL, GLIDE_GRAVITY * delta)
			_glide_carry(direction, delta)
			# 686: the time limit. Once GLIDE_MAX_TIME is used the leaf folds and
			# the ordinary fall takes over for this air time.
			glide_held += delta
			if glide_held >= GLIDE_MAX_TIME:
				glide_spent = true
		else:
			var apex := APEX_GRAVITY if absf(velocity.y) < APEX_WINDOW else 1.0
			velocity.y -= GRAVITY * apex * delta
		# The one-time hint waits for a real fall with ground under it, so it is
		# not spent on a hop off a kerb or a step off a boulder.
		if not gliding and not glide_hinted and not spring_air and velocity.y < 0.0 \
				and glide_time > GLIDE_HINT_AIR and not glide_blocked:
			var below := _ground_below(global_position)
			if below > -1.0e8 and global_position.y - below > GLIDE_HINT_ROOM:
				glide_hinted = true
				glide_hint.emit()
		# 689a: the same fall with room while the hands are full gets one short
		# line that says why the leaf stays shut. It does not touch glide_hinted.
		if not gliding and glide_blocked and holding_jump and not spring_air and velocity.y < 0.0 \
				and glide_time > GLIDE_HINT_AIR and glide_blocked_hint_cool <= 0.0:
			var below_blocked := _ground_below(global_position)
			if below_blocked > -1.0e8 and global_position.y - below_blocked > GLIDE_HINT_ROOM:
				glide_blocked_hint_cool = GLIDE_BLOCKED_HINT_COOL
				glide_blocked_hint.emit()
		_wind_state(column != null and gliding and not grounded)
	if grounded:
		_wind_state(false)
	grab_grace = maxf(grab_grace - delta, 0.0)
	if jump_buffer > 0.0 and grab_grace <= 0.0 and (grounded or coyote > 0.0):
		last_jump_usec = Time.get_ticks_usec()
		# Pressing jump at a stone lip is a catch on that press, not a jump that
		# happens to pass the lip later. The rise into the hang is part of the
		# catch, so the answer to the child is the same frame.
		if grab_state == 0 and ledge_catch:
			for shelf in get_tree().get_nodes_in_group("ledge_shelves"):
				if shelf.can_reach(global_position):
					_begin_grab(shelf, 0.24)
					jump_buffer = 0.0
					pending_jump = false
					# 630: the grab tick returns early; put the chase camera on the
					# cast-safe point now so it never rides the snapped body into rock.
					if third_person:
						_update_chase_camera(delta)
					return
		velocity.y = JUMP_SPEED
		crouching = false
		jump_buffer = 0.0
		coyote = 0.0
		gliding = false
		glide_time = 0.0
		landing_dip = -0.045
		jumped_since_land = true
		jumped.emit()
	pending_jump = false
	if pending_puff:
		pending_puff = false
		_wind_blast()
	var fall_speed := velocity.y
	var was_floor := is_on_floor()
	move_and_slide()
	if not is_on_floor():
		pad_peak_y = maxf(pad_peak_y, global_position.y)
	was_grounded = is_on_floor()
	# 435: a glide reaches the floor at 1.35 m/s, under the 2.0 m/s a hard landing
	# needs, so a held sail used to touch down with no land clip, dip, squash, dust
	# or sound. A touchdown from the glide is a real landing and gets the soft set.
	var glide_touchdown := gliding and was_grounded and not was_floor
	# Any landing furles the sail. A glide reaches the floor at 1.35 m/s, which is
	# under the 2.0 m/s the landing block below treats as a land, so a soft glide
	# used to leave the sail open and the 1.12x glide speed on while she walked.
	# Piece 237's probe found it: `gliding=true` on the floor.
	if was_grounded:
		gliding = false
		glide_time = 0.0
		glide_held = 0.0
		glide_spent = false
		puff_air_used = false
	if was_grounded and not was_floor and (fall_speed < -2.0 or glide_touchdown):
		landing_dip = -0.085 if fall_speed < -7.0 else -0.05
		landed.emit()
		last_bounce_height = pad_peak_y - pad_launch_y
		spring_air = false
		pad_carry = Vector3.ZERO
		land_timer = 0.37
		fun_feedback(0.55 if fall_speed < -7.0 else 0.35, "land")
		# The landing carries weight: a short body squash, a puff at the feet
		# and a small pad answer. A hard fall gets the stronger set.
		var hard := fall_speed < -7.0
		land_squash = (1.0 if hard else 0.7) if not reduced_motion else 0.0
		_puff(global_position + Vector3(0, 0.10, 0), 1.0 if hard else 0.6)
		# The spawn settle is not a land the child made; it gets no rumble.
		if jumped_since_land:
			jumped_since_land = false
			land_rumbles += 1
			_rumble(0.30 if hard else 0.16, 0.45 if hard else 0.24, 130 if hard else 90)
		gliding = false
		glide_time = 0.0
	wall_cooldown = maxf(0.0, wall_cooldown - delta)
	if wall_cooldown <= 0.0 and get_slide_collision_count() > 0 and velocity.length() > 1.0:
		var wall := get_slide_collision(0)
		var normal := wall.get_normal()
		if absf(normal.y) < 0.55 and velocity.dot(normal) < -0.8:
			wall_cooldown = 0.42
			wall_touched.emit(normal)
			fun_feedback(0.28, "wall")
	# The dip settles over about a fifth of a second, so a land reads as
	# weight and not as a flicker. 591: this line was indented one level too
	# deep inside the wall-touch branch, so the dip only decayed while sliding
	# fast into a collision and an idle land left the camera low until a walk.
	landing_dip = move_toward(landing_dip, 0.0, delta * 0.45)
	pad_bob_v += (-62.0 * pad_bob - 9.0 * pad_bob_v) * delta
	pad_bob += pad_bob_v * delta
	if absf(pad_bob) < 0.0004 and absf(pad_bob_v) < 0.01:
		pad_bob = 0.0
		pad_bob_v = 0.0
	land_timer = maxf(0.0, land_timer - delta)
	land_squash = move_toward(land_squash, 0.0, delta * 4.5)
	crouch_blend = move_toward(crouch_blend, 1.0 if crouching else 0.0, delta / CROUCH_BLEND_TIME)
	if is_instance_valid(body):
		var crouch_y := lerpf(1.0, CROUCH_SCALE_Y, crouch_blend)
		var crouch_wide := lerpf(1.0, CROUCH_SCALE_WIDE, crouch_blend)
		body.scale = body_base_scale * Vector3((1.0 + 0.065 * land_squash) * crouch_wide,
			(1.0 - 0.13 * land_squash) * crouch_y, (1.0 + 0.065 * land_squash) * crouch_wide)
	# A leaf pad under her feet throws her far above a jump. Asked only on the
	# floor, so one landing can only ever fire one pad.
	if is_on_floor() and velocity.y <= 0.2 and grab_state == 0:
		for pad in get_tree().get_nodes_in_group("bounce_pads"):
			if pad.can_launch(global_position):
				_bounce(pad)
				break
	turn_cooldown = maxf(0.0, turn_cooldown - delta)
	# A turn in radians per second, not per frame: the pad's look caps at 2.1
	# rad/s, so a per-frame delta would never see a real pad turn.
	turn_rate = absf(angle_difference(prev_yaw, rotation.y)) / maxf(delta, 0.001)
	prev_yaw = rotation.y
	if turn_rate > 1.8 and velocity.length() > 4.0 and turn_cooldown <= 0.0:
		turn_cooldown = 0.5
		_puff(global_position + Vector3(0, 0.06, 0), 0.7)
	if was_grounded and velocity.length() > 4.5:
		stride += velocity.length() * delta
		if stride >= 1.55:
			stride = 0.0
			_puff(global_position + Vector3(0, 0.06, 0) - basis.z * 0.15, 0.4)
	else:
		stride = 0.0
	interact_timer = maxf(0.0, interact_timer - delta)
	head_bob += delta * velocity.length() * (2.0 if was_grounded else 0.0)
	var bob := 0.0 if reduced_motion or not was_grounded else sin(head_bob) * 0.022
	var eye_height := 1.42 + bob + landing_dip + pad_bob - CROUCH_EYE_DROP * crouch_blend
	if not third_person:
		camera.position = Vector3(0, eye_height, 0) + camera_push
		_resolve_camera_collision(delta, eye_height)
	else:
		_update_chase_camera(delta)
	var cam_col: Object = null
	var cam_raw_col: Object = null
	var cam_ray_empty := true
	var cam_hit_front := false
	var cam_hit_pos := Vector3.ZERO
	if third_person:
		# 647c: the third-person shot ray starts at the child's head, not at the
		# chase camera. A ray from the camera picked up zap targets between the
		# camera and the child (a FunPass orb behind her back) as the target, and
		# it switched the near-miss help off for the target she aims at.
		# 647d: the shot's answer follows the reticle dot. The camera centre ray
		# (same mask and reach as before) says what the reticle is on. When that is
		# a surface in front of her head, the shot ray runs from her head to that
		# hit point (0.15 m past it so the surface is crossed from this angle
		# too) and may only report that same body: anything else in the way (a box
		# beside or above the dot that the ray sweeps through) is not taken, the
		# shot misses and reads as blocked. When the centre ray hits nothing or
		# only a target behind her head, the shot ray is a 1 cm ray from her head
		# and hits nothing. A surface under the dot that is not a zap target and
		# is nearer than the look focus marks the shot blocked. A near miss is
		# left to the near-miss help, the same cone along her look that first
		# person uses.
		var head_now := global_position + Vector3(0, 1.45, 0)
		var cam_fwd := -camera.global_basis.z
		var past_head := maxf((head_now - camera.global_position).dot(cam_fwd), 0.0) + AIM_PAST_HEAD
		var reticle_end := camera.global_position + cam_fwd * (past_head + AIM_REACH)
		var shot_dir := _look_dir()
		var shot_len := 0.01
		var cam_hit: Dictionary = get_world_3d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(camera.global_position, reticle_end, aim.collision_mask, [get_rid()]))
		cam_raw_col = cam_hit.get("collider")
		cam_ray_empty = cam_hit.is_empty()
		if not cam_hit.is_empty():
			var hit_pos: Vector3 = cam_hit.position
			if (hit_pos - head_now).dot(_look_dir()) > 0.0:
				cam_hit_front = true
				cam_hit_pos = hit_pos
				cam_col = cam_hit.collider
				shot_dir = hit_pos - head_now
				shot_len = maxf(shot_dir.length() + 0.15, 0.01)
		aim.global_position = head_now
		aim.global_basis = Basis.looking_at(shot_dir.normalized(), Vector3.UP)
		aim.target_position = Vector3(0, 0, -shot_len)
	else:
		aim.position = Vector3.ZERO
		aim.rotation = Vector3.ZERO
		aim.target_position = Vector3(0, 0, -AIM_REACH)
	aim.force_raycast_update()
	var head_blocked := false
	if third_person and aim.is_colliding() and aim.get_collider() != cam_col:
		# 647d: the ray from her head may only report the body the dot is on.
		# Something else in its way (a box beside or above the dot that the ray
		# sweeps through) is not taken: the shot misses and reads as blocked.
		aim.global_basis = Basis.looking_at(_look_dir(), Vector3.UP)
		aim.target_position = Vector3(0, 0, -0.01)
		aim.force_raycast_update()
		head_blocked = true
	var target := aim.get_collider() as ZapTarget
	aim_hit_valid = aim.is_colliding()
	aim_point = aim.get_collision_point() if aim_hit_valid else aim.to_global(aim.target_position)
	aim_blocked = head_blocked
	if third_person and cam_hit_front and cam_col is not ZapTarget:
		var look_now := _look_dir()
		var head_at := global_position + Vector3(0, 1.45, 0)
		var focus_along := (aim_focus_point - head_at).dot(look_now)
		var hit_along := (cam_hit_pos - head_at).dot(look_now)
		if hit_along < focus_along - 0.05:
			aim_blocked = true
	# 553: when the pill names the click ("Click  plant the Star Seed"), the aim
	# resolves to that target rather than to a nearer clickable that takes the
	# centre ray first. 579: in third person the named target also wins when the
	# centre ray hits nothing at all (open sky). 581: first person gets the same
	# rule. The pill says Click only when the named rules pass (reach, child 60
	# degrees, camera 30 degrees, clear line of sight), and the 578 walk proved
	# that a Click pill in first person could still do nothing when the small
	# target sat just off the centre ray (the Celebration Book). A named target
	# that passes those rules now wins in both views, so a Click pill always
	# lands; an invalid name still leaves the raw ray in charge.
	var named := _named_prompt_target()
	if named == null:
		# 555: no valid named target now (used, out of range, turned away or
		# blocked); drop the pointer so nothing stale survives this tick.
		prompt_target = null
	if named != null and named != target:
		# 574 (A5): with the Leafwhisk out, a named target the whisk cannot act on
		# (no "whisk" meta, e.g. the glade Star Seed whose pill says to stow
		# first) must not pull the aim away from what is under the reticle: the
		# press would only swing the whisk. With the whisk stowed the redirect is
		# unchanged.
		if not using_whisk or named.has_meta("whisk"):
			target = named
			aim_blocked = false
	# 731: the Hollow moon's 6.21 m target box can wrap the child, so her
	# head-origin shot ray (third person) and her eye ray (first person) start
	# inside it and report nothing. Only a target marked inside_reachable (the
	# Hollow moon) answers a zap from inside: in third person when the reticle
	# dot (camera centre ray) is on that target, or when the camera ray is empty
	# (camera inside the same box or aimed at open sky); in first person when
	# the eye is inside it. Outside the box nothing changes.
	# 750: third person inside the moon box. The child's head sits inside the
	# 6.21 m box, so the shot ray from her head reports nothing, and the reticle
	# ray is the camera's ray: a collider between the camera and the child (a
	# moon stone, the Hourglass target box), a collider in front of her that is
	# not a target (the MoonBase, the ground) or a shorter chase boom (the 737
	# stone rule, the slope) took the shot away from the visible moon she faced.
	# The moon now answers from inside its box when the camera OR her own look
	# ray faces the visible moon face (the 737 first-person rule, run on the
	# shot's own origin), and keeps the shot unless another target box under the
	# reticle is nearer than the visible moon along the reticle ray.
	if not head_blocked:
		if third_person:
			var inside_t: ZapTarget = _inside_zap_target()
			if target == null and cam_raw_col is ZapTarget and (cam_raw_col as ZapTarget).inside_reachable:
				target = cam_raw_col as ZapTarget
				aim_blocked = false
				aim_hit_valid = true
				aim_point = cam_hit_pos if cam_hit_front else (target as Node3D).global_position
			elif inside_t != null:
				var take_inside := target == null
				if not take_inside and target != inside_t and cam_hit_front and cam_col is ZapTarget:
					var moon_d3: float = _inside_visible_distance(inside_t, camera.global_position, -camera.global_basis.z)
					if moon_d3 >= 0.0 and moon_d3 < camera.global_position.distance_to(cam_hit_pos) - 0.01:
						take_inside = true
				if take_inside:
					target = inside_t
					aim_blocked = false
					aim_hit_valid = true
					aim_point = inside_t.global_position
	# 737: first person inside the box. The moon answers when the eye ray faces
	# the visible moon face or a ring orb. If another zap target box is under
	# the reticle (for example the Hourglass box behind a lower ring orb), the
	# moon still wins when the visible moon or ring surface along the ray is
	# nearer than that target's hit point; a target in front of the visible
	# moon keeps the shot.
	if not third_person and not head_blocked:
		var inside_fp: ZapTarget = _inside_zap_target()
		if inside_fp != null:
			var take_fp := target == null
			if not take_fp and target != inside_fp and aim.is_colliding():
				var moon_dist := _inside_visible_distance(inside_fp, camera.global_position, -camera.global_basis.z)
				if moon_dist >= 0.0 and moon_dist < camera.global_position.distance_to(aim.get_collision_point()) - 0.01:
					take_fp = true
			if take_fp:
				target = inside_fp
				aim_blocked = false
				aim_hit_valid = true
				aim_point = inside_fp.global_position
	# 491/579/585: a blocked centre ray (scenery or the ground before the focus)
	# stops the shot on that surface. The near-miss cone may still run on such a
	# frame, but only an assist target with a clear camera-to-target line of
	# sight is accepted: the same line the named rule uses, so an unmarked solid
	# in front of the target (whatever its size) still stops the press, while
	# ground beside a low target (Puff, the Star Seed by its foot) does not. A
	# target picked through scenery is never reachable, so it is dropped.
	if not target and aim_assist and not using_whisk and pending_zap:
		var assisted := _assist_target()
		if assisted != null and (not aim_blocked or _named_line_of_sight(assisted)):
			target = assisted
			if target != null:
				aim_blocked = false
	if target != current_target:
		current_target = target
		target_changed.emit(target)
	aim_locked = target != null and not aim_blocked
	# 545: the last target under the reticle stays clickable for the window; the
	# clock only runs while no target is under it. A line stopped by scenery
	# (aim_blocked, piece 491) is not a target leaving the reticle: nothing
	# behind the slab is in reach, so the memory is cleared.
	if aim_blocked:
		zap_reach_left = 0.0
		zap_reach_target = null
	elif target != null:
		zap_reach_target = target
		zap_reach_left = ZAP_TOLERANCE
	else:
		zap_reach_left = maxf(0.0, zap_reach_left - delta)
		if zap_reach_left <= 0.0:
			zap_reach_target = null
	recoil = move_toward(recoil, 0.0, delta * 5.4)
	look_sway = look_sway.lerp(Vector2.ZERO, 1.0 - exp(-delta * 13.0))
	var stride := clampf(velocity.length() / WALK_SPEED, 0.0, 1.0)
	var breathe := 0.0 if reduced_motion else sin(Time.get_ticks_msec() * 0.0016) * 0.0022
	var step_bob := 0.0 if reduced_motion else sin(head_bob) * 0.006 * stride
	# 435: the view models answer the move the body makes: a short eased dip on
	# the rise, a lift on the fall, and a small rise and tilt under the sail. The
	# Leafwhisk gets the same sway, breath, step bob and move answer as the
	# Starbolt, so neither tool sits frozen on the camera.
	view_lag = lerpf(view_lag, clampf(-velocity.y, -7.4, 7.4) * 0.011, 1.0 - exp(-delta * 9.0))
	view_sail = lerpf(view_sail, 1.0 if gliding else 0.0, 1.0 - exp(-delta * 10.0))
	var tool_lift := view_lag + view_sail * 0.020
	var tool_tilt := clampf(view_lag * 1.8, -0.14, 0.14) - view_sail * 0.08
	blaster.position = blaster_home + Vector3(-look_sway.x * 0.09, -look_sway.y * 0.07 + breathe + step_bob + tool_lift, recoil * (0.0 if reduced_motion else 0.13))
	blaster.rotation = Vector3(-look_sway.y * 0.26 + tool_tilt, blaster_rest_yaw + look_sway.x * 0.34, look_sway.x * 0.46 + view_sail * 0.07)
	if is_instance_valid(whisk):
		whisk.position = whisk_home + Vector3(-look_sway.x * 0.07, -look_sway.y * 0.055 + breathe + step_bob * 0.8 + tool_lift * 0.9, 0.0)
		whisk.rotation.x = -look_sway.y * 0.20 + tool_tilt * 0.8
		whisk.rotation.y = whisk_rest_yaw + look_sway.x * 0.28
	# The vista lens is driven here, not by a tween: this loop writes camera.fov
	# every frame, so anything else animating it would be overwritten.
	if vista_target != 0.0 or vista_kick != 0.0:
		vista_kick = move_toward(vista_kick, vista_target, delta * vista_rate)
		if is_equal_approx(vista_kick, vista_target) and vista_target != 0.0:
			vista_hold = maxf(0.0, vista_hold - delta)
			if vista_hold <= 0.0:
				vista_target = 0.0
	fov_kick = move_toward(fov_kick, 0.0, delta * 6.0)
	fun_kick = move_toward(fun_kick, 0.0, delta * 7.0)
	camera_lead_yaw = move_toward(camera_lead_yaw, 0.0, delta * 2.8)
	if not third_person:
		camera.rotation.y = camera_lead_yaw
	camera.fov = 70.0 + fov_kick + vista_kick - fun_kick * 1.6
	var strafe := velocity.dot(basis.x)
	if not third_person:
		camera.rotation.z = lerp_angle(camera.rotation.z, -strafe * 0.0045, 1.0 - exp(-delta * 7.0))
	if is_instance_valid(muzzle_glow):
		var charge := 1.0 if current_target != null and not using_whisk else 0.0
		var alive := 1.0 + (0.0 if reduced_motion else sin(Time.get_ticks_msec() * 0.006) * 0.14)
		muzzle_glow.scale = Vector3.ONE * (0.62 + charge * 0.42 + recoil * 0.85) * alive
	zap_grace_fired = false
	if pending_zap:
		pending_zap = false
		var hit: ZapTarget = _zap_target_in_reach()
		zap_grace_fired = hit != null and current_target == null
		if not using_whisk:
			recoil = 1.0
			fov_kick = -1.6
			_zap_flash()
			zap_fired.emit()
			if velocity.length() < 2.0:
				play_interact()
			if hit != null:
				# 548: the press is spent on this target now; a kept press from
				# an earlier off-target press must not fire a second action.
				zap_buffer = 0.0
				hit.zap()
				_rumble(0.10, 0.18, 70)
				zap_reach_left = 0.0
				zap_reach_target = null
			elif zap_buffer <= 0.0:
				# 545: keep the press for the window; the reticle may land next.
				zap_buffer = ZAP_TOLERANCE
		else:
			whisk_swing = 1.0
			zap_grace_fired = false
			if hit != null:
				if hit.has_meta("whisk"):
					hit.zap()
					_rumble(0.08, 0.14, 60)
				zap_reach_left = 0.0
				zap_reach_target = null
	elif zap_buffer > 0.0:
		# 545: a kept press comes due as soon as a target is under the reticle.
		zap_buffer = maxf(0.0, zap_buffer - delta)
		if current_target != null:
			zap_buffer = 0.0
			current_target.zap()
			_rumble(0.10, 0.18, 70)
			zap_reach_left = 0.0
			zap_reach_target = null
	if using_whisk:
		whisk_swing = move_toward(whisk_swing, 0.0, delta * 5.0)
		if is_instance_valid(fan):
			fan.rotate_z(delta * (21.0 if zap_held() else 2.0))
		if is_instance_valid(whisk_particles):
			whisk_particles.emitting = zap_held() and not reduced_motion
		whisk.rotation.z = sin(whisk_swing * PI) * 0.18
	else:
		if is_instance_valid(whisk_particles):
			whisk_particles.emitting = false
		whisk.rotation.z = 0.0
	_set_glide_look(delta)
	_drive_body(delta)


## Keep the eye out of terrain and props. The camera is first-person, so a
## spring arm has nothing to pull back; instead a tiny sphere at the eye is
## pushed out of any solid it overlaps, then eased back to the authored eye
## height when the space clears. This is the tight Hollow observatory and
## doorway case, not a replacement for the body capsule.
func _resolve_camera_collision(delta: float, eye_height: float) -> void:
	if not is_inside_tree() or get_world_3d() == null:
		return
	var safe := camera.global_position
	var hit_any := false
	var cam_exclude := _camera_exclude()
	for _iteration in 3:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = _camera_probe
		query.collision_mask = 1
		query.collide_with_areas = false
		query.collide_with_bodies = true
		query.transform = Transform3D(Basis.IDENTITY, safe)
		query.exclude = cam_exclude
		var space := get_world_3d().direct_space_state
		var hits := space.intersect_shape(query, 8)
		if hits.is_empty():
			break
		hit_any = true
		var push := Vector3.ZERO
		var rest := space.get_rest_info(query)
		var rest_normal: Vector3 = rest.get("normal", Vector3.ZERO)
		for hit: Dictionary in hits:
			var normal := rest_normal
			if normal.length_squared() < 0.0001 and hit.get("collider") is Node3D:
				var solid := hit.collider as Node3D
				normal = safe - solid.global_position
			if normal.length_squared() < 0.0001:
				normal = (safe - global_position).normalized()
			if normal.length_squared() < 0.0001:
				normal = Vector3.UP
			push += normal.normalized() * CAMERA_CLEARANCE
		if push.length_squared() < 0.0001:
			break
		safe += push
	if hit_any:
		camera.global_position = safe
		camera_push = camera.position - Vector3(0, eye_height, 0)
	else:
		var ease := 1.0 if reduced_motion else 1.0 - exp(-delta * 12.0)
		camera_push = camera_push.lerp(Vector3.ZERO, ease)
		camera.position = Vector3(0, eye_height, 0) + camera_push


## One tiny camera/tool answer shared by pickups, landings, puffs and wall
## touches. It never changes position, so it cannot make a child miss a jump.
## The pad's launch. The pad paints and sounds itself; this only sets the speed
## and the camera, so the movement numbers stay in one file.
func _bounce(pad: Node3D) -> void:
	pad.launch()
	# A shelf pad solves its own horizontal half from where it caught her feet,
	# so the arc lands on the point the pad aimed at even if she never touches a
	# control. A pad with no aim gives no push and bounces straight up.
	var push: Vector3 = pad.push_from(global_position)
	pad_carry = push
	velocity.x = push.x
	velocity.z = push.z
	velocity.y = float(pad.LAUNCH_SPEED)
	gliding = false
	glide_time = 0.0
	glide_held = 0.0
	glide_spent = false
	jumped_since_land = true
	jump_buffer = 0.0
	pending_jump = false
	pad_launches += 1
	spring_air = true
	pad_launch_y = global_position.y
	pad_peak_y = global_position.y
	pad_bob = -0.15
	pad_bob_v = -1.1
	landing_dip = -0.09
	fov_kick = 2.2
	fun_feedback(0.95, "bounce")
	_rumble(0.26, 0.42, 120)
	bounced.emit(String(pad.id))


## 287: the puff. One gust in front of her, and — in the air, once per air
## time — one short lift. The lift is 5.6 m/s against the jump's 7.4, so it
## reaches about a metre: enough to top a low wall after a jump, well under the
## glide, which is the long-distance tool. The rule is a static function so the
## suite reads exactly the rule the game runs.
static func puff_lift_allowed(airborne: bool, used: bool, gliding_now: bool) -> bool:
	return airborne and not used and not gliding_now


func _wind_blast() -> void:
	wind_puffs += 1
	var dir := Basis(Vector3.UP, rotation.y) * Basis(Vector3.RIGHT, clampf(look_pitch, -LOOK_PITCH_LIMIT, LOOK_PITCH_LIMIT)) * Vector3(0, 0, -1)
	var origin := global_position + Vector3(0, 1.10, 0) + dir * 0.55
	var lifted := false
	if puff_lift_allowed(not is_on_floor(), puff_air_used, gliding):
		puff_air_used = true
		puff_lifts += 1
		velocity.y = maxf(velocity.y, PUFF_LIFT_SPEED)
		lifted = true
		landing_dip = -0.02
	var found := 0
	if is_instance_valid(wind):
		found = wind.blast(origin, dir)
	# A small lens push, never a reposition: the eye widens and settles, so a
	# gust reads as a gust and can never make a child miss a jump.
	fov_kick = 1.8
	fun_feedback(0.42, "puff")
	if lifted:
		fun_feedback(0.62, "lift")
	puffed.emit(lifted, found)


## The column the child's feet are inside, or null.
func _wind_at(at: Vector3) -> Node3D:
	for column in get_tree().get_nodes_in_group("wind_columns"):
		if column.contains(at):
			return column
	return null


## One enter and one leave per glide, so the sound and the pad kick fire once.
func _wind_state(on: bool) -> void:
	if on == in_wind:
		return
	in_wind = on
	if on:
		wind_catches += 1
		wind_caught.emit()
		fun_feedback(0.40, "wind")
		_rumble(0.10, 0.16, 70)
	else:
		wind_releases += 1
		wind_released.emit()


func fun_feedback(strength: float, _kind := "") -> void:
	fun_kick = maxf(fun_kick, clampf(strength, 0.0, 1.2))
	feedback_events += 1


func _stick(device: int, x: JoyAxis, y: JoyAxis) -> Vector2:
	var axes := Vector2(Input.get_joy_axis(device, x), Input.get_joy_axis(device, y))
	var strength := clampf((axes.length() - 0.19) / 0.81, 0.0, 1.0)
	return axes.normalized() * strength


## Radians the view turns for one injected mouse pixel at the live comfort
## sensitivity: the shipped step times the saved slider, which is the number
## the game's own `_input` look chain applies. Piece 200 found three probes
## that divided by the bare step and aimed 20% long on a machine whose slider
## was not 1.0.
func look_gain_per_pixel() -> float:
	return LOOK_STEP * sensitivity


func _look(amount: Vector2) -> void:
	if beat_look_time > 0.0:
		return
	rotate_y(-amount.x * sensitivity)
	look_pitch = clampf(look_pitch - amount.y * sensitivity, -LOOK_PITCH_LIMIT, LOOK_PITCH_LIMIT)
	if not third_person:
		camera.rotation.x = look_pitch
	# The body turns immediately; the eye overshoots a few degrees and settles.
	# That tiny lead makes a quick turn read as a head turn instead of a snap.
	camera_lead_yaw = clampf(camera_lead_yaw - amount.x * 0.045 * sensitivity, -0.12, 0.12)
	# 489: only the first-person eye takes the lead yaw. In third person the
	# chase camera owns its rotation (look_at in _update_chase_camera); writing
	# it here turned the view ~12 degrees sideways on every rendered frame that
	# had no physics tick, and the next tick turned it back - a per-frame flicker
	# on any machine drawing faster than 60 Hz.
	if not third_person:
		camera.rotation.y = camera_lead_yaw
	if reduced_motion:
		camera_lead_yaw = 0.0
	# The held tool lags the view by a few centimetres. It is the cheapest
	# first-person weight cue and it never fights the real aim ray.
	look_sway.x = clampf(look_sway.x + amount.x, -0.10, 0.10)
	look_sway.y = clampf(look_sway.y + amount.y, -0.10, 0.10)


## One reusable hit sparkle for every ZapTarget. The old per-hit emitter
## allocated a fresh CPUParticles3D, SphereMesh and StandardMaterial3D on the
## first successful zap, which compiled a new pipeline on that beat.
func _build_hit_burst() -> void:
	hit_burst = CPUParticles3D.new()
	hit_burst.name = "HitBurst"
	hit_burst.amount = 14
	hit_burst.lifetime = 0.55
	hit_burst.one_shot = true
	hit_burst.explosiveness = 1.0
	hit_burst.local_coords = false
	hit_burst.direction = Vector3.UP
	hit_burst.spread = 75.0
	hit_burst.initial_velocity_min = 0.8
	hit_burst.initial_velocity_max = 2.2
	hit_burst.gravity = Vector3(0, -2.4, 0)
	hit_burst.scale_amount_min = 0.3
	hit_burst.scale_amount_max = 0.75
	hit_burst.color = Color("#ffe9a8")
	var spark := SphereMesh.new()
	spark.radius = 0.045
	spark.height = 0.09
	spark.radial_segments = 5
	spark.rings = 3
	spark.material = Scenery.material(Color("#fff2b4"), 1.4)
	hit_burst.mesh = spark
	add_child(hit_burst)
	hit_burst.visible = false
	hit_burst.emitting = false
	hit_burst.finished.connect(func() -> void: hit_burst.visible = false)


func spawn_hit_burst(at: Vector3) -> void:
	if not is_instance_valid(hit_burst):
		_build_hit_burst()
	if not is_instance_valid(hit_burst):
		return
	hit_burst.global_position = at
	hit_burst.visible = true
	hit_burst.restart()
	hit_burst.emitting = true


## The one dust puff shared by landings, hard turns and running footfalls. It
## fits the look: a few soft spheres at the feet, never a heavy asset.
func _build_dust() -> void:
	dust = CPUParticles3D.new()
	dust.name = "LandDust"
	dust.amount = 14
	dust.lifetime = 0.7
	dust.one_shot = true
	dust.explosiveness = 0.9
	dust.local_coords = false
	dust.direction = Vector3.UP
	dust.spread = 80.0
	dust.initial_velocity_min = 0.5
	dust.initial_velocity_max = 1.2
	dust.gravity = Vector3(0, -1.6, 0)
	dust.damping_min = 0.4
	dust.damping_max = 1.0
	dust.scale_amount_min = 0.55
	dust.scale_amount_max = 1.1
	dust.color = Color("#cfc7a8")
	var mote := SphereMesh.new()
	mote.radius = 0.12
	mote.height = 0.24
	mote.radial_segments = 6
	mote.rings = 4
	mote.material = Scenery.material(Color("#f1ead6"), 0.0)
	dust.mesh = mote
	add_child(dust)
	dust.visible = false
	dust.emitting = false
	dust.finished.connect(func() -> void: dust.visible = false)


func _puff(at: Vector3, size: float) -> void:
	if reduced_motion:
		return
	puff_events += 1
	if not is_instance_valid(dust):
		_build_dust()
	if not is_instance_valid(dust):
		return
	dust.global_position = at
	dust.scale_amount_min = 0.55 + 0.25 * size
	dust.scale_amount_max = 1.1 + 0.5 * size
	dust.visible = true
	dust.restart()
	dust.emitting = true


## A short, small pad answer. Counted so the probes can prove the call ran;
## the harness has no pad, so the vibration itself cannot be felt there.
func _rumble(weak: float, strong: float, ms: int) -> void:
	rumble_events += 1
	for pad in Input.get_connected_joypads():
		Input.start_joy_vibration(pad, weak, strong, ms / 1000.0)


func _zap_flash() -> void:
	# 491: the bolt ends on the camera aim point: a target, the blocking
	# surface the camera ray hit first, or the range end.
	var endpoint := aim_point
	var hue := fmod(Time.get_ticks_msec() * 0.001, 1.0) if rainbow else 0.13
	var tint := Color.from_hsv(hue, 0.62 if rainbow else 0.55, 1.0)
	# The head plus two shrinking tails read as a friendly comet. All three
	# share the same short life and never survive the shot.
	for i in 3:
		var radius := 0.085 if i == 0 else 0.052 - i * 0.011
		var bolt := Scenery.orb(get_parent(), radius, Vector3.ZERO, Scenery.material(tint, 1.0))
		bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bolt.global_position = _muzzle_point()
		var flash := bolt.create_tween()
		if i > 0:
			flash.tween_interval(0.012 * i)
		flash.tween_property(bolt, "global_position", endpoint, 0.11)
		# End at a tiny non-zero scale: an exact zero basis is singular and can
		# produce engine `det == 0` warnings during tween teardown.
		flash.tween_property(bolt, "scale", Vector3.ONE * 0.01, 0.07)
		flash.tween_callback(bolt.queue_free)


func zap_held() -> bool:
	# 637: touch, pad, keyboard and mouse all hold the zap on the same host. The
	# per-device flags leave out the mouse button emulated from a touchscreen,
	# which used to be the reason the whole action was ignored in touch mode.
	return active and (zap_finger >= 0 or zap_key_held or zap_pad_held or zap_mouse_held)


## Opens the view for a moment (the Meadow crest). Reduced motion skips it. The
## offset eases back to zero, so a child who looks around keeps a normal lens.
func open_vista(amount := 6.0, seconds := 1.2, hold := 12.0) -> void:
	if reduced_motion:
		return
	vista_target = amount
	vista_hold = hold
	vista_rate = amount / maxf(seconds, 0.05)


## 331: a short camera gesture for the relight/portal payoff. The child stays
## active so the world keeps ticking, but movement, jump and zap rest for the
## beat while the view eases onto the point. It ends on time and control returns
## on the same facing; reduced motion skips it so no camera motion is forced.
func begin_beat_look(point: Vector3, seconds := 1.25) -> void:
	if reduced_motion or seconds <= 0.0:
		return
	beat_look_target = point
	beat_look_time = seconds
	beat_look_starts += 1
	velocity.x = 0.0
	velocity.z = 0.0
	gliding = false
	jump_buffer = 0.0
	pending_jump = false
	pending_zap = false
	zap_buffer = 0.0
	zap_reach_target = null
	zap_reach_left = 0.0
	pending_puff = false
	jump_hold = false


func cancel_beat_look() -> void:
	if beat_look_time > 0.0:
		beat_look_time = 0.0
		beat_look_ends += 1


func _switch_tool() -> void:
	using_whisk = not using_whisk

	_apply_view()
	pending_zap = false
	zap_buffer = 0.0
	tool_changed.emit(using_whisk)


## 568 (O8): true when a named "Click ..." pill for this target would land
## right now: the same test `name_prompt_target` uses (in range, in front of
## the child within 60 degrees, within 30 degrees of the camera, line of
## sight). The prompt asks this before it claims the click.
func named_click_lands(target: ZapTarget, anchor := Vector3.ZERO, range_m := 0.0) -> bool:
	return named_click_block(target, anchor, range_m).is_empty()


## 571 (L4): why the named click would not land right now, or "" when it
## would. One of "far" (outside the pill's own reach), "turn" (the child's
## back or the camera is turned away), "blocked" (something solid stops the
## line of sight) or "gone" (no live target). It is the same test as
## `_named_target_ok`, split by answer so the pill can say the right thing;
## the aim rules themselves are unchanged.
func named_click_block(target: ZapTarget, anchor := Vector3.ZERO, range_m := 0.0) -> String:
	if target == null or not is_instance_valid(target):
		return "gone"
	if not target.is_inside_tree() or target.collision_layer == 0:
		return "gone"
	if range_m > 0.0:
		var gap := global_position - anchor
		if Vector2(gap.x, gap.z).length() >= range_m:
			return "far"
	# 557: child-facing test. Measure from the child to the pill's own anchor
	# (the target centre when no anchor was given), on the ground plane.
	var focus := anchor if range_m > 0.0 else target.global_position
	var to_focus := focus - global_position
	to_focus.y = 0.0
	if to_focus.length() > 0.05:
		var child_forward := Basis(Vector3.UP, rotation.y) * Vector3(0, 0, -1)
		if child_forward.dot(to_focus.normalized()) < NAMED_CHILD_FACING_COS:
			return "turn"
	var cam := camera.global_position
	var to_target := target.global_position - cam
	var dist := to_target.length()
	if dist > 0.05:
		var forward := -camera.global_basis.z
		if forward.dot(to_target / dist) < NAMED_PROMPT_COS:
			return "turn"
	if not _named_line_of_sight(target):
		return "blocked"
	return ""


## 553: called by the prompt each frame it shows a "Click ..." pill that names
## one target. 555: `anchor` is the pill's own reference point and `range_m`
## its own reach; the target is only taken when it passes `_named_target_ok`
## (in range, in front of the camera, in line of sight), otherwise the stored
## target is cleared to null at once.
func name_prompt_target(target: ZapTarget, anchor := Vector3.ZERO, range_m := 0.0) -> void:
	prompt_target_anchor = anchor
	prompt_target_range = range_m
	prompt_target_frame = Engine.get_process_frames()
	if _named_target_ok(target, anchor, range_m):
		prompt_target = target
	else:
		prompt_target = null


## 555: the pill cleared (or the item was used): forget the named target.
func clear_prompt_target() -> void:
	prompt_target = null
	prompt_target_frame = -100
	prompt_target_range = 0.0


func _named_prompt_target() -> ZapTarget:
	if prompt_target == null or not is_instance_valid(prompt_target):
		return null
	if Engine.get_process_frames() - prompt_target_frame > 2:
		return null
	if not _named_target_ok(prompt_target, prompt_target_anchor, prompt_target_range):
		return null
	return prompt_target


## 555: the named target may win only when it is alive, inside the pill's own
## horizontal range, within 30 degrees of the camera forward direction, and in
## line of sight from the camera (small scenery and clickable targets are
## ignored). 557: it must also sit in front of the child, within 60 degrees of
## the child's own horizontal forward, so a target behind the child never wins.
func _named_target_ok(target: ZapTarget, anchor: Vector3, range_m: float) -> bool:
	# 571: the one test lives in `named_click_block`; true when nothing blocks it.
	return named_click_block(target, anchor, range_m).is_empty()


## 555: a second ray from the camera to the named target. 557: it ignores
## only explicitly marked small scenery (group NAMED_SMALL_GROUP: the Tree
## Workshop ornament hooks and other small props), plain clickable targets
## (ZapTarget, e.g. learning signs and story signs), and the named target
## itself. An unmarked solid always stops the line of sight, whatever its
## size; ground, walls, the Star Tree trunk and big props are unmarked.
func _named_line_of_sight(target: ZapTarget) -> bool:
	if not is_inside_tree() or get_world_3d() == null:
		return false
	var space := get_world_3d().direct_space_state
	var from := camera.global_position
	var to := target.global_position
	var exclude: Array[RID] = [get_rid()]
	for _step in 12:
		var query := PhysicsRayQueryParameters3D.create(from, to, 3, exclude)
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return true
		var col: Object = hit.get("collider")
		if col == target:
			return true
		if col is PhysicsBody3D and _is_small_scenery(col as PhysicsBody3D):
			exclude.append((col as PhysicsBody3D).get_rid())
			continue
		return false
	return false


func _is_small_scenery(body: PhysicsBody3D) -> bool:
	return body is ZapTarget or body.is_in_group(NAMED_SMALL_GROUP)


## 545: the target a press counts for: the one under the reticle now, or the one
## that was there within the tolerance window.
func _zap_target_in_reach() -> ZapTarget:
	if aim_blocked:
		return null
	if current_target != null:
		return current_target
	if zap_reach_left > 0.0 and is_instance_valid(zap_reach_target):
		return zap_reach_target
	return null


## 731: the target that encloses the child's shot origin (head in third person,
## eye in first person) when it is marked inside_reachable (only the Hollow
## moon). Used only when the normal ray finds nothing because it starts inside
## the target; every other target is untouched.
func _inside_zap_target() -> ZapTarget:
	if not is_inside_tree() or get_world_3d() == null:
		return null
	var origin: Vector3
	if third_person:
		origin = global_position + Vector3(0, 1.45, 0)
	else:
		origin = camera.global_position
	var query := PhysicsPointQueryParameters3D.new()
	query.position = origin
	query.collision_mask = 2
	query.collide_with_areas = false
	query.collide_with_bodies = true
	query.exclude = [get_rid()]
	var hits := get_world_3d().direct_space_state.intersect_point(query, 8)
	for hit: Dictionary in hits:
		var col: Object = hit.get("collider")
		if not (col is ZapTarget) or not (col as ZapTarget).inside_reachable:
			continue
		var zt := col as ZapTarget
		if _faces_inside_target(zt):
			return zt
		# 750: third person only. The same visible-face test run from the child's
		# head, the shot's origin, along the reticle direction. The chase camera
		# sits behind and beside her, and a shorter boom, or a camera that ends
		# inside the moon orb, moves the camera's own hit off the moon while the
		# reticle direction from her head still crosses the visible moon.
		if third_person and _faces_inside_from_head(zt):
			return zt
	return null


## 750: true when the ray from the child's head along the reticle direction
## (the camera forward) hits the visible moon orb or a ring orb (the 737
## visible-geometry test). Third person only.
func _faces_inside_from_head(target: ZapTarget) -> bool:
	var head := global_position + Vector3(0, 1.45, 0)
	var dir := -camera.global_basis.z
	var landmark := target.get_parent() as Node3D
	if landmark != null and landmark.has_meta("wonder_face_centre") and landmark.has_meta("wonder_face_radius"):
		return _inside_visible_distance(target, head, dir) >= 0.0
	var to := target.global_position - head
	if to.length_squared() < 0.000001:
		return true
	return dir.dot(to.normalized()) >= INSIDE_FACING_COS


## 735/737: true when the camera forward ray hits the visible landmark the
## inside_reachable target belongs to. 737: measured against the real visible
## geometry (the moon orb sphere and every ring orb, from the landmark's
## wonder_face_* metadata), not the invisible target box centre, so a shot at
## any part of the visible moon face, its lower rim or a ring orb fires while a
## camera turned away from the moon does not. Measured from the camera's real
## position and forward, not the child's head.
func _faces_inside_target(target: ZapTarget) -> bool:
	var cam_pos := camera.global_position
	var fwd := -camera.global_basis.z
	var landmark := target.get_parent() as Node3D
	if landmark != null and landmark.has_meta("wonder_face_centre") and landmark.has_meta("wonder_face_radius"):
		return _inside_visible_distance(target, cam_pos, fwd) >= 0.0
	var to := target.global_position - cam_pos
	if to.length_squared() < 0.000001:
		return true
	return fwd.dot(to.normalized()) >= INSIDE_FACING_COS


## 737: distance along the ray from `from` along `dir` to the nearest visible
## moon surface: the moon orb sphere or any ring orb. -1 when the ray does not
## hit the visible moon (including a ray that starts inside a sphere, which is
## not a view of the moon's outside face). Used both as the facing test and to
## keep a visible ring orb in front of a farther target box.
func _inside_visible_distance(target: ZapTarget, from: Vector3, dir: Vector3) -> float:
	var landmark := target.get_parent() as Node3D
	if landmark == null or not landmark.has_meta("wonder_face_centre") or not landmark.has_meta("wonder_face_radius"):
		return -1.0
	var xf := landmark.global_transform
	var scale := xf.basis.get_scale().x
	var best := -1.0
	var centre: Vector3 = xf * (landmark.get_meta("wonder_face_centre") as Vector3)
	var face_r: float = float(landmark.get_meta("wonder_face_radius")) * scale + INSIDE_FACE_MARGIN
	var face_d := _ray_sphere_distance(from, dir, centre, face_r)
	if face_d >= 0.0:
		best = face_d
	if landmark.has_meta("wonder_face_orbs"):
		var orbs: Array = landmark.get_meta("wonder_face_orbs")
		for entry in orbs:
			var orb: Dictionary = entry
			var orb_at: Vector3 = xf * (orb.get("at", Vector3.ZERO) as Vector3)
			var orb_r: float = float(orb.get("radius", 0.0)) * scale + INSIDE_FACE_MARGIN
			var orb_d := _ray_sphere_distance(from, dir, orb_at, orb_r)
			if orb_d >= 0.0 and (best < 0.0 or orb_d < best):
				best = orb_d
	return best


## 737: distance to the front surface of the sphere (centre `centre`, radius
## `radius`) hit by the ray from `from` along `dir`, or -1 when there is no hit
## (a ray that starts inside the sphere does not count).
static func _ray_sphere_distance(from: Vector3, dir: Vector3, centre: Vector3, radius: float) -> float:
	var to := centre - from
	var dist2 := to.length_squared()
	if dist2 <= radius * radius:
		return -1.0
	var along := to.dot(dir)
	if along <= 0.0:
		return -1.0
	var perp2 := dist2 - along * along
	if perp2 > radius * radius:
		return -1.0
	return along - sqrt(radius * radius - perp2)


func _assist_target() -> ZapTarget:
	# Cast the forgiving cone along the child's look ray in both views, so the
	# near-miss help stays the same measured band as first person (qa_third_
	# person checks the two views help to the same offset). 579: the cone itself,
	# its offsets and its reach are unchanged; what changed is that the call site
	# no longer skips it when the centre ray is blocked (see there).
	var start: Vector3
	var axes: Basis
	if third_person:
		var dir := _look_dir()
		start = global_position + Vector3(0, 1.45, 0) + dir * AIM_PAST_HEAD
		axes = Basis.looking_at(dir, Vector3.UP)
	else:
		start = aim.global_position
		axes = aim.global_basis
	var endpoint := start - axes.z * AIM_REACH
	var space := get_world_3d().direct_space_state
	for amount in [0.0, 0.42, 0.86, 1.22]:
		for offset in [Vector3.ZERO, axes.x, -axes.x, axes.y, -axes.y,
				(axes.x + axes.y).normalized(), (axes.x - axes.y).normalized(),
				(-axes.x + axes.y).normalized(), (-axes.x - axes.y).normalized()]:
			var query := PhysicsRayQueryParameters3D.create(start, endpoint + offset * amount, 11, [get_rid()])
			var hit := space.intersect_ray(query)
			if hit.get("collider") is ZapTarget:
				return hit.collider
	return null


## Show the body in third person and the held tool in first person. The two
## views never share a model: the blaster is a camera child and the body is a
## world model, so one is always hidden.
func _apply_view() -> void:
	if is_instance_valid(body):
		body.visible = active and third_person
	# The held tools belong to the body, so they show exactly when the body does,
	# and only the tool in hand shows. First person keeps its view model alone.
	if is_instance_valid(held_blaster):
		held_blaster.visible = active and third_person and not using_whisk
	if is_instance_valid(held_whisk):
		held_whisk.visible = active and third_person and using_whisk
	if is_instance_valid(blaster):
		blaster.visible = active and not using_whisk and not third_person
	if is_instance_valid(whisk):
		whisk.visible = active and using_whisk and not third_person


## Safe at any moment: the view owns no movement state, so a jump or glide keeps
## its velocity and the camera simply moves to the other rig next frame.
func toggle_view() -> void:
	third_person = not third_person
	_chase_started = false
	if third_person:
		camera_push = Vector3.ZERO
	else:
		camera.rotation.x = look_pitch
		camera.rotation.y = 0.0
		camera.rotation.z = 0.0
		aim.position = Vector3.ZERO
		aim.rotation = Vector3.ZERO
		aim.target_position = Vector3(0, 0, -AIM_REACH)
	_apply_view()
	view_changed.emit(third_person)


## 627: the chase camera's arm rule, in one place for the game and the probe.
## Returns the safe fraction along head -> desired for the 0.22 m sphere on
## layers 1 | 128. A full boom (1.0) needs a clear cast and room at the wanted
## spot. A blocked cast shortens to just before the hit with the same sphere
## clearance. A sphere overlap at the head alone does not collapse the camera:
## if the wanted spot has room and the line back to the head is clear, the arm
## behind the head is clear too. Only when no clear spot exists between the
## head and the wanted boom (the head sphere is inside or against the geometry
## that crosses the arm) does the fraction fall to 0, which puts the camera at
## the head and hides the body.
static func chase_camera_safe_fraction(space: PhysicsDirectSpaceState3D, head: Vector3, desired: Vector3, sphere: SphereShape3D, exclude: Array) -> float:
	if space == null or sphere == null:
		return 1.0
	var motion := desired - head
	if motion.length_squared() < 1.0e-8:
		return 0.0
	var mask := 1 | CAMERA_OCCLUDER_LAYER
	var at_head := PhysicsShapeQueryParameters3D.new()
	at_head.shape = sphere
	at_head.collision_mask = mask
	at_head.exclude = exclude
	at_head.transform = Transform3D(Basis(), head)
	var at_desired := PhysicsShapeQueryParameters3D.new()
	at_desired.shape = sphere
	at_desired.collision_mask = mask
	at_desired.exclude = exclude
	at_desired.transform = Transform3D(Basis(), desired)
	var desired_free := space.intersect_shape(at_desired, 1).is_empty()
	if space.intersect_shape(at_head, 1).is_empty():
		at_head.motion = motion
		var cast := space.cast_motion(at_head)
		var safe := clampf(cast[0], 0.0, 1.0) if cast.size() > 0 else 1.0
		if safe < 0.999:
			return safe
		if desired_free:
			return 1.0
	else:
		# A concave cast that starts in contact reports no hit. A head sphere
		# that only brushes a thin post beside the child is fine when the
		# wanted spot has room and the line back to the head is clear; if that
		# line is crossed, the head is inside or behind the geometry.
		# 624e: a camera-only occluder the child can walk through (a reed clump
		# at the pond bridge) can close around the head. When the head centre is
		# inside the very shape the sight ray hits, that wall is around the head
		# and not an obstacle between the camera and the child. The arm outside
		# that shape still has to be clear: a ray from the head outward ignores
		# the shape that holds it and reports the next obstacle (a gate post
		# beyond a reed still shortens the arm). Only when that outward ray is
		# empty is the full boom kept. Without this the reed wall hit sent the
		# fallback to 0 and the camera snapped to the head (bridge_cross
		# cam_jump 0.73 m at the far gate, tick 118 of the walk).
		if desired_free:
			var sight := PhysicsRayQueryParameters3D.create(desired, head, mask, exclude)
			var sight_hit := space.intersect_ray(sight)
			if sight_hit.is_empty():
				return 1.0
			if _head_inside_hit(space, head, mask, exclude, sight_hit):
				var outward := PhysicsRayQueryParameters3D.create(head, desired, mask, exclude)
				if space.intersect_ray(outward).is_empty():
					return 1.0
	# Fallback: walk back from the wanted spot toward the head to the furthest
	# spot where the sphere fits and the line back to the head is clear, then
	# extend that spot toward the wanted boom with the same sphere clearance.
	var steps := 48
	var clear_f := 0.0
	for i in range(steps, 0, -1):
		var f := float(i) / float(steps)
		var at := head + motion * f
		var q := PhysicsShapeQueryParameters3D.new()
		q.shape = sphere
		q.collision_mask = mask
		q.exclude = exclude
		q.transform = Transform3D(Basis(), at)
		if not space.intersect_shape(q, 1).is_empty():
			continue
		var sight2 := PhysicsRayQueryParameters3D.create(at, head, mask, exclude)
		if not space.intersect_ray(sight2).is_empty():
			continue
		clear_f = f
		break
	if clear_f > 0.0 and clear_f < 1.0:
		var at2 := head + motion * clear_f
		var q2 := PhysicsShapeQueryParameters3D.new()
		q2.shape = sphere
		q2.collision_mask = mask
		q2.exclude = exclude
		q2.transform = Transform3D(Basis(), at2)
		q2.motion = motion * (1.0 - clear_f)
		var cast2 := space.cast_motion(q2)
		if cast2.size() > 0:
			clear_f = clear_f + (1.0 - clear_f) * clampf(cast2[0], 0.0, 1.0)
	return clampf(clear_f, 0.0, 1.0)


## 624e: true when the head centre lies inside the same occluder shape the
## sight ray hit (same body and same shape index), so the hit is the wall
## around the head, not a separate obstacle along the arm.
static func _head_inside_hit(space: PhysicsDirectSpaceState3D, head: Vector3, mask: int, exclude: Array, sight_hit: Dictionary) -> bool:
	var q := PhysicsPointQueryParameters3D.new()
	q.position = head
	q.collision_mask = mask
	q.exclude = exclude
	q.collide_with_bodies = true
	q.collide_with_areas = false
	var hit_rid: RID = sight_hit.get("rid", RID())
	var hit_shape: int = int(sight_hit.get("shape", -1))
	for h in space.intersect_point(q, 16):
		if h.get("rid") == hit_rid and int(h.get("shape", -2)) == hit_shape:
			return true
	return false


## 4 m behind, 1.8 m up, 0.85 m to the side, looking at the head. A sphere cast
## from the head to the wanted spot pulls the camera in before it enters a tree,
## a wall or the rim; if the cast is fully blocked the camera sits at the head
## and the body hides, so the child never sees the inside of a collider.
func _update_chase_camera(delta: float) -> void:
	# The landing dip rides on the chase camera too, so a land has weight in
	# third person and not only under a first-person eye.
	var head := global_position + Vector3(0, 1.45 + landing_dip + pad_bob, 0)
	var offset := Vector3(CAM_SIDE, CAM_HEIGHT, CAM_DISTANCE)
	offset = Basis(Vector3.RIGHT, clampf(look_pitch, -CHASE_ORBIT_LIMIT, CHASE_ORBIT_LIMIT)) * offset
	var desired := head + Basis(Vector3.UP, rotation.y) * offset
	var cast_safe := 1.0
	if is_inside_tree() and get_world_3d() != null:
		var cam_space := get_world_3d().direct_space_state
		cast_safe = chase_camera_safe_fraction(cam_space, head, desired, _cam_sphere, _camera_exclude())
		cast_safe = chase_camera_stone_fraction(cam_space, head, desired, cast_safe, _cam_sphere, [get_rid()])
	# 489: pull in at once, ease back out. A wall that suddenly crosses the arm
	# still shortens it on the same tick, so the camera never enters geometry;
	# when the post clears, the arm grows back smoothly instead of snapping.
	if not _chase_started or cast_safe < _cam_safe:
		_cam_safe = cast_safe
	else:
		_cam_safe = lerpf(_cam_safe, cast_safe, 1.0 - exp(-delta * CAM_EXTEND_RATE))
	var safe := _cam_safe
	var target := head + (desired - head) * safe
	var ground := _ground_below(target)
	if ground > -1.0e8:
		target.y = maxf(target.y, ground + 0.35)
	var pos := camera.global_position
	if not _chase_started:
		pos = target
		_chase_started = true
	else:
		var k := 1.0 - exp(-delta * 18.0)
		var ky := 1.0 - exp(-delta * 30.0)
		pos.x = lerp(pos.x, target.x, k)
		pos.z = lerp(pos.z, target.z, k)
		pos.y = lerp(pos.y, target.y, ky)
	camera.global_position = pos
	# 491: the chase camera looks where the child looks, not at the child's back.
	# First find the point on the child's look ray (the same 16 m ray the raycast
	# aims along, targets included); the camera then aims at that point through
	# the middle of the screen, so the centre ray reaches it from any pitch and
	# the steep bud/hour looks no longer clamp below the look pitch. The camera
	# boom still sits behind, up and to the side exactly as before.
	var focus := head + _look_dir() * AIM_REACH
	# A fixed 16 m focus point on the look line keeps the view turning exactly
	# with the mouse (qa_489); snapping the focus to a ray hit made the yaw
	# deviate up to 0.09 rad per step when targets or terrain crossed the ray.
	if absf(look_pitch) > CHASE_ORBIT_LIMIT and is_inside_tree() and get_world_3d() != null:
		var focus_space := get_world_3d().direct_space_state
		var focus_query := PhysicsRayQueryParameters3D.create(head, focus, 3, [get_rid()])
		var focus_hit := focus_space.intersect_ray(focus_query)
		# Steep looks beyond the orbit limit (the golden bud, the Falls hour
		# stand) still aim the camera at the ZapTarget under the look ray, so
		# those authored targets stay locked; the normal look sweep never snaps.
		if not focus_hit.is_empty() and focus_hit.get("collider") is ZapTarget:
			focus = focus_hit.position
	aim_focus_point = focus
	# Fully blocked: the camera sits in the head and the look direction has no
	# length. look_at would be degenerate, so hold the last good rotation for
	# this frame; the body hides below and the child never sees a broken view.
	if pos.distance_to(head + Vector3(0, 0.05, 0)) > 0.2:
		if pos.distance_to(focus) > 0.05:
			camera.look_at(focus, Vector3.UP)
		else:
			camera.global_basis = Basis(Vector3.UP, rotation.y) * Basis(Vector3.RIGHT, clampf(look_pitch, -LOOK_PITCH_LIMIT, LOOK_PITCH_LIMIT))
	camera_distance = pos.distance_to(head)
	camera_blocked = safe < 0.999
	if is_instance_valid(body):
		# Hysteresis so a boom held near the hide threshold does not blink the
		# child on and off frame by frame (489).
		if camera_distance > CAM_MIN_BODY + 0.15:
			_body_close = false
		elif camera_distance < CAM_MIN_BODY - 0.15:
			_body_close = true
		body.visible = active and third_person and not _body_close


## 491: the child's look direction from yaw and pitch, the same clamp the mouse
## and pad look input writes. The head-look ray, the chase camera focus and the
## near-miss assist all read this one vector.
func _look_dir() -> Vector3:
	return Basis(Vector3.UP, rotation.y) * Basis(Vector3.RIGHT, clampf(look_pitch, -LOOK_PITCH_LIMIT, LOOK_PITCH_LIMIT)) * Vector3(0, 0, -1)


## 737: the moon-stone sight rule. The chase arm cast ignores the six Hollow
## moon stones (735), so the boom stays long where it only passes near a
## stone. A stone must still never stand between the camera and the child:
## a ray from the head to the wanted camera stops the arm on the near side of
## the first stone it hits, keeping the camera sphere off the stone. The stone
## colliders now match the visible stone (radius and height), so a stone that
## only sits beside the arm does not shorten it. Empty group in every other
## zone, so their boom is unchanged.
static func chase_camera_stone_fraction(space: PhysicsDirectSpaceState3D, head: Vector3, desired: Vector3, safe: float, sphere: SphereShape3D, child_exclude: Array) -> float:
	if space == null or sphere == null or safe <= 0.0:
		return safe
	var full := desired - head
	var full_len := full.length()
	if full_len < 0.05:
		return safe
	var end := head + full * safe
	var ray := PhysicsRayQueryParameters3D.create(head, end, 1, child_exclude)
	var hit := space.intersect_ray(ray)
	if hit.is_empty():
		return safe
	var col: Object = hit.get("collider")
	if not (col is PhysicsBody3D) or not (col as Node).is_in_group(CAMERA_IGNORED_GROUP):
		return safe
	var hit_pos: Vector3 = hit.position
	var stop := (head.distance_to(hit_pos) - sphere.radius) / full_len
	return clampf(minf(stop, safe), 0.0, 1.0)


## 735/737: the camera query exclude list: the child itself plus any solid in
## CAMERA_IGNORED_GROUP (the six Hollow moon stones). Empty group in every
## other zone. The chase arm cast uses this and chase_camera_stone_fraction
## then restores the stone sightline; the first-person eye keeps the stones
## out of its push query.
func _camera_exclude() -> Array:
	var out: Array = [get_rid()]
	for body in get_tree().get_nodes_in_group(CAMERA_IGNORED_GROUP):
		if body is PhysicsBody3D:
			out.append((body as PhysicsBody3D).get_rid())
	return out


func _ground_below(at: Vector3) -> float:
	if not is_inside_tree() or get_world_3d() == null:
		return -1.0e9
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(at + Vector3(0, 3.0, 0), at - Vector3(0, 6.0, 0), 1, [get_rid()])
	var hit := space.intersect_ray(query)
	return hit.position.y if hit else -1.0e9


## The clip follows the real state: grab, glide, air, land, use, run, idle. The
## run's playback speed follows the actual speed so a slow start does not skate.
func _drive_body(delta: float) -> void:
	if body_player == null:
		return
	if qa_hold_pose:
		return
	if not held_placed:
		_seat_held_tools()
	if body_player.is_playing():
		body_player.advance(delta)
	var clip := "idle"
	if grab_state == 1:
		clip = "grab"
	elif grab_state == 2:
		clip = "pull_up"
	elif gliding:
		clip = "glide"
	elif not is_on_floor():
		clip = "jump_up" if velocity.y > 0.0 else "fall"
	elif land_timer > 0.0:
		clip = "land"
	elif interact_timer > 0.0:
		clip = "interact"
	elif velocity.length() > 0.6:
		clip = "run"
	if clip != current_clip:
		current_clip = clip
	var playing := _clip_for_body(clip)
	if playing != current_playing:
		current_playing = playing
		body_player.play(playing, 0.12)
	if clip == "run":
		body_player.speed_scale = clampf(velocity.length() / WALK_SPEED, 0.55, 1.3)
	else:
		body_player.speed_scale = 1.0
	# 491: standing still in third person, the right arm aims with the tool.
	# Moving clips keep their authored pose; the prop itself still points at the
	# camera aim point in _keep_tools_rigid.
	if third_person and active and current_clip == "idle" and not qa_hold_pose:
		_aim_right_arm()
	_keep_tools_rigid()


## QA only: freeze the body on one clip at a given phase so a probe can measure
## the hand and the tool. The state machine keeps its hands off until
## `_back_to_state()`.
func _play_clip_for_test(clip_name: String, phase: float) -> void:
	if body_player == null:
		return
	qa_hold_pose = true
	var anim := body_player.get_animation(clip_name)
	if anim == null:
		return
	current_clip = clip_name
	current_playing = clip_name
	body_player.speed_scale = 1.0
	body_player.play(clip_name)
	body_player.seek(anim.length * clampf(phase, 0.0, 1.0), true)
	body_player.pause()


func _back_to_state() -> void:
	qa_hold_pose = false
	current_playing = ""
	if body_player != null:
		body_player.play()


## The clip the body actually plays. In third person a tool is in the hand, so
## the right arm takes the hold twin of the same clip; the swap happens in the
## same frame the view model changes, and the left arm and legs are identical.
func _clip_for_body(clip: String) -> String:
	# 435: every clip carries the right arm through the move, and the tool is
	# seated in hand.R (0.04 m from the bone, 0 deg off the forearm), so it stays
	# in the palm while the arm runs, jumps and spreads. The frozen `*_hold`
	# twins stay in the glb but are no longer played: a dead-still right arm read
	# as a broken run, jump and glide in the tool hand.
	return clip


## The use press is the game's only interact verb; the reach answers it when the
## child is not running.
func play_interact() -> void:
	interact_timer = 0.47


func _muzzle_point() -> Vector3:
	# 435: the bolt leaves the tool the child holds, not the wrist. The old hand
	# bone origin sat 0.49 m (Starbolt) and 0.31 m (Leafwhisk) behind the muzzle.
	if third_person:
		if using_whisk and is_instance_valid(held_whisk):
			return held_whisk.global_transform * Vector3(0.0, 0.0, -0.55)
		if not using_whisk and is_instance_valid(held_blaster):
			return held_blaster.global_transform * Vector3(0.0, 0.005, -0.71)
		if body_skeleton != null:
			var hand := body_skeleton.find_bone("hand.R")
			if hand >= 0:
				return body_skeleton.global_transform * body_skeleton.get_bone_global_pose(hand).origin
	return muzzle.global_position


## Holding forward carries the launch speed instead of dropping onto the same
## spot. With no stick input the forward momentum is kept. Shared by the glide
## and by the wind, so a ride in the column steers exactly like a glide.
func _glide_carry(direction: Vector3, delta: float) -> void:
	var dir := direction
	if dir.length_squared() < 0.001:
		dir = -basis.z
	var carry := dir.normalized() * GLIDE_CARRY
	velocity.x = move_toward(velocity.x, carry.x, AIR_ACCEL * 0.55 * delta)
	velocity.z = move_toward(velocity.z, carry.z, AIR_ACCEL * 0.55 * delta)


## 686: the Wind Glide's leaf and its motes. The leaf is a flat leaf pad built
## from one squashed sphere, one rib and one stem, under her feet as a child of
## the body so it leans with her. The motes are one MultiMesh (12 small orbs,
## one draw call) trailing behind the leaf. Reduced motion keeps the leaf and
## the glide but draws no motes and no flutter.
func _build_glide_leaf() -> void:
	glide_leaf = Node3D.new()
	glide_leaf.name = "GlideLeaf"
	glide_leaf.visible = false
	glide_leaf.position = Vector3(0.0, 0.0, GLIDE_LEAF_FORWARD)
	if is_instance_valid(body):
		body.add_child(glide_leaf)
	else:
		add_child(glide_leaf)
	var blade := SphereMesh.new()
	blade.radius = 0.5
	blade.height = 1.0
	blade.radial_segments = 12
	blade.rings = 6
	var leaf_mat := Scenery.material(Color("#6cbf5a"), 0.20)
	var pad := Scenery.place(glide_leaf, blade, Vector3(0.0, 0.085, 0.0), leaf_mat)
	pad.scale = Vector3(0.74, 0.075, 0.46)
	pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var rib_mat := Scenery.material(Color("#2f6b3a"), 0.0)
	var rib := Scenery.box(glide_leaf, Vector3(0.045, 0.03, 0.78), Vector3(0.0, 0.118, 0.0), rib_mat)
	rib.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stem := Scenery.box(glide_leaf, Vector3(0.03, 0.025, 0.22), Vector3(0.0, 0.114, 0.50), rib_mat)
	stem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glide_motes = MultiMeshInstance3D.new()
	glide_motes.name = "GlideMotes"
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var mote := SphereMesh.new()
	mote.radius = 0.045
	mote.height = 0.09
	mote.radial_segments = 5
	mote.rings = 3
	mote.material = Scenery.material(Color("#fff0a8"), 1.6)
	mm.mesh = mote
	mm.instance_count = GLIDE_MOTES
	for i in GLIDE_MOTES:
		mm.set_instance_transform(i, Transform3D(Basis(), Vector3(0.0, -100.0, 0.0)))
	glide_motes.multimesh = mm
	glide_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	glide_motes.visible = false
	add_child(glide_motes)


func _hide_glide_leaf() -> void:
	if is_instance_valid(glide_leaf):
		glide_leaf.visible = false
		glide_leaf.rotation = Vector3.ZERO
	if is_instance_valid(glide_motes):
		glide_motes.visible = false


func _update_glide_leaf(on: bool, delta: float) -> void:
	if is_instance_valid(glide_leaf):
		glide_leaf.visible = on and third_person
		if glide_leaf.visible and not reduced_motion:
			_glide_leaf_t += delta
			glide_leaf.rotation.z = sin(_glide_leaf_t * 9.0) * 0.07
			glide_leaf.rotation.x = sin(_glide_leaf_t * 7.0 + 0.6) * 0.05
		else:
			glide_leaf.rotation = Vector3.ZERO
	if is_instance_valid(glide_motes):
		var trail := on and third_person and not reduced_motion and is_instance_valid(glide_leaf)
		glide_motes.visible = trail
		if trail:
			var mm := glide_motes.multimesh
			var origin := glide_leaf.global_position + Vector3(0.0, 0.30, 0.0)
			var flat := Vector3(velocity.x, 0.0, velocity.z)
			var back := -flat.normalized() if flat.length() > 0.1 else basis.z
			var side := back.cross(Vector3.UP).normalized()
			for i in GLIDE_MOTES:
				var phase := fmod(_glide_leaf_t * 1.15 + float(i) / float(GLIDE_MOTES), 1.0)
				var at := origin + back * (0.35 + phase * 3.0) + side * sin(phase * 6.283 + float(i) * 1.7) * (0.22 + 0.32 * phase) + Vector3.UP * ((1.0 - phase) * 0.26 - phase * 0.34)
				var size := maxf((1.0 - phase) * 0.9, 0.05)
				mm.set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * size), at))
