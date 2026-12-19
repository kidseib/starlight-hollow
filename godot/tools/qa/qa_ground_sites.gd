extends "res://tools/qa/qa_base.gd"

## The five remaining elevate-to-eye suspects, measured one place at a time.
##
## `MeadowRouteLure._ground()` took the first downward hit, which at the spawn is
## the child's own body, and put the first worn disc at eye height. The same
## first-hit pattern sits in five other places. This probe asks each of them the
## same question, on the live world:
##
##   1. What does the site's own ray return with the child standing on the spot
##      (body) and what does it return with that named collider switched off
##      (hidden)? A body minus hidden of about 1.7-2.1 m is the eye-height lift.
##   2. Where does the prop that the site placed actually sit against the
##      ground-only height? A prop_delta near the body lift is a real float.
##
## Nothing is hidden by looking away: a mesh's visibility does not move its
## collider, so the named collider is switched to layer 0 for one call and put
## back. The numbers, not a picture, decide.

const EYE_BAND := Vector2(1.4, 2.3)

var lines := 0


func _scenario() -> void:
	await _wait_playing()
	_check(explorer.active, "The world is playing")
	await _meadow_sites()
	if await _travel("grove"):
		await _grove_sites()
	else:
		_check(false, "The probe reached the Grove")
	print("SITES_DONE lines=%d" % lines)
	_complete()


func _wait_playing() -> void:
	var waited := 0
	while waited < 3600:
		var veil_up: bool = is_instance_valid(game.hud) and game.hud.get_node_or_null("FirstViewWarmupVeil") != null
		if is_instance_valid(explorer) and explorer.active and not veil_up:
			break
		await physics_frame
		waited += 1
	await _seconds(2.0)


func _meadow_sites() -> void:
	var spawn: Vector3 = AdventureContent.vec(game.catalog.zones["meadow"].spawn)
	await _line("A", game, "_ground_at", "spawn", spawn.x, spawn.z, null)
	# A: every fixed place meadow.gd asks for a height.
	var sockets: Node3D = game.get("sockets")
	if is_instance_valid(sockets):
		await _line("A", game, "_ground_at", "sockets", sockets.global_position.x, sockets.global_position.z, sockets)
	var reward: Node3D = game.get("star_reward")
	if is_instance_valid(reward):
		await _line("A", game, "_ground_at", "star_reward", reward.global_position.x, reward.global_position.z, reward)
	var mossy: Node3D = game.get("mossy_creature")
	if is_instance_valid(mossy):
		await _line("A", game, "_ground_at", "mossy", mossy.global_position.x, mossy.global_position.z, mossy)
	for z in [4.0, 6.8, 9.6]:
		await _line("A", game, "_ground_at", "z%.1f" % z, 0.0, z, null)

	# D: the return lantern sets its own origin from the first hit.
	var lantern: Node3D = game.get("meadow_return_lantern")
	if is_instance_valid(lantern):
		await _line("D", lantern, "_ground", "lantern", lantern.global_position.x, lantern.global_position.z, lantern)
	else:
		print("SITE site=D label=lantern missing")

	# E: every sunbeam asks for a height before it lifts a prop off it.
	var opening: Node3D = game.get("opening")
	if is_instance_valid(opening):
		var beams := 0
		for node: Node in opening.get_children():
			if not (node is Node3D) or not node.has_meta("base"):
				continue
			var at: Vector3 = (node as Node3D).global_position
			await _line("E", opening, "_ground", "beam-%s" % node.name, at.x, at.z, node as Node3D)
			beams += 1
		print("SITE site=E beams=%d" % beams)
	else:
		print("SITE site=E label=opening missing")




func _grove_sites() -> void:
	var story: Node = game.island.grove_story
	if not is_instance_valid(story):
		print("SITE site=B label=grove_story missing")
		return
	var arch: Vector3 = story._arch_position()
	await _line("B", story, "_ground", "arch", arch.x, arch.z, null)
	var guardian: Node3D = story.get("guardian")
	if is_instance_valid(guardian):
		await _line("B", story, "_ground", "guardian", guardian.global_position.x, guardian.global_position.z, guardian)
	var glade: Node3D = story.get("glade")
	if is_instance_valid(glade):
		await _line("B", story, "_ground", "glade", glade.global_position.x, glade.global_position.z, glade)
	# C: the island scatter sets every flower, shrub, rock, mushroom and tree from
	# the same first-hit ray. Audit the instances themselves, not the function.
	var found := 0
	for node: Node in game.island.find_children("*", "StorybookScenery", true, false):
		if node is StorybookScenery:
			await _scenery_audit("C", node as StorybookScenery)
			found += 1
	if found == 0:
		print("SITE site=C label=scenery missing")
	# B's own scatter: the clearing carpet, hundreds of placements one frame after
	# the child lands. This is where a body hit would show first.
	var tufts := game.island.find_child("ClearingTufts", true, false) as MultiMeshInstance3D
	if is_instance_valid(tufts):
		await _mesh_audit("B", "tufts", tufts)
	else:
		print("SITE site=B label=tufts missing")
	# 351: the Grove no longer builds the three shared mushroom/petal layers, so
	# those per-layer checks are gone; audit the replacement Grove art instead
	# with the same ground-only measure, keeping the check count and raising
	# coverage of the new pieces rather than dropping any check.
	var caps := game.island.find_child("GroveStorycaps", true, false) as MultiMeshInstance3D
	if is_instance_valid(caps):
		await _mesh_audit("C", "GroveStorycaps", caps)
	else:
		_check(false, "C GroveStorycaps: present")
	# 444: the 18 GroveEdges kerb box stones are deleted. One check keeps the same
	# count as the old mesh audit and fails if the node comes back.
	var edges: Node = game.island.find_child("GroveEdges", true, false)
	_check(edges == null, "C GroveEdges: the 18 kerb box stones are removed")
	var shrine := game.island.find_child("GroveStorybookShrine", true, false) as Node3D
	if is_instance_valid(shrine):
		var foot_ground := GroundProbe.height(shrine, shrine.global_position.x, shrine.global_position.z)
		var foot_gap := shrine.global_position.y - foot_ground
		_check(absf(foot_gap) <= 0.06, "C GroveStorybookShrine: foot sits on ground (%.3f m)" % foot_gap)
	else:
		_check(false, "C GroveStorybookShrine: present")


## One place: the site's own answer, the body answer, the hidden answer, and the
## prop's real height against the ground-only height.
func _line(site: String, host: Node, method: String, label: String, x: float, z: float, prop: Node3D) -> void:
	if not host.has_method(method):
		print("SITE site=%s label=%s missing_method=%s" % [site, label, method])
		return
	var ground := GroundProbe.height(host as Node3D, x, z)
	var naive := float(host.call(method, x, z))
	var keep := explorer.global_position
	var keep_vel := explorer.velocity
	var away := Vector2(keep.x - x, keep.z - z).length()
	# Stand the child on the spot so the site's ray meets its own body, the way
	# the spawn disc met it in 11.33.
	explorer.global_position = Vector3(x, ground + 0.06, z)
	explorer.velocity = Vector3.ZERO
	await _frames(5)
	var body := float(host.call(method, x, z))
	var hit := _hit_node(x, z)
	var hit_name := "none"
	var off := "none"
	var hidden := body
	if hit != null:
		hit_name = str(hit.name)
		var body_node := hit as CollisionObject3D
		if body_node != null:
			var layer := body_node.collision_layer
			body_node.collision_layer = 0
			await _frames(1)
			hidden = float(host.call(method, x, z))
			body_node.collision_layer = layer
			off = str(hit.get_path())
	explorer.global_position = keep
	explorer.velocity = keep_vel
	await _frames(2)
	var prop_y := NAN
	if is_instance_valid(prop):
		prop_y = prop.global_position.y
	var lift := body - ground
	# The verdict is about today's placement, not about the child: the body lift
	# is a constant of the capsule. `picked` means the site's own first hit is not
	# ground, so the prop it placed does not stand where the code means it to.
	var verdict := "clean"
	if absf(naive - ground) > 0.6:
		verdict = "picked"
	elif lift >= EYE_BAND.x and lift <= EYE_BAND.y:
		verdict = "body-only"
	print("SITE site=%s label=%s ground=%.3f naive=%.3f naive_delta=%.3f body=%.3f body_delta=%.3f hidden=%.3f hit=%s off=%s prop=%.3f prop_delta=%.3f stand_away=%.1f verdict=%s" % [
		site, label, ground, naive, naive - ground, body, lift, hidden, hit_name, off, prop_y, prop_y - ground, away, verdict,
	])
	_check(lift <= 0.02, "%s %s: the ground ray skips the child's body (%.3f vs %.3f)" % [site, label, body, ground])
	_check(absf(naive - ground) <= 0.6, "%s %s: the site's first hit is the ground (%.3f vs %.3f)" % [site, label, naive, ground])
	lines += 1


func _hit_node(x: float, z: float) -> Node:
	var ray := PhysicsRayQueryParameters3D.create(Vector3(x, 60.0, z), Vector3(x, -60.0, z), 1 | 4)
	var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		return null
	return hit["collider"] as Node


## Every instance of every scatter mesh, against the ground-only height. The
## first-hit ray only misplaces the props that land on a non-ground collider, so
## this counts exactly those: an instance more than 0.5 m above its ground.
func _scenery_audit(site: String, scenery: StorybookScenery) -> void:
	var meshes := 0
	for node: Node in scenery.find_children("*", "MultiMeshInstance3D", true, false):
		var item := node as MultiMeshInstance3D
		if item == null:
			continue
		await _mesh_audit(site, String(item.name), item)
		meshes += 1
	print("SITE site=%s scenery meshes=%d" % [site, meshes])
	lines += 1


func _mesh_audit(site: String, label: String, item: MultiMeshInstance3D) -> void:
	if item.multimesh == null:
		return
	var count := item.multimesh.instance_count
	if count <= 0:
		return
	var mesh_proud := 0
	var mesh_worst := 0.0
	var worst_at := Vector3.ZERO
	for i in mini(count, 800):
		var at: Vector3 = item.global_transform * item.multimesh.get_instance_transform(i).origin
		var gap := at.y - GroundProbe.height(item, at.x, at.z)
		if gap > 0.5:
			mesh_proud += 1
			if gap > mesh_worst:
				mesh_worst = gap
				worst_at = at
	print("SITE site=%s mesh=%s instances=%d proud=%d worst=%.2f at=%s" % [site, label, mini(count, 800), mesh_proud, mesh_worst, str(worst_at.round())])
	_check(mesh_proud == 0, "%s %s: no instance sits proud (%d of %d)" % [site, label, mesh_proud, mini(count, 800)])


func _travel(zone: String) -> bool:
	if game.island.id == zone:
		return true
	game.island.portal_reached.emit(zone)
	for i in 600:
		if game.island.id == zone:
			await _frames(90)
			return true
		await physics_frame
	return false
