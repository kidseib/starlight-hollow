extends "res://tools/qa/qa_base.gd"

## Piece 736 audit probe: independent checks on 735.
## Mode fixes: court orb seat/stem geometry, material, triangle cost, kerb fit.
## Mode camscan: chase camera vs the six moon stone meshes over a stand/yaw/pitch
##   sweep, with the new group exclude and with the old child-only exclude.
## Mode moonface: from inside the moon target box, aim at points on the visible
##   moon face and ring (not only the target centre) and read whether the moon
##   wonder fires, first and third person.
## Env: STARLIGHT_QA_736_MODE = fixes | camscan | moonface | all.
## Args: <still_dir> (unused).

const DRESS := "HollowDress727"
const OBS := Vector2(10.0, 23.0)

var tag := "run"
var mode := "all"
var island_root: Node = null
var last_narrated: Array = []


func _scenario() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		pass
	mode = OS.get_environment("STARLIGHT_QA_736_MODE")
	if mode.is_empty():
		mode = "all"
	await _skip_cinematic()
	for i in 300:
		if explorer.active:
			break
		_play()
		await _frames(2)
	_play()
	await _seconds(0.5)
	game._load_island("hollow")
	await _wait_island("hollow")
	_play()
	game.hud.visible = false
	await _frames(8)
	if not explorer.third_person:
		explorer.toggle_view()
		await _frames(6)
	var island = game.island
	_check(island != null and island.id == "hollow", "736 loaded Lantern Hollow (%s)" % str(island.id if island != null else "none"))
	print("QA736 window mode=%s image=%dx%d display=%s version=%s merge=%s" % [
		mode, root.get_texture().get_width(), root.get_texture().get_height(),
		DisplayServer.get_name(), str(ProjectSettings.get_setting("application/config/version", "?")),
		"off" if OS.get_environment("STARLIGHT_QA_NO_MERGE") == "1" else "on"])
	island_root = island
	last_narrated = []
	if island.has_signal("narrated") and not island.narrated.is_connected(_on_narrated):
		island.narrated.connect(_on_narrated)
	if mode == "fixes" or mode == "all":
		_fixes736(island)
	if mode == "camscan" or mode == "all":
		await _camscan736(island)
	if mode == "moonface" or mode == "all":
		await _moonface736(island)
	if mode == "batches":
		_batches736(island)
	_check(true, "736 probe mode %s finished" % mode)
	_complete()


func _on_narrated(lines: Array) -> void:
	last_narrated = lines.duplicate()


func _play() -> void:
	if is_instance_valid(game.cinematic) and game.cinematic.playing:
		game.cinematic.finish()
	if is_instance_valid(game.hud):
		game.hud.hide_menu()
		game.hud.visible = false
	paused = false
	explorer.set_active(true)


func _wait_island(id: String) -> void:
	var until := Time.get_ticks_msec() + 40000
	while Time.get_ticks_msec() < until:
		if is_instance_valid(game.island) and game.island.id == id and explorer.active \
				and not bool(game.warmup_running) and not bool(game.travel_queued) \
				and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
				and game.find_child("LoadingSplash", true, false) == null:
			break
		await process_frame
	await _seconds(1.0)
	_play()
	game.hud.visible = false


func _gy(island, x: float, z: float) -> float:
	var h := float(island._terrain_height(x, z))
	if not is_finite(h) or h == INF:
		h = float(island._ground_at(x, z))
	return h


func _box_of(mi: MeshInstance3D) -> Array:
	var xf: Transform3D = mi.global_transform
	var aabb: AABB = mi.mesh.get_aabb()
	var lo := Vector3(1.0e9, 1.0e9, 1.0e9)
	var hi := Vector3(-1.0e9, -1.0e9, -1.0e9)
	for k in 8:
		var local := aabb.position + Vector3(aabb.size.x if k & 1 else 0.0, aabb.size.y if k & 2 else 0.0, aabb.size.z if k & 4 else 0.0)
		var w: Vector3 = xf * local
		lo = Vector3(minf(lo.x, w.x), minf(lo.y, w.y), minf(lo.z, w.z))
		hi = Vector3(maxf(hi.x, w.x), maxf(hi.y, w.y), maxf(hi.z, w.z))
	return [lo, hi]


func _mat_hex(mi: MeshInstance3D) -> String:
	if mi.mesh == null or mi.mesh.get_surface_count() == 0:
		return "?"
	var m: Material = mi.get_active_material(0)
	if m is StandardMaterial3D:
		return "#" + (m as StandardMaterial3D).albedo_color.to_html(false)
	return m.get_class() if m != null else "none"


func _mat_id(mi: MeshInstance3D) -> int:
	var m: Material = mi.get_active_material(0)
	return m.get_instance_id() if m != null else 0


func _fixes736(island) -> void:
	var grp: Node = island.find_child(DRESS, true, false)
	var pieces := {}
	for node in grp.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi.mesh == null or not mi.is_visible_in_tree():
			continue
		pieces[String(mi.name)] = mi
	var bodies_in_dress: int = grp.find_children("*", "StaticBody3D", true, false).size()
	var lights_in_dress: int = grp.find_children("*", "Light3D", true, false).size()
	var shadow_on := 0
	for n2 in pieces.values():
		var m2 := n2 as MeshInstance3D
		if m2.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			shadow_on += 1
	print("QA736 fixes pieces=%d dress_bodies=%d dress_lights=%d dress_shadow_on=%d all_under_Dress=%s" % [
		pieces.size(), bodies_in_dress, lights_in_dress, shadow_on,
		str((pieces["GlowSeat0"] as Node).get_parent() == grp if pieces.has("GlowSeat0") else false)])
	_check(pieces.size() == 56, "736 dress has 56 visible mesh pieces (44 + 12 new): %d" % pieces.size())
	_check(bodies_in_dress == 0 and lights_in_dress == 0, "736 dress still meshes only (0 bodies, 0 lights)")
	var kerbs: Array = []
	for k in pieces.keys():
		if String(k).begins_with("Kerb"):
			kerbs.append(pieces[k])
	var tri_seat_total := 0
	var tri_stem_total := 0
	var mat_seat_id := 0
	var mat_stem_id := 0
	var mat_kerb_id := 0
	for i in 6:
		var on := "Glow%d" % i
		var sn := "GlowSeat%d" % i
		var tn := "GlowStem%d" % i
		_check(pieces.has(on) and pieces.has(sn) and pieces.has(tn), "736 %s has orb, seat and stem" % on)
		if not (pieces.has(on) and pieces.has(sn) and pieces.has(tn)):
			continue
		var orb := pieces[on] as MeshInstance3D
		var seat := pieces[sn] as MeshInstance3D
		var stem := pieces[tn] as MeshInstance3D
		var oc: Vector3 = orb.global_position
		var gy := _gy(island, oc.x, oc.z)
		var ob := _box_of(orb)
		var sb := _box_of(seat)
		var tb := _box_of(stem)
		var olo: Vector3 = ob[0]
		var ohi: Vector3 = ob[1]
		var slo: Vector3 = sb[0]
		var shi: Vector3 = sb[1]
		var tlo: Vector3 = tb[0]
		var thi: Vector3 = tb[1]
		var o_rad := (orb.mesh as SphereMesh).radius if orb.mesh is SphereMesh else -1.0
		var s_cyl := seat.mesh as CylinderMesh
		var t_cyl := stem.mesh as CylinderMesh
		var s_rad := s_cyl.top_radius if s_cyl != null else -1.0
		var s_h := s_cyl.height if s_cyl != null else -1.0
		var s_sides := s_cyl.radial_segments if s_cyl != null else -1
		var t_rad := t_cyl.top_radius if t_cyl != null else -1.0
		var t_h := t_cyl.height if t_cyl != null else -1.0
		var t_sides := t_cyl.radial_segments if t_cyl != null else -1
		var s_tris: int = seat.mesh.get_faces().size() / 3
		var t_tris: int = stem.mesh.get_faces().size() / 3
		tri_seat_total += s_tris
		tri_stem_total += t_tris
		mat_seat_id = _mat_id(seat)
		mat_stem_id = _mat_id(stem)
		# nearest kerb centre
		var best_d := 1.0e9
		var best_k: MeshInstance3D = null
		for kv in kerbs:
			var km := kv as MeshInstance3D
			var d := Vector2(km.global_position.x - oc.x, km.global_position.z - oc.z).length()
			if d < best_d:
				best_d = d
				best_k = km
		var kb := _box_of(best_k)
		var ktop3: Vector3 = kb[1]
		var ktop: float = ktop3.y
		# seat circle inside the rotated kerb box (1.10 x 0.55 -> half 0.55 x 0.275)
		var krot: float = best_k.rotation.y
		var vv := Vector2(oc.x - best_k.global_position.x, oc.z - best_k.global_position.z)
		var kl := Vector2(vv.x * cos(krot) - vv.y * sin(krot), vv.x * sin(krot) + vv.y * cos(krot))
		var fit := minf(0.55 - absf(kl.x), 0.275 - absf(kl.y)) - s_rad
		# cone of the orb at the stem top height: sqrt(r^2 - dy^2)
		var dy: float = thi.y - oc.y
		var orb_r_at_top := sqrt(maxf(o_rad * o_rad - dy * dy, 0.0))
		if i == 0:
			mat_kerb_id = _mat_id(best_k)
		print("QA736 court orb=%s centre=(%.3f,%.3f) orb_r=%.3f orb_bottom=%+.4f orb_top=%+.4f mat=%s | seat sides=%d r=%.3f h=%.3f tris=%d bottom=%+.4f top=%+.4f mat=%s id_eq_kerb=%s | stem sides=%d r=%.3f h=%.3f tris=%d bottom=%+.4f top=%+.4f mat=%s | kerb_dist=%.4f kerb_top=%+.4f seat_on_kerb=%+.4f fit_margin=%+.4f stem_in_orb_r=%.4f orb_at_stem_top_r=%.4f" % [
			on, oc.x, oc.z, o_rad, olo.y - gy, ohi.y - gy, _mat_hex(orb),
			s_sides, s_rad, s_h, s_tris, slo.y - gy, shi.y - gy, _mat_hex(seat), str(_mat_id(best_k) == _mat_id(seat)),
			t_sides, t_rad, t_h, t_tris, tlo.y - gy, thi.y - gy, _mat_hex(stem),
			best_d, ktop - gy, slo.y - ktop, fit, t_rad, orb_r_at_top])
		_check(absf((olo.y - gy) - 0.680) <= 0.002 and absf((ohi.y - gy) - 0.920) <= 0.002, "736 %s stays at 0.680..0.920 above ground" % on)
		_check(absf(s_rad - 0.16) <= 0.0001 and absf(s_h - 0.05) <= 0.0001 and s_sides == 8, "736 %s is an 8-sided r=0.16 h=0.05 column" % sn)
		_check(absf(t_rad - 0.035) <= 0.0001 and absf(t_h - 0.51) <= 0.0001 and t_sides == 6, "736 %s is a 6-sided r=0.035 h=0.51 column" % tn)
		_check(absf((slo.y - gy) - 0.140) <= 0.001 and absf((shi.y - gy) - 0.190) <= 0.001, "736 %s spans +0.140..+0.190" % sn)
		_check(absf((tlo.y - gy) - 0.185) <= 0.001 and absf((thi.y - gy) - 0.695) <= 0.001, "736 %s spans +0.185..+0.695" % tn)
		_check(absf(slo.y - ktop) <= 0.0005, "736 %s sits exactly on its kerb top (%.4f)" % [sn, slo.y - ktop])
		_check(best_d <= 0.001, "736 %s is centred over its kerb (%.4f)" % [sn, best_d])
		_check(fit >= 0.10, "736 %s fits inside the kerb top (margin %.3f)" % [sn, fit])
		_check(tlo.y < shi.y and tlo.y > slo.y, "736 %s starts inside the seat, no gap (stem bottom %.4f vs seat top %.4f)" % [tn, tlo.y - gy, shi.y - gy])
		_check(thi.y > olo.y and thi.y < oc.y and t_rad < orb_r_at_top, "736 %s tip is inside the orb (top %.4f, orb bottom %.4f, stem r %.3f < orb r %.3f at tip)" % [tn, thi.y - gy, olo.y - gy, t_rad, orb_r_at_top])
		_check(_mat_hex(seat) == "#bd9c9e" and _mat_hex(stem) == "#bd9c9e" and _mat_hex(orb) == "#ffcf90", "736 %s/%s reuse court stone #bd9c9e; orb stays #ffcf90" % [sn, tn])
		_check(seat.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and stem.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "736 %s/%s cast no shadow" % [sn, tn])
	print("QA736 tris seat_total=%d stem_total=%d new_total=%d per_pair=%.1f seat_each=%d stem_each=%d seat_mat_eq_kerb=%s stem_mat_eq_seat=%s kerb_mat_id=%d" % [
		tri_seat_total, tri_stem_total, tri_seat_total + tri_stem_total, float(tri_seat_total + tri_stem_total) / 6.0,
		tri_seat_total / 6, tri_stem_total / 6, str(mat_seat_id == mat_kerb_id), str(mat_stem_id == mat_seat_id), mat_kerb_id])
	_check(tri_seat_total + tri_stem_total == 1008, "736 the 12 columns add 1008 triangles (%d)" % (tri_seat_total + tri_stem_total))
	_check(mat_seat_id == mat_kerb_id and mat_stem_id == mat_seat_id, "736 seats and stems share the kerb stone material instance")


func _stone_meshes(island) -> Array:
	var out: Array = []
	var grp: Node = island.find_child(DRESS, true, false)
	if grp == null:
		return out
	for node in grp.find_children("Moon*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		var nm := String(mi.name)
		if not nm.begins_with("Moon") or nm.begins_with("MoonFoot") or nm.begins_with("GlowMoon"):
			continue
		if mi.mesh is CylinderMesh:
			var cyl := mi.mesh as CylinderMesh
			out.append({"name": nm, "x": mi.global_position.x, "z": mi.global_position.z,
				"y0": mi.global_position.y - cyl.height * 0.5, "y1": mi.global_position.y + cyl.height * 0.5,
				"r": cyl.top_radius})
	return out


func _in_stone(stones: Array, p: Vector3) -> String:
	for s in stones:
		var dx: float = p.x - float(s.x)
		var dz: float = p.z - float(s.z)
		if dx * dx + dz * dz <= float(s.r) * float(s.r) and p.y >= float(s.y0) and p.y <= float(s.y1):
			return String(s.name)
	return ""


func _segment_hits_stone(stones: Array, a: Vector3, b: Vector3) -> String:
	# Segment a->b against each vertical stone cylinder (2D circle test on the
	# horizontal projection, then the crossing points' heights inside the stone).
	var ab := Vector2(b.x - a.x, b.z - a.z)
	var len2 := ab.length_squared()
	if len2 < 1.0e-9:
		return ""
	for s in stones:
		var c := Vector2(float(s.x), float(s.z))
		var ac := Vector2(a.x, a.z) - c
		var r: float = float(s.r)
		var qa := ab.dot(ab)
		var qb := 2.0 * ac.dot(ab)
		var qc := ac.dot(ac) - r * r
		var disc := qb * qb - 4.0 * qa * qc
		if disc < 0.0:
			continue
		var sq := sqrt(disc)
		for t in [(-qb - sq) / (2.0 * qa), (-qb + sq) / (2.0 * qa)]:
			if t <= 0.0 or t >= 1.0:
				continue
			var y: float = a.y + (b.y - a.y) * float(t)
			if y >= float(s.y0) and y <= float(s.y1):
				return String(s.name)
	return ""


func _chase_pos(head: Vector3, yaw: float, pitch: float) -> Array:
	var offset := Vector3(0.85, 1.8, 4.0)
	offset = Basis(Vector3.RIGHT, clampf(pitch, -0.9, 0.9)) * offset
	var desired := head + Basis(Vector3.UP, yaw) * offset
	return [head, desired]


func _camscan736(island) -> void:
	_play()
	var stones := _stone_meshes(island)
	print("QA736 camscan stones=%d" % stones.size())
	for s in stones:
		print("QA736 stone name=%s x=%.2f z=%.2f y0=%.2f y1=%.2f r=%.2f" % [String(s.name), float(s.x), float(s.z), float(s.y0), float(s.y1), float(s.r)])
	var space: PhysicsDirectSpaceState3D = explorer.get_world_3d().direct_space_state
	var sphere: SphereShape3D = explorer._cam_sphere
	var ex_new: Array = explorer._camera_exclude()
	var ex_old: Array = [explorer.get_rid()]
	var gcount: int = explorer.get_tree().get_nodes_in_group("camera_ignored_solids").size()
	print("QA736 camscan exclude_new=%d exclude_old=%d group_count=%d sphere_r=%.2f" % [
		ex_new.size(), ex_old.size(), gcount, sphere.radius])
	_check(gcount == 6 and ex_new.size() == 7, "736 group camera_ignored_solids holds the six MoonSolid bodies")
	for nn: Node in explorer.get_tree().get_nodes_in_group("camera_ignored_solids"):
		print("QA736 group_member name=%s class=%s layer=%d mask=%d" % [String(nn.name), nn.get_class(), (nn as StaticBody3D).collision_layer, (nn as StaticBody3D).collision_mask])
	var pitches := [0.0, 0.3, 0.5, -0.3, -0.5, 0.7, -0.7, 0.9, -0.9]
	var yaws := 24
	var total := 0
	var in_new := 0
	var in_new_by_pitch := {}
	var in_new_was_blocked := 0
	var behind_new := 0
	var behind_by_pitch := {}
	var behind_reach := 0
	var behind_reach_low := 0
	var behind_new_was_blocked := 0
	var behind_old := 0
	var samples_in: Array = []
	var samples_behind: Array = []
	var first_live := []
	var first_behind := []
	for st in stones:
		for ri in 7:
			var rad := 3.0 + 0.5 * float(ri)
			for ai in 12:
				var ang := deg_to_rad(30.0 * float(ai))
				var px: float = float(st.x) + cos(ang) * rad
				var pz: float = float(st.z) + sin(ang) * rad
				var py: float = float(island._ground_at(px, pz)) + 0.08
				var head := Vector3(px, py + 1.45, pz)
				for pitch: float in pitches:
					for yi in yaws:
						var yaw := TAU * float(yi) / float(yaws)
						var hd := _chase_pos(head, yaw, pitch)
						var desired: Vector3 = hd[1]
						var safe_new: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_new)
						var safe_old: float = Explorer.chase_camera_safe_fraction(space, head, desired, sphere, ex_old)
						var cam_new: Vector3 = head + (desired - head) * safe_new
						var cam_old: Vector3 = head + (desired - head) * safe_old
						cam_new.y = maxf(cam_new.y, float(island._ground_at(cam_new.x, cam_new.z)) + 0.35)
						cam_old.y = maxf(cam_old.y, float(island._ground_at(cam_old.x, cam_old.z)) + 0.35)
						total += 1
						var hit_in := _in_stone(stones, cam_new)
						var hit_beh := _segment_hits_stone(stones, cam_new, head)
						var hit_beh_old := _segment_hits_stone(stones, cam_old, head)
						if not hit_in.is_empty():
							in_new += 1
							in_new_by_pitch[pitch] = int(in_new_by_pitch.get(pitch, 0)) + 1
							if safe_old < 0.999:
								in_new_was_blocked += 1
							if samples_in.size() < 12:
								samples_in.append("stand=(%.2f,%.2f) pitch=%.2f yaw=%.2f base=%s cam=(%.2f,%.2f,%.2f) safe_new=%.3f safe_old=%.3f" % [
									px, pz, pitch, rad_to_deg(yaw), hit_in, cam_new.x, cam_new.y, cam_new.z, safe_new, safe_old])
							if first_live.size() < 4:
								first_live.append({"px": px, "pz": pz, "py": py, "pitch": pitch, "yaw": yaw, "stone": hit_in, "cam": cam_new})
						if not hit_beh.is_empty():
							behind_new += 1
							behind_by_pitch[pitch] = int(behind_by_pitch.get(pitch, 0)) + 1
							# Reachable open ground: outside the observatory base contact
							# (2.57 m + 0.33 m capsule) and outside every stone plus
							# its collider margin, inside 11 m of the observatory centre.
							var d_base := Vector2(px - OBS.x, pz - OBS.y).length()
							var clear_st := not hit_beh.is_empty()
							for s2 in stones:
								if Vector2(px - float(s2.x), pz - float(s2.z)).length() < float(s2.r) + 0.16 + 0.33:
									clear_st = false
							if d_base > 2.95 and d_base < 11.0 and clear_st:
								behind_reach += 1
								if cam_new.y < float(island._ground_at(cam_new.x, cam_new.z)) + 1.0:
									behind_reach_low += 1
							if first_behind.size() < 4:
								first_behind.append({"px": px, "pz": pz, "py": py, "pitch": pitch, "yaw": yaw, "occ": hit_beh})
							if samples_behind.size() < 10:
								samples_behind.append("stand=(%.2f,%.2f) d_base=%.2f pitch=%.2f yaw=%.1f occ=%s cam=(%.2f,%.2f,%.2f) cam_above_ground=%.2f safe_new=%.3f safe_old=%.3f" % [
									px, pz, d_base, pitch, rad_to_deg(yaw), hit_beh, cam_new.x, cam_new.y, cam_new.z,
									cam_new.y - float(island._ground_at(cam_new.x, cam_new.z)), safe_new, safe_old])
							if safe_old < 0.999:
								behind_new_was_blocked += 1
						if not hit_beh_old.is_empty():
							behind_old += 1
	print("QA736 camscan total=%d cam_inside_stone_new=%d cam_inside_stone_new_old_would_block=%d stone_between_cam_head_new=%d stone_between_new_old_would_block=%d stone_between_old_exclude=%d" % [
		total, in_new, in_new_was_blocked, behind_new, behind_new_was_blocked, behind_old])
	print("QA736 camscan behind_reachable=%d behind_reachable_low_camera=%d" % [behind_reach, behind_reach_low])
	var bk: Array = []
	for p3 in behind_by_pitch:
		bk.append("pitch=%.2f:%d" % [float(p3), int(behind_by_pitch[p3])])
	bk.sort()
	print("QA736 camscan behind_by_pitch %s" % " ".join(bk))
	for line2: String in samples_behind:
		print("QA736 camscan sample_behind %s" % line2)
	var pk: Array = []
	for p2 in in_new_by_pitch:
		pk.append("pitch=%.2f:%d" % [float(p2), int(in_new_by_pitch[p2])])
	pk.sort()
	print("QA736 camscan inside_by_pitch %s" % " ".join(pk))
	for line: String in samples_in:
		print("QA736 camscan sample_in %s" % line)
	# Live confirmation: stand the child at sweep samples that put the settled
	# boom inside a stone and read the real camera after the real update.
	var live_in := 0
	for sm: Dictionary in first_live:
		_play()
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(float(sm.px), float(sm.py), float(sm.pz))
		explorer.rotation.y = float(sm.yaw)
		explorer.look_pitch = float(sm.pitch)
		explorer._chase_started = false
		explorer.camera.global_position = explorer.global_position + Vector3(0, 1.45, 0)
		await _seconds(0.3)
		explorer.camera.make_current()
		await _frames(8)
		var cp: Vector3 = explorer.camera.global_position
		var hp: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
		var inside_name := _in_stone(stones, cp)
		var between_name := _segment_hits_stone(stones, cp, hp)
		if not inside_name.is_empty():
			live_in += 1
		print("QA736 livecam stand=(%.2f,%.2f) pitch=%.2f yaw=%.1f child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_in_stone=%s stone_between=%s cam_to_head=%.2f blocked=%s expected_in=%s" % [
			float(sm.px), float(sm.pz), float(sm.pitch), rad_to_deg(float(sm.yaw)),
			explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
			cp.x, cp.y, cp.z, inside_name, between_name, cp.distance_to(hp), str(explorer.camera_blocked), String(sm.stone)])
	print("QA736 livecam done tested=%d cam_in_stone=%d" % [first_live.size(), live_in])
	for sm2: Dictionary in first_behind:
		_play()
		explorer.third_person = true
		explorer.velocity = Vector3.ZERO
		explorer.global_position = Vector3(float(sm2.px), float(sm2.py), float(sm2.pz))
		explorer.rotation.y = float(sm2.yaw)
		explorer.look_pitch = float(sm2.pitch)
		explorer._chase_started = false
		explorer.camera.global_position = explorer.global_position + Vector3(0, 1.45, 0)
		await _seconds(0.3)
		explorer.camera.make_current()
		await _frames(8)
		var cp2: Vector3 = explorer.camera.global_position
		var hp2: Vector3 = explorer.global_position + Vector3(0, 1.45, 0)
		var between2 := _segment_hits_stone(stones, cp2, hp2)
		var hd2 := _chase_pos(hp2, float(sm2.yaw), float(sm2.pitch))
		var safe_old2: float = Explorer.chase_camera_safe_fraction(space, hp2, hd2[1], sphere, ex_old)
		print("QA736 livebehind stand=(%.2f,%.2f) pitch=%.2f yaw=%.1f child=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) cam_above_ground=%.2f stone_between=%s expected=%s cam_to_head=%.2f blocked=%s old_safe=%.3f" % [
			float(sm2.px), float(sm2.pz), float(sm2.pitch), rad_to_deg(float(sm2.yaw)),
			explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
			cp2.x, cp2.y, cp2.z, cp2.y - float(island._ground_at(cp2.x, cp2.z)), between2, String(sm2.occ),
			cp2.distance_to(hp2), str(explorer.camera_blocked), safe_old2])
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0


func _batches736(island) -> void:
	var grp: Node = island.find_child(DRESS, true, false)
	if grp == null:
		return
	var total := 0
	for ch in grp.get_children():
		var mi := ch as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var tris: int = mi.mesh.get_faces().size() / 3
		total += tris
		var mats: Array[String] = []
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(s)
			mats.append(_mat_hex(mi) if m is StandardMaterial3D else (m.get_class() if m != null else "none"))
		print("QA736 batch name=%s visible=%s tris=%d surfaces=%d mats=[%s] cast_shadow=%d" % [
			String(mi.name), str(mi.is_visible_in_tree()), tris, mi.mesh.get_surface_count(), " ".join(mats), mi.cast_shadow])
	print("QA736 batches children=%d batch_tris_total=%d display=%s" % [grp.get_child_count(), total, DisplayServer.get_name()])
	for node in grp.get_children():
		if not (node is MeshInstance3D):
			print("QA736 batch_other name=%s class=%s" % [String(node.name), node.get_class()])


func _in_box736(target: Node, point: Vector3) -> bool:
	for ch in target.get_children():
		var cs := ch as CollisionShape3D
		if cs == null or cs.shape is not BoxShape3D:
			continue
		var half: Vector3 = (cs.shape as BoxShape3D).size * 0.5
		var local: Vector3 = cs.global_transform.affine_inverse() * point
		return absf(local.x) <= half.x and absf(local.y) <= half.y and absf(local.z) <= half.z
	return false


func _moonface736(island) -> void:
	_play()
	var target: Node = island.get("landmark_target")
	var lm: Node3D = island.get("landmark")
	if target == null or lm == null:
		_check(false, "736 moon landmark and target exist")
		return
	var tpos: Vector3 = (target as Node3D).global_position
	var sc: float = lm.global_transform.basis.get_scale().x
	var moon_c: Vector3 = lm.global_transform * Vector3(0, 2.30, 0)
	var r: float = 1.26 * sc
	var orb_r: float = 2.52 * sc
	var pts: Array = [
		["target_centre", tpos],
		["moon_centre", moon_c],
		["moon_top", lm.global_transform * Vector3(0, 2.30 + 1.26 * 0.85, 0)],
		["moon_bottom", lm.global_transform * Vector3(0, 2.30 - 1.26 * 0.85, 0)],
		["moon_east", lm.global_transform * Vector3(1.26 * 0.85, 2.30, 0)],
		["moon_west", lm.global_transform * Vector3(-1.26 * 0.85, 2.30, 0)],
		["ring_top", lm.global_transform * Vector3(0, 2.30 + 2.52, 0)],
		["ring_east", lm.global_transform * Vector3(2.52, 2.30, 0)],
	]
	var stands: Array = [
		["lane_north", 10.0, 26.4], ["arc150", 7.40, 24.50], ["arc170", 7.05, 23.52],
		["arc190", 7.05, 22.48], ["arc210", 7.40, 21.50], ["arc230", 8.07, 20.70],
		["far_outside", 2.0, 25.5],
	]
	var wl: Array = island.get("wonder_line")
	print("QA736 moonface target=(%.2f,%.2f,%.2f) moon_centre=(%.2f,%.2f,%.2f) moon_r=%.2f ring_r=%.2f scale=%.2f" % [
		tpos.x, tpos.y, tpos.z, moon_c.x, moon_c.y, moon_c.z, r, orb_r, sc])
	var fired_first := 0
	var total_first := 0
	var fired_third := 0
	var total_third := 0
	for view in ["first", "third"]:
		for st: Array in stands:
			var px: float = float(st[1])
			var pz: float = float(st[2])
			for pt: Array in pts:
				var aimp: Vector3 = pt[1]
				_play()
				explorer.third_person = view == "third"
				explorer.velocity = Vector3.ZERO
				explorer.global_position = Vector3(px, _gy(island, px, pz) + 0.08, pz)
				await _seconds(0.25)
				_play()
				if explorer.third_person:
					_aim_shot_at(aimp)
				else:
					_aim_at(aimp)
				await _frames(14)
				_play()
				explorer.camera.make_current()
				await _frames(4)
				var cam: Camera3D = explorer.camera
				var cpos: Vector3 = cam.global_position
				var fwd: Vector3 = -cam.global_basis.z
				var deg := rad_to_deg(acos(clampf(fwd.normalized().dot((tpos - cpos).normalized()), -1.0, 1.0)))
				var eye := cpos if not explorer.third_person else explorer.global_position + Vector3(0, 1.45, 0)
				var inside := _in_box736(target, eye)
				if island.get("wonder_cooldown") != null:
					island.set("wonder_cooldown", 0.0)
				last_narrated = []
				explorer.pending_zap = true
				await _frames(5)
				var cooldown: bool = float(island.get("wonder_cooldown")) > 0.0
				explorer.pending_zap = false
				var line_txt := "none"
				if last_narrated.size() > 0:
					line_txt = str(last_narrated[0]).substr(0, 24).replace(" ", "_")
				var moon_fired: bool = cooldown and last_narrated.size() > 0 and str(last_narrated[0]) == str(wl[0])
				var cur_name := "none"
				if explorer.current_target != null:
					cur_name = String((explorer.current_target as Node).name)
				if view == "first":
					total_first += 1
					if moon_fired:
						fired_first += 1
				else:
					total_third += 1
					if moon_fired:
						fired_third += 1
				print("QA736 moonface view=%s stand=%s point=%s eye=(%.2f,%.2f,%.2f) cam=(%.2f,%.2f,%.2f) eye_in_box=%s cam_angle_to_target_centre=%.1f fired=%s line=%s current=%s" % [
					view, String(st[0]), String(pt[0]), eye.x, eye.y, eye.z, cpos.x, cpos.y, cpos.z,
					str(inside), deg, str(moon_fired), line_txt, cur_name])
	print("QA736 moonface summary first_fired=%d/%d third_fired=%d/%d" % [fired_first, total_first, fired_third, total_third])
	explorer.third_person = true
	explorer.look_pitch = 0.0
	explorer.rotation.y = 0.0
