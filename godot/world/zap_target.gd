class_name ZapTarget
extends StaticBody3D

signal zapped

## Zappable props live on layer 2, which the explorer's aim ray sees. The
## explorer's walking body masks only layer 1 (terrain and world structure), so
## a target is never a walking obstacle. Keep that split explicit: a target is
## for the ray, not for the capsule.
##
## 731: a target whose box can wrap the child (the Hollow moon) sets
## inside_reachable. Its eye/head-origin shot may then land on it from inside
## the box; every other target keeps the old from-outside rule.
var inside_reachable := false


func _init(size := Vector3.ONE) -> void:
	collision_layer = 2
	collision_mask = 0
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	add_child(collider)


func zap() -> void:
	zapped.emit()
	var explorer := get_tree().get_first_node_in_group("explorer")
	if explorer != null and explorer.get("reduced_motion") == true:
		return
	# Reuse the explorer's prewarmed sparkle. Building a fresh emitter,
	# mesh and material here made the first successful zap compile a new
	# pipeline on the beat; the reusable one is warmed under the boot veil.
	if explorer != null and explorer.has_method("spawn_hit_burst"):
		explorer.spawn_hit_burst(global_position)
		return
	var burst := CPUParticles3D.new()
	burst.amount = 14
	burst.lifetime = 0.55
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.local_coords = false
	burst.direction = Vector3.UP
	burst.spread = 75.0
	burst.initial_velocity_min = 0.8
	burst.initial_velocity_max = 2.2
	burst.gravity = Vector3(0, -2.4, 0)
	burst.scale_amount_min = 0.3
	burst.scale_amount_max = 0.75
	burst.color = Color("#ffe9a8")
	var spark := SphereMesh.new()
	spark.radius = 0.045
	spark.height = 0.09
	spark.radial_segments = 5
	spark.rings = 3
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#fff2b4")
	material.emission_enabled = true
	material.emission = Color("#ffe9a8")
	material.emission_energy_multiplier = 1.4
	spark.material = material
	burst.mesh = spark
	get_parent().add_child(burst)
	burst.global_position = global_position
	burst.emitting = true
	burst.finished.connect(burst.queue_free)
