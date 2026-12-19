extends "res://tools/qa/qa_base.gd"

## Piece 448: the hero child model. Guards the asset contract the game relies on:
## one skinned mesh, one surface, one material, one texture atlas, 10k-15k
## triangles, the 22 exact rig bones and the 18 exact clip names explorer.gd
## plays, and the two tool sockets (hand.R and hand.L). The held-tool seat,
## muzzle and animation checks live in qa_435_animations.gd; this probe is the
## model/rig identity bar.
##
## Run: qa.ps1 -Scenario tools/qa/qa_448_child_model.gd

const BONES := [
	"root", "hips", "spine", "chest", "cape_a", "cape_b", "neck", "head",
	"shoulder.L", "upper_arm.L", "forearm.L", "hand.L",
	"shoulder.R", "upper_arm.R", "forearm.R", "hand.R",
	"thigh.L", "shin.L", "foot.L", "thigh.R", "shin.R", "foot.R",
]
const CLIPS := [
	"idle", "run", "jump_up", "fall", "land", "glide", "grab", "pull_up", "interact",
	"idle_hold", "run_hold", "jump_hold", "fall_hold", "land_hold", "glide_hold",
	"grab_hold", "pull_up_hold", "interact_hold",
]
const TRIS_MIN := 10000
const TRIS_MAX := 15000
const ATLAS_MIN := 256
const HEIGHT_MIN := 1.60
const HEIGHT_MAX := 1.85

var ex
var mesh_node: MeshInstance3D
var shape: Mesh
var skel: Skeleton3D
var player: AnimationPlayer


func _scenario() -> void:
	await _skip_cinematic()
	for i in 2400:
		if game.hud.get_node_or_null("FirstViewWarmupVeil") == null:
			break
		await _frames(1)
	ex = game.explorer
	await _settle()
	mesh_node = null
	for node in ex.body.find_children("*", "MeshInstance3D", true, false):
		mesh_node = node as MeshInstance3D
		break
	skel = ex.body_skeleton
	player = ex.body_player
	_check(mesh_node != null and mesh_node.mesh != null, "the child body carries one visible skinned mesh")
	if mesh_node == null or mesh_node.mesh == null:
		_complete()
		return
	shape = mesh_node.mesh
	_check(skel != null, "the Skeleton3D is present")
	_check(player != null, "the AnimationPlayer is present")
	_check_surfaces()
	_check_triangles()
	_check_bones()
	_check_clips()
	_check_tools_attached()
	_complete()


func _settle() -> void:
	ex.thumb = Vector2.ZERO
	ex.jump_hold = false
	ex.crouch_finger = -1
	for i in 360:
		await physics_frame
		if ex.is_on_floor() and not ex.gliding and ex.velocity.length() < 0.3 and ex.land_timer <= 0.0 and ex.crouch_blend <= 0.0:
			break
	await _frames(10)


func _check_surfaces() -> void:
	var surfaces := shape.get_surface_count()
	_check(surfaces == 1, "the body is one surface (%d)" % surfaces)
	var extra := 0
	for node in ex.body.find_children("*", "MeshInstance3D", true, false):
		if ex.held_blaster_bone == null or not ex.held_blaster_bone.is_ancestor_of(node):
			extra += 1
	var atlas_count := 0
	for s in surfaces:
		var mat: Material = shape.surface_get_material(s)
		_check(mat != null, "surface %d has a material" % s)
		if mat is BaseMaterial3D:
			var bm := mat as BaseMaterial3D
			_check(bm.albedo_texture != null, "surface %d has a texture atlas" % s)
			if bm.albedo_texture != null:
				atlas_count += 1
				var w := bm.albedo_texture.get_width()
				var h := bm.albedo_texture.get_height()
				print("QA448 atlas=%dx%d" % [w, h])
				_check(w >= ATLAS_MIN and h >= ATLAS_MIN and w == h, "the atlas is a square image at least %d px (%dx%d)" % [ATLAS_MIN, w, h])
	_check(extra == 1, "the body has no extra mesh pieces besides the held tools (%d)" % extra)
	print("QA448 surfaces=%d atlases=%d" % [surfaces, atlas_count])


func _check_triangles() -> void:
	var tris := 0
	for s in shape.get_surface_count():
		var arrays := shape.surface_get_arrays(s)
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		if idx.size() > 0:
			tris += idx.size() / 3
		else:
			tris += (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	var bounds := shape.get_aabb()
	print("QA448 tris=%d height=%.3f sole_y=%.3f" % [tris, bounds.end.y, bounds.position.y])
	_check(tris >= TRIS_MIN and tris <= TRIS_MAX, "the body is %d triangles (range %d-%d)" % [tris, TRIS_MIN, TRIS_MAX])
	_check(bounds.end.y >= HEIGHT_MIN and bounds.end.y <= HEIGHT_MAX, "the body stands %.2f m tall (range %.2f-%.2f)" % [bounds.end.y, HEIGHT_MIN, HEIGHT_MAX])
	_check(absf(bounds.position.y) < 0.02, "the soles sit on the origin (%.3f m)" % bounds.position.y)


func _check_bones() -> void:
	if skel == null:
		return
	var count := skel.get_bone_count()
	var missing: Array = []
	for bone_name: String in BONES:
		if skel.find_bone(bone_name) < 0:
			missing.append(bone_name)
	print("QA448 bones=%d missing=%s" % [count, str(missing)])
	_check(count == BONES.size(), "the rig has %d bones (expected %d)" % [count, BONES.size()])
	_check(missing.is_empty(), "every exact rig bone name is present (missing %s)" % str(missing))


func _check_clips() -> void:
	if player == null:
		return
	var listed := player.get_animation_list()
	var missing: Array = []
	for clip_name: String in CLIPS:
		if not listed.has(clip_name):
			missing.append(clip_name)
	print("QA448 clips=%d missing=%s" % [listed.size(), str(missing)])
	_check(missing.is_empty(), "every exact clip name is present (missing %s)" % str(missing))
	for clip_name in ["idle", "run", "fall", "glide"]:
		var anim := player.get_animation(clip_name)
		_check(anim != null and anim.loop_mode == Animation.LOOP_LINEAR, "the %s loop is set to loop" % clip_name)
	_check(player.is_playing() and player.current_animation == "idle", "the body idles in third person (%s)" % player.current_animation)


func _check_tools_attached() -> void:
	if skel == null:
		return
	var hand_r := skel.find_bone("hand.R")
	var hand_l := skel.find_bone("hand.L")
	_check(hand_r >= 0 and hand_l >= 0, "both hand sockets exist")
	_check(ex.held_blaster_bone != null and ex.held_blaster_bone.bone_name == "hand.R", "the held tool bone rides hand.R")
	_check(ex.held_blaster != null and ex.held_whisk != null, "the Starbolt and Leafwhisk are attached to the hand")
	_check(ex.sail != null and ex.sail_hand == hand_l, "the glide sail is bound to hand.L")
	# The grip contract from 435 must still hold on the new mesh.
	await _frames(2)
	var tool_gap := 9.0
	for tool in ["blaster", "whisk"]:
		var prop: Node3D = ex.held_whisk if tool == "whisk" else ex.held_blaster
		if prop == null:
			continue
		var bone: int = hand_r
		var hand_at: Vector3 = skel.global_transform * skel.get_bone_global_pose(bone).origin
		var grip: Vector3 = prop.global_transform * (Vector3(0.0, -0.17, 0.0) if tool == "blaster" else Vector3(0.0, -0.16, 0.0))
		tool_gap = minf(tool_gap, grip.distance_to(hand_at))
	print("QA448 tool_gap=%.4f" % tool_gap)
	_check(tool_gap <= 0.08, "a held tool sits in the palm of hand.R (%.4f m, max 0.08)" % tool_gap)
