class_name ZapTarget
extends StaticBody3D

signal zapped

## A target on this layer is still seen by the explorer's aim ray, but the
## explorer's body does not collide with it. Use it for scenery-scale toys
## such as the island hourglass so walking never catches on a decorative prop.
const PASSABLE_LAYER := 8


func _init(size := Vector3.ONE) -> void:
	collision_layer = 2
	collision_mask = 0
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	collider.shape = box
	add_child(collider)


func make_passable() -> void:
	collision_layer = PASSABLE_LAYER


func zap() -> void:
	zapped.emit()
	var explorer := get_tree().get_first_node_in_group("explorer")
	if explorer != null and explorer.get("reduced_motion") == true:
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
