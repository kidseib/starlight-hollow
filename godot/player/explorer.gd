class_name Explorer
extends CharacterBody3D

signal narration_requested
signal pause_requested
signal target_changed(target: ZapTarget)
signal tool_changed(is_whisk: bool)
signal codex_requested
signal zap_fired
signal jumped
signal landed

@onready var camera: Camera3D = $Camera
@onready var blaster: Node3D = $Camera/Blaster
@onready var aim: RayCast3D = $Camera/Aim
var active := false
var touch_mode := false
var move_finger := -1
var look_finger := -1
var zap_finger := -1
var thumb := Vector2.ZERO
var current_target: ZapTarget
var pending_zap := false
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
var whisk_swing := 0.0
var whisk_particles: CPUParticles3D
var hit_burst: CPUParticles3D
var muzzle: Node3D
var muzzle_glow: MeshInstance3D
var blaster_home := Vector3(0.42, -0.36, -0.92)
var blaster_rest_yaw := -0.279
var look_sway := Vector2.ZERO
var fov_kick := 0.0
var camera_push := Vector3.ZERO
var _camera_probe: SphereShape3D
const WALK_SPEED := 5.4
const GROUND_ACCEL := 52.0
const AIR_ACCEL := 28.0
const GROUND_FRICTION := 58.0
const GRAVITY := 18.0
const JUMP_SPEED := 6.2
const CAMERA_CLEARANCE := 0.17


func _ready() -> void:
	add_to_group("explorer")
	_camera_probe = SphereShape3D.new()
	_camera_probe.radius = CAMERA_CLEARANCE
	floor_snap_length = 0.45
	floor_max_angle = deg_to_rad(52.0)
	floor_constant_speed = true
	touch_mode = OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	whisk = load("res://assets/models/leafwhisk.glb").instantiate()
	camera.add_child(whisk)
	whisk.position = Vector3(0.52, -0.41, -0.79)
	whisk.rotation.y = 0.48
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


func set_active(value: bool) -> void:
	active = value
	blaster.visible = value and not using_whisk
	whisk.visible = value and using_whisk
	var force_visible := OS.get_environment("STARLIGHT_QA_FORCE_VISIBLE_MOUSE") == "1"
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if value and not touch_mode and not force_visible else Input.MOUSE_MODE_VISIBLE
	move_finger = -1
	look_finger = -1
	zap_finger = -1
	jump_finger = -1
	thumb = Vector2.ZERO
	pending_zap = false
	pending_jump = false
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
	}


func _input(event: InputEvent) -> void:
	if not active:
		return
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		if not touch_mode:
			touch_mode = true
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_handle_touch(event)
		get_viewport().set_input_as_handled()
	elif event is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or qa_look_input):
		_look(event.relative * 0.0027)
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
			if event.index == look_finger:
				look_finger = -1
			return
		if event.position.distance_to(spots.zap) < 54 and zap_finger == -1:
			zap_finger = event.index
			pending_zap = true
		elif event.position.distance_to(spots.tool) < 39:
			_switch_tool()
		elif event.position.distance_to(spots.jump) < 42:
			jump_finger = event.index
			jump_hold = true
			pending_jump = true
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
	elif event is InputEventScreenDrag:
		if event.index == move_finger:
			thumb = ((event.position - Vector2(spots.move)) / 56.0).limit_length()
		elif event.index == look_finger:
			_look(event.relative * 0.005)


func _physics_process(delta: float) -> void:
	if not active:
		return
	var move := Input.get_vector("left", "right", "forward", "back") + thumb
	var joy := Input.get_connected_joypads()
	if not joy.is_empty():
		move += _stick(joy[0], JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
		_look(_stick(joy[0], JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y) * delta * 2.1)
	move = move.limit_length()
	var direction := basis * Vector3(move.x, 0, move.y)
	var grounded := is_on_floor()
	var accel := GROUND_ACCEL if grounded else AIR_ACCEL
	if direction.length_squared() > 0.001:
		velocity.x = move_toward(velocity.x, direction.x * WALK_SPEED, accel * delta)
		velocity.z = move_toward(velocity.z, direction.z * WALK_SPEED, accel * delta)
	else:
		var drag := GROUND_FRICTION if grounded else AIR_ACCEL * 0.35
		velocity.x = move_toward(velocity.x, 0.0, drag * delta)
		velocity.z = move_toward(velocity.z, 0.0, drag * delta)
	coyote = 0.16 if grounded else maxf(0.0, coyote - delta)
	jump_buffer = 0.18 if pending_jump else maxf(0.0, jump_buffer - delta)
	if not grounded:
		velocity.y -= GRAVITY * delta
		var holding_jump := jump_hold or Input.is_action_pressed("jump")
		if velocity.y > 0.0 and not holding_jump:
			velocity.y = move_toward(velocity.y, 0.0, GRAVITY * 0.8 * delta)
	if jump_buffer > 0.0 and (grounded or coyote > 0.0):
		velocity.y = JUMP_SPEED
		jump_buffer = 0.0
		coyote = 0.0
		landing_dip = -0.045
		jumped.emit()
	pending_jump = false
	var fall_speed := velocity.y
	var was_floor := is_on_floor()
	move_and_slide()
	was_grounded = is_on_floor()
	if was_grounded and not was_floor and fall_speed < -2.0:
		landing_dip = -0.085 if fall_speed < -7.0 else -0.05
		landed.emit()
	landing_dip = move_toward(landing_dip, 0.0, delta * 4.0)
	head_bob += delta * velocity.length() * (2.0 if was_grounded else 0.0)
	var bob := 0.0 if reduced_motion or not was_grounded else sin(head_bob) * 0.022
	var eye_height := 1.42 + bob + landing_dip
	camera.position = Vector3(0, eye_height, 0) + camera_push
	_resolve_camera_collision(delta, eye_height)
	aim.force_raycast_update()
	var target := aim.get_collider() as ZapTarget
	if not target and aim_assist and not using_whisk and pending_zap:
		target = _assist_target()
	if target != current_target:
		current_target = target
		target_changed.emit(target)
	recoil = move_toward(recoil, 0.0, delta * 5.4)
	look_sway = look_sway.lerp(Vector2.ZERO, 1.0 - exp(-delta * 13.0))
	var stride := clampf(velocity.length() / WALK_SPEED, 0.0, 1.0)
	var breathe := 0.0 if reduced_motion else sin(Time.get_ticks_msec() * 0.0016) * 0.0022
	var step_bob := 0.0 if reduced_motion else sin(head_bob) * 0.006 * stride
	blaster.position = blaster_home + Vector3(-look_sway.x * 0.09, -look_sway.y * 0.07 + breathe + step_bob, recoil * (0.0 if reduced_motion else 0.13))
	blaster.rotation = Vector3(-look_sway.y * 0.26, blaster_rest_yaw + look_sway.x * 0.34, look_sway.x * 0.46)
	fov_kick = move_toward(fov_kick, 0.0, delta * 6.0)
	camera.fov = 70.0 + fov_kick
	var strafe := velocity.dot(basis.x)
	camera.rotation.z = lerp_angle(camera.rotation.z, -strafe * 0.0045, 1.0 - exp(-delta * 7.0))
	if is_instance_valid(muzzle_glow):
		var charge := 1.0 if current_target != null and not using_whisk else 0.0
		var alive := 1.0 + (0.0 if reduced_motion else sin(Time.get_ticks_msec() * 0.006) * 0.14)
		muzzle_glow.scale = Vector3.ONE * (0.62 + charge * 0.42 + recoil * 0.85) * alive
	if pending_zap:
		pending_zap = false
		if not using_whisk:
			recoil = 1.0
			fov_kick = -1.6
			_zap_flash()
			zap_fired.emit()
			if current_target:
				current_target.zap()
		else:
			whisk_swing = 1.0
			if current_target and current_target.has_meta("whisk"):
				current_target.zap()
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
	for _iteration in 3:
		var query := PhysicsShapeQueryParameters3D.new()
		query.shape = _camera_probe
		query.collision_mask = 1
		query.collide_with_areas = false
		query.collide_with_bodies = true
		query.transform = Transform3D(Basis.IDENTITY, safe)
		query.exclude = [get_rid()]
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


func _stick(device: int, x: JoyAxis, y: JoyAxis) -> Vector2:
	var axes := Vector2(Input.get_joy_axis(device, x), Input.get_joy_axis(device, y))
	var strength := clampf((axes.length() - 0.19) / 0.81, 0.0, 1.0)
	return axes.normalized() * strength


func _look(amount: Vector2) -> void:
	rotate_y(-amount.x * sensitivity)
	camera.rotation.x = clampf(camera.rotation.x - amount.y * sensitivity, -1.32, 1.32)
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


func _zap_flash() -> void:
	var endpoint := aim.get_collision_point() if aim.is_colliding() else aim.to_global(aim.target_position)
	var hue := fmod(Time.get_ticks_msec() * 0.001, 1.0) if rainbow else 0.13
	var tint := Color.from_hsv(hue, 0.62 if rainbow else 0.55, 1.0)
	# The head plus two shrinking tails read as a friendly comet. All three
	# share the same short life and never survive the shot.
	for i in 3:
		var radius := 0.085 if i == 0 else 0.052 - i * 0.011
		var bolt := Scenery.orb(get_parent(), radius, Vector3.ZERO, Scenery.material(tint, 1.0))
		bolt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bolt.global_position = muzzle.global_position
		var flash := bolt.create_tween()
		if i > 0:
			flash.tween_interval(0.012 * i)
		flash.tween_property(bolt, "global_position", endpoint, 0.11)
		# End at a tiny non-zero scale: an exact zero basis is singular and can
		# produce engine `det == 0` warnings during tween teardown.
		flash.tween_property(bolt, "scale", Vector3.ONE * 0.01, 0.07)
		flash.tween_callback(bolt.queue_free)


func zap_held() -> bool:
	return active and (zap_finger >= 0 or (not touch_mode and Input.is_action_pressed("zap")))


func _switch_tool() -> void:
	using_whisk = not using_whisk
	whisk.visible = active and using_whisk
	blaster.visible = active and not using_whisk
	pending_zap = false
	tool_changed.emit(using_whisk)


func _assist_target() -> ZapTarget:
	var start := camera.global_position
	var axes := camera.global_basis
	var endpoint := start - axes.z * 15.0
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
