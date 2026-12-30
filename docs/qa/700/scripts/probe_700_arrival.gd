extends "res://tools/qa/qa_base.gd"

## Piece 700: Grove default-arrival ring visibility after moving the one blocking tree.
## Measured at the REAL fresh arrival pose/camera (loading Grove, no _place/teleport):
## the child is left untouched. To get the lit column at the same camera, the stone is
## seated with the stand's own _seat() while the child and camera stay at arrival.
## Prints R700 lines. Args: <out_dir> [expect_moved]
## The before run (tree at the old point) also runs candidate side tests (+/-1.5, +/-1.75 m)
## and prints tree/collider neighbour numbers; the after run verifies the moved tree,
## its collider, counts and visible ring pixels.

const HOURS := ["green-noon", "dusk", "night"]
const TREE_NODE := "ScatterTrees_CommonTree_1"
const TREE_IDX := 7
const OLD_TREE := Vector2(8.80, 26.00)
const TREE_SCALE := 1.55

var stand = null
var expect_moved := false
var tree_node: MultiMeshInstance3D = null
var arrival_pos := Vector3.ZERO
var arrival_yaw := 0.0
var arrival_pitch := 0.0
var fresh_cam := Vector3.ZERO
var fresh_cam_y := 0.0
var old_origin := Vector3.ZERO
var old_basis := Basis.IDENTITY
var moved_origin := Vector3.ZERO
var moved := false


func _scenario() -> void:
    expect_moved = OS.get_environment("R700_EXPECT_MOVED") == "1"
    await _skip_cinematic()
    for i in 300:
        if explorer.active:
            break
        _force_play()
        await _frames(2)
    _force_play()
    await _seconds(0.5)
    game._load_island("grove")
    await _wait_island("grove")
    _force_play()
    game.hud.visible = false
    stand = root.get_tree().get_first_node_in_group("roll_stands")
    if stand == null:
        _check(false, "Grove roll stand present")
        _complete()
        return
    var vps: Vector2 = root.get_visible_rect().size
    print("R700 window image=%dx%d logical_visible_rect=%.0fx%.0f display=%s" % [
        root.get_texture().get_width(), root.get_texture().get_height(), vps.x, vps.y, DisplayServer.get_name()])
    # Same settle as 698's fresh arrival: no _place/_place_xy, no teleport.
    await _settle_cam()
    arrival_pos = explorer.global_position
    arrival_yaw = explorer.rotation.y
    arrival_pitch = explorer.look_pitch
    fresh_cam = explorer.camera.global_position
    fresh_cam_y = fresh_cam.y
    game.island.hour.apply_hour("green-noon", false)
    await _seconds(0.6)
    await _seconds(0.4)
    _tree_state("fresh")
    _dress_counts("fresh")
    print("R700 fresh_arrival child=(%.3f,%.3f,%.3f) yaw=%.4f pitch=%.4f cam=(%.3f,%.3f,%.3f) cam_y=%.3f fov=%.1f third_person=%s" % [
        arrival_pos.x, arrival_pos.y, arrival_pos.z, arrival_yaw, arrival_pitch,
        fresh_cam.x, fresh_cam.y, fresh_cam.z, fresh_cam_y, explorer.camera.fov, str(explorer.third_person)])
    await _measure_hours("unlit", true)
    if not moved:
        await _tree_checks()
    # Seat the stone with the stand's own seat while the child and camera stay put.
    game.island.hour.apply_hour("green-noon", false)
    await _seconds(0.3)
    if not bool(stand.homed):
        stand._seat()
    await _seconds(1.4)
    var now_cam: Vector3 = explorer.camera.global_position
    print("R700 post_seat lit=%s homed=%s gate_open=%.3f child=(%.3f,%.3f,%.3f) cam=(%.3f,%.3f,%.3f) cam_y=%.3f cam_move=%.5f" % [
        str(stand.lit), str(stand.homed), float(stand.gate_open),
        explorer.global_position.x, explorer.global_position.y, explorer.global_position.z,
        now_cam.x, now_cam.y, now_cam.z, now_cam.y, now_cam.distance_to(fresh_cam)])
    _check(bool(stand.lit) and bool(stand.homed), "Stone seated and ring lit while the child stays at the arrival pose")
    _check(now_cam.distance_to(fresh_cam) < 0.05, "Fresh arrival camera unchanged after seating: moved %.4f m, y %.3f -> %.3f" % [
        now_cam.distance_to(fresh_cam), fresh_cam_y, now_cam.y])
    await _measure_hours("lit", true)
    _tree_state("end")
    _dress_counts("end")
    if expect_moved:
        _check(moved, "Tree instance %d moved from the old origin (%.2f, %.2f)" % [TREE_IDX, OLD_TREE.x, OLD_TREE.y])
        var new_near := _colliders_at(moved_origin.x, moved_origin.z)
        var old_near := _colliders_at(OLD_TREE.x, OLD_TREE.y)
        print("R700 collider_move old_origin_colliders=%d new_origin_colliders=%d" % [old_near, new_near])
        _check(new_near == 1, "One tree collider at the moved tree origin (%d)" % new_near)
        _check(old_near == 0, "No tree collider left at the old tree origin (%d)" % old_near)
    _complete()


func _settle_cam() -> void:
    for i in 34:
        await physics_frame


func _force_play() -> void:
    if is_instance_valid(game.cinematic) and game.cinematic.playing:
        game.cinematic.finish()
    if is_instance_valid(game.hud):
        game.hud.hide_menu()
        game.hud.visible = false
    paused = false
    explorer.set_active(true)


func _wait_island(id: String) -> void:
    var until := Time.get_ticks_msec() + 30000
    while Time.get_ticks_msec() < until:
        if is_instance_valid(game.island) and game.island.id == id and explorer.active \
                and not bool(game.warmup_running) and not bool(game.travel_queued) \
                and (DisplayServer.get_name() == "headless" or bool(game.get("warmup_done"))) \
                and game.find_child("LoadingSplash", true, false) == null:
            break
        await process_frame
    await _seconds(1.0)
    _force_play()
    game.hud.visible = false


func _grab() -> Image:
    for i in 2:
        await RenderingServer.frame_post_draw
    var img := root.get_texture().get_image()
    img.convert(Image.FORMAT_RGB8)
    return img


func _ring_box(cam: Camera3D, pscale: Vector2, n: int, m: int) -> Array:
    var mi: MeshInstance3D = stand.ring_mesh
    var tm: TorusMesh = mi.mesh as TorusMesh
    var major: float = (float(tm.inner_radius) + float(tm.outer_radius)) * 0.5
    var tube: float = (float(tm.outer_radius) - float(tm.inner_radius)) * 0.5
    var xt: Transform3D = mi.global_transform
    var rmin := Vector2(99999, 99999)
    var rmax := Vector2(-99999, -99999)
    var behind := false
    for i in n:
        var th := TAU * float(i) / float(n)
        for j in m:
            var ph := TAU * float(j) / float(m)
            var radius := major + tube * cos(ph)
            var wp: Vector3 = xt * Vector3(radius * cos(th), tube * sin(ph), radius * sin(th))
            if cam.is_position_behind(wp):
                behind = true
                continue
            var sp: Vector2 = cam.unproject_position(wp) * pscale
            rmin = Vector2(minf(rmin.x, sp.x), minf(rmin.y, sp.y))
            rmax = Vector2(maxf(rmax.x, sp.x), maxf(rmax.y, sp.y))
    return [rmin, rmax, behind]


func _ring_visible(img_on: Image, img_off: Image, x0: int, y0: int, x1: int, y1: int) -> Dictionary:
    var w := img_on.get_width()
    var h := img_on.get_height()
    var a := img_on.get_data()
    var b := img_off.get_data()
    var n := 0
    var max_lum := 0.0
    var lum_sum := 0.0
    var sum_r := 0.0
    var sum_g := 0.0
    var sum_b := 0.0
    var bg_lum := 0.0
    for y in range(clampi(y0, 0, h), clampi(y1, 0, h)):
        for x in range(clampi(x0, 0, w), clampi(x1, 0, w)):
            var o := (y * w + x) * 3
            var dr := absi(int(a[o]) - int(b[o]))
            var dg := absi(int(a[o + 1]) - int(b[o + 1]))
            var db := absi(int(a[o + 2]) - int(b[o + 2]))
            if maxi(dr, maxi(dg, db)) < 10:
                continue
            var r := float(a[o])
            var gg := float(a[o + 1])
            var bb := float(a[o + 2])
            var lum := 0.299 * r + 0.587 * gg + 0.114 * bb
            max_lum = maxf(max_lum, lum)
            lum_sum += lum
            sum_r += r
            sum_g += gg
            sum_b += bb
            bg_lum += 0.299 * float(b[o]) + 0.587 * float(b[o + 1]) + 0.114 * float(b[o + 2])
            n += 1
    var d := {"n": n, "max_lum": max_lum, "mean_lum": 0.0, "rgb": "0,0,0", "bg_lum": 0.0, "delta": 0.0}
    if n > 0:
        d.mean_lum = lum_sum / float(n)
        d.rgb = "%.0f,%.0f,%.0f" % [sum_r / float(n), sum_g / float(n), sum_b / float(n)]
        d.bg_lum = bg_lum / float(n)
        d.delta = float(d.mean_lum) - float(d.bg_lum)
    return d


func _measure_hours(state: String, save_still: bool) -> void:
    for hour in HOURS:
        game.island.hour.apply_hour(hour, false)
        await _seconds(0.6)
        await _measure_arrival(hour, state, save_still)


func _measure_arrival(hour: String, state: String, save_still: bool) -> void:
    game.hud.visible = false
    var cam: Camera3D = explorer.camera
    var img_on: Image = await _grab()
    var vps: Vector2 = root.get_visible_rect().size
    var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
    if save_still and hour in ["green-noon", "night"] and DisplayServer.get_name() != "headless":
        img_on.save_png(out_dir.path_join("700-%s-%s-arrival.png" % [state, hour]))
    var dense: Array = _ring_box(cam, pscale, 96, 32)
    var leg: Array = _ring_box(cam, pscale, 16, 8)
    var rmin: Vector2 = dense[0]
    var rmax: Vector2 = dense[1]
    var lmin: Vector2 = leg[0]
    var lmax: Vector2 = leg[1]
    var x0 := int(floor(rmin.x)) - 2
    var y0 := int(floor(rmin.y)) - 2
    var x1 := int(ceil(rmax.x)) + 2
    var y1 := int(ceil(rmax.y)) + 2
    stand.visible = false
    var img_off: Image = await _grab()
    stand.visible = true
    await _frames(2)
    var stats: Dictionary = _ring_visible(img_on, img_off, x0, y0, x1, y1)
    var cp: Vector3 = explorer.global_position
    var cam_d: float = cam.global_position.distance_to(stand.ring_mesh.global_position)
    print("R700 arrival state=%s hour=%s img=%dx%d logical=%.0fx%.0f pscale=%.2f child=(%.2f,%.2f) child_y=%.3f yaw=%.4f pitch=%.4f cam=(%.2f,%.2f,%.2f) cam_y=%.3f fov=%.1f cam_dist_ring=%.1f px=%.1fx%.1f px16=%.1fx%.1f bbox=(%.0f,%.0f)-(%.0f,%.0f) region_px=%d visible_px=%d max_lum=%.1f mean_lum=%.1f rgb=(%s) bg_lum=%.1f delta=%.1f" % [
        state, hour, img_on.get_width(), img_on.get_height(), vps.x, vps.y, pscale.x,
        cp.x, cp.z, cp.y, explorer.rotation.y, explorer.look_pitch,
        cam.global_position.x, cam.global_position.y, cam.global_position.z, cam.global_position.y,
        cam.fov, cam_d, rmax.x - rmin.x, rmax.y - rmin.y, lmax.x - lmin.x, lmax.y - lmin.y,
        rmin.x, rmin.y, rmax.x, rmax.y, maxi(0, mini(x1, img_on.get_width() - 1) - maxi(x0, 0) + 1) * maxi(0, mini(y1, img_on.get_height() - 1) - maxi(y0, 0) + 1),
        int(stats.n), float(stats.max_lum), float(stats.mean_lum), String(stats.rgb), float(stats.bg_lum), float(stats.delta)])
    if hour == "green-noon" and state == "unlit":
        var tn := _find_tree_node()
        if tn != null and tn.multimesh != null and tn.multimesh.mesh != null:
            var saved: Transform3D = tn.multimesh.get_instance_transform(TREE_IDX)
            var tw: Transform3D = tn.global_transform * saved
            var tb: AABB = _aabb_from_xf(tn.multimesh.mesh.get_aabb(), tw)
            var tmin := Vector2(99999, 99999)
            var tmax := Vector2(-99999, -99999)
            for k in 8:
                var wp: Vector3 = tb.get_endpoint(k)
                if cam.is_position_behind(wp):
                    continue
                var sp: Vector2 = cam.unproject_position(wp) * pscale
                tmin = Vector2(minf(tmin.x, sp.x), minf(tmin.y, sp.y))
                tmax = Vector2(maxf(tmax.x, sp.x), maxf(tmax.y, sp.y))
            print("R700 tree_screen tag=noon_unlit origin=(%.3f,%.3f,%.3f) screen=(%.0f,%.0f)-(%.0f,%.0f) size=%.0fx%.0f img=%dx%d pscale=%.2f" % [
                tw.origin.x, tw.origin.y, tw.origin.z, tmin.x, tmin.y, tmax.x, tmax.y, tmax.x - tmin.x, tmax.y - tmin.y,
                img_on.get_width(), img_on.get_height(), pscale.x])
    if expect_moved:
        _check(int(stats.n) > 0, "Default arrival shows ring pixels (%s, %s): %d" % [state, hour, int(stats.n)])
        _check(absf(cam.global_position.y - fresh_cam_y) < 0.05, "Arrival camera y stays %.1f (%s, %s): %.3f" % [fresh_cam_y, state, hour, cam.global_position.y])


# --- tree state, counts, neighbours and candidate sides -----------------------

func _find_tree_node() -> MultiMeshInstance3D:
    if tree_node != null and is_instance_valid(tree_node):
        return tree_node
    for n in game.island.find_children(TREE_NODE, "MultiMeshInstance3D", true, false):
        tree_node = n as MultiMeshInstance3D
        break
    return tree_node


func _tree_state(tag: String) -> void:
    var tn := _find_tree_node()
    if tn == null or tn.multimesh == null:
        print("R700 tree tag=%s MISSING" % tag)
        return
    var saved: Transform3D = tn.multimesh.get_instance_transform(TREE_IDX)
    var itr: Transform3D = tn.global_transform * saved
    moved = Vector2(itr.origin.x - OLD_TREE.x, itr.origin.z - OLD_TREE.y).length() > 0.05
    if moved:
        moved_origin = itr.origin
    print("R700 tree tag=%s node=%s idx=%d origin=(%.3f,%.3f,%.3f) inst_scale=%.3f instances=%d visible_instances=%d" % [
        tag, TREE_NODE, TREE_IDX, itr.origin.x, itr.origin.y, itr.origin.z,
        itr.basis.get_scale().y / 100.0, tn.multimesh.instance_count, tn.multimesh.visible_instance_count])
    _neighbours_at(itr.origin.x, itr.origin.z, tn, saved, tag)


func _dress_counts(tag: String) -> void:
    var tn := _find_tree_node()
    var fams: Array = []
    var total_nodes := 0
    var total_visible := 0
    var parent: Node = tn.get_parent() if tn != null else null
    if parent != null:
        for ch in parent.get_children():
            var mmi := ch as MultiMeshInstance3D
            if mmi == null or mmi.multimesh == null:
                continue
            var nm: String = String(mmi.name)
            if nm.begins_with("Scatter"):
                var ic: int = mmi.multimesh.instance_count
                var vc: int = mmi.multimesh.visible_instance_count
                var shown: int = ic if vc < 0 else vc
                fams.append("%s=%d" % [nm, ic if nm.begins_with("ScatterTrees_") else shown])
                total_nodes += 1
                total_visible += shown
    fams.sort()
    var bodies: Array = game.island.find_children("*", "StaticBody3D", true, false)
    var solids: Array = root.get_tree().get_nodes_in_group("island_solid")
    var cyl := 0
    for b in bodies:
        var cs: CollisionShape3D = null
        for c in b.get_children():
            if c is CollisionShape3D:
                cs = c
                break
        if cs != null and cs.shape is CylinderShape3D:
            cyl += 1
    print("R700 counts tag=%s scatter_nodes=%d scatter_instances=%d trees_common=%d trees_birch=%d static_bodies=%d island_solid=%d cylinder_colliders=%d families=%s" % [
        tag, total_nodes, total_visible,
        _inst_count(_find_tree_node_named("ScatterTrees_CommonTree_1")),
        _inst_count(_find_tree_node_named("ScatterTrees_BirchTree_1")),
        bodies.size(), solids.size(), cyl, " ".join(fams)])


func _find_tree_node_named(nm: String) -> MultiMeshInstance3D:
    for n in game.island.find_children(nm, "MultiMeshInstance3D", true, false):
        return n as MultiMeshInstance3D
    return null


func _inst_count(n: MultiMeshInstance3D) -> int:
    return n.multimesh.instance_count if n != null and n.multimesh != null else -1


func _colliders_at(px: float, pz: float) -> int:
    var cnt := 0
    for n in game.island.find_children("*", "StaticBody3D", true, false):
        var sb := n as StaticBody3D
        var p: Vector3 = sb.global_position
        if Vector2(p.x - px, p.z - pz).length() < 0.2:
            cnt += 1
    return cnt


func _shape_local_aabb(shape: Shape3D) -> AABB:
    if shape is BoxShape3D:
        var s: Vector3 = (shape as BoxShape3D).size
        return AABB(-s * 0.5, s)
    if shape is SphereShape3D:
        var r: float = (shape as SphereShape3D).radius
        return AABB(Vector3(-r, -r, -r), Vector3(r * 2, r * 2, r * 2))
    if shape is CylinderShape3D:
        var c := shape as CylinderShape3D
        return AABB(Vector3(-c.radius, -c.height * 0.5, -c.radius), Vector3(c.radius * 2, c.height, c.radius * 2))
    if shape is CapsuleShape3D:
        var cap := shape as CapsuleShape3D
        return AABB(Vector3(-cap.radius, -cap.height * 0.5, -cap.radius), Vector3(cap.radius * 2, cap.height, cap.radius * 2))
    return AABB(Vector3(-0.1, -0.1, -0.1), Vector3(0.2, 0.2, 0.2))


func _aabb_from_xf(local: AABB, xf: Transform3D) -> AABB:
    var mn := Vector3(99999, 99999, 99999)
    var mx := Vector3(-99999, -99999, -99999)
    for k in 8:
        var wp: Vector3 = xf * local.get_endpoint(k)
        mn = Vector3(minf(mn.x, wp.x), minf(mn.y, wp.y), minf(mn.z, wp.z))
        mx = Vector3(maxf(mx.x, wp.x), maxf(mx.y, wp.y), maxf(mx.z, wp.z))
    return AABB(mn, mx - mn)


func _body_aabb(body: StaticBody3D) -> AABB:
    var out := AABB()
    var first := true
    for ch in body.get_children():
        var cs := ch as CollisionShape3D
        if cs == null or cs.shape == null:
            continue
        var a := _aabb_from_xf(_shape_local_aabb(cs.shape), cs.global_transform)
        if first:
            out = a
            first = false
        else:
            out = out.merge(a)
    return out


func _aabb_gap(a: AABB, b: AABB) -> float:
    var dx := maxf(0.0, maxf(a.position.x - (b.position.x + b.size.x), b.position.x - (a.position.x + a.size.x)))
    var dy := maxf(0.0, maxf(a.position.y - (b.position.y + b.size.y), b.position.y - (a.position.y + a.size.y)))
    var dz := maxf(0.0, maxf(a.position.z - (b.position.z + b.size.z), b.position.z - (a.position.z + a.size.z)))
    return Vector3(dx, dy, dz).length()


func _shape_names(body: StaticBody3D) -> String:
    var names: Array = []
    for ch in body.get_children():
        var cs := ch as CollisionShape3D
        if cs != null and cs.shape != null:
            names.append(cs.shape.get_class())
    return "+".join(names)


func _neighbours_at(px: float, pz: float, tn: MultiMeshInstance3D, saved: Transform3D, tag: String) -> Dictionary:
    var self_origin: Vector3 = (tn.global_transform * saved).origin
    var oy: float = self_origin.y
    var own_world: Transform3D = tn.global_transform * Transform3D(saved.basis, Vector3(px, oy, pz))
    var own_mesh_aabb: AABB = _aabb_from_xf(tn.multimesh.mesh.get_aabb(), own_world)
    var r := 0.34 * TREE_SCALE
    var own_trunk := AABB(Vector3(px - r, oy, pz - r), Vector3(r * 2, 3.4 * TREE_SCALE, r * 2))
    # nearest other tree (all tree multimeshes)
    var near_tree := 999.0
    var near_tree_at := Vector3.ZERO
    var near_tree_mesh_gap := 999.0
    var tree_overlaps := 0
    for t in game.island.find_children("ScatterTrees_*", "MultiMeshInstance3D", true, false):
        var mmi := t as MultiMeshInstance3D
        if mmi == null or mmi.multimesh == null or mmi.multimesh.mesh == null:
            continue
        for i in mmi.multimesh.instance_count:
            var itr: Transform3D = mmi.global_transform * mmi.multimesh.get_instance_transform(i)
            if Vector2(itr.origin.x - self_origin.x, itr.origin.z - self_origin.z).length() < 0.05:
                continue
            var d := Vector2(itr.origin.x - px, itr.origin.z - pz).length()
            if d < near_tree:
                near_tree = d
                near_tree_at = itr.origin
            var aabb := _aabb_from_xf(mmi.multimesh.mesh.get_aabb(), itr)
            var gap := _aabb_gap(own_mesh_aabb, aabb)
            near_tree_mesh_gap = minf(near_tree_mesh_gap, gap)
            if gap <= 0.0:
                tree_overlaps += 1
    # nearest collider (excluding the original tree's own collider)
    var near_col := 999.0
    var near_col_name := ""
    var near_col_shape := ""
    var near_box := 999.0
    var near_box_name := ""
    var near_box_shape := ""
    var near_box_at := Vector3.ZERO
    var near_box_size := Vector3.ZERO
    var col_overlaps := 0
    for n in game.island.find_children("*", "StaticBody3D", true, false):
        var sb := n as StaticBody3D
        if Vector2(sb.global_position.x - self_origin.x, sb.global_position.z - self_origin.z).length() < 0.2:
            continue
        var ba := _body_aabb(sb)
        if ba.size == Vector3.ZERO:
            continue
        var g := _aabb_gap(own_trunk, ba)
        if g < near_col:
            near_col = g
            near_col_name = String(sb.name)
            near_col_shape = _shape_names(sb)
        if g <= 0.0:
            col_overlaps += 1
        if _shape_names(sb).contains("BoxShape3D") and g < near_box:
            near_box = g
            near_box_name = String(sb.name)
            near_box_shape = _shape_names(sb)
            near_box_at = sb.global_position
            for ch in sb.get_children():
                var csb := ch as CollisionShape3D
                if csb != null and csb.shape is BoxShape3D:
                    near_box_size = (csb.shape as BoxShape3D).size
                    break
    print("R700 neighbours tag=%s at=(%.2f,%.2f) trunk_r=%.3f nearest_other_tree=%.2f at=(%.2f,%.2f) mesh_aabb_gap=%.2f tree_aabb_overlaps=%d nearest_collider_gap=%.2f name=%s shapes=%s box_gap=%.2f box_name=%s box_shapes=%s box_at=(%.2f,%.2f,%.2f) box_size=(%.2f,%.2f,%.2f) trunk_collider_overlaps=%d" % [
        tag, px, pz, r, near_tree, near_tree_at.x, near_tree_at.z, near_tree_mesh_gap, tree_overlaps,
        near_col, near_col_name, near_col_shape, near_box, near_box_name, near_box_shape,
        near_box_at.x, near_box_at.y, near_box_at.z, near_box_size.x, near_box_size.y, near_box_size.z, col_overlaps])
    return {"nearest_tree": near_tree, "mesh_gap": near_tree_mesh_gap, "col_gap": near_col, "box_gap": near_box}


func _tree_checks() -> void:
    # Before-run only: the tree is still at the old point. Test candidate sides.
    var tn := _find_tree_node()
    if tn == null or tn.multimesh == null:
        return
    old_origin = (tn.global_transform * tn.multimesh.get_instance_transform(TREE_IDX)).origin
    old_basis = tn.multimesh.get_instance_transform(TREE_IDX).basis
    moved = Vector2(old_origin.x - OLD_TREE.x, old_origin.z - OLD_TREE.y).length() > 0.05
    var cam: Camera3D = explorer.camera
    var ring: Vector3 = stand.ring_mesh.global_position
    var to_ring := Vector3(ring.x - cam.global_position.x, 0.0, ring.z - cam.global_position.z).normalized()
    var lat := Vector3(-to_ring.z, 0.0, to_ring.x)
    print("R700 lateral fresh_cam=(%.3f,%.3f,%.3f) to_ring=(%.3f,%.3f) lat=(%.3f,%.3f) old_origin=(%.3f,%.3f,%.3f)" % [
        cam.global_position.x, cam.global_position.y, cam.global_position.z, to_ring.x, to_ring.z, lat.x, lat.z,
        old_origin.x, old_origin.y, old_origin.z])
    game.island.hour.apply_hour("green-noon", false)
    await _seconds(0.6)
    _neighbours_at(old_origin.x, old_origin.z, tn, tn.multimesh.get_instance_transform(TREE_IDX), "old")
    var vps: Vector2 = root.get_visible_rect().size
    var saved: Transform3D = tn.multimesh.get_instance_transform(TREE_IDX)
    # Full reveal baseline at this camera: hide the tree instance completely.
    var full_on: Image = await _grab()
    tn.multimesh.set_instance_transform(TREE_IDX, Transform3D(saved.basis, old_origin + Vector3(0.0, -500.0, 0.0)))
    var full_off: Image = await _grab()
    tn.multimesh.set_instance_transform(TREE_IDX, saved)
    var nps := Vector2(float(full_on.get_width()) / vps.x, float(full_on.get_height()) / vps.y)
    var fbox: Array = _ring_box(cam, nps, 96, 32)
    var fstats: Dictionary = _ring_visible(full_on, full_off, int(floor(fbox[0].x)) - 2, int(floor(fbox[0].y)) - 2, int(ceil(fbox[1].x)) + 2, int(ceil(fbox[1].y)) + 2)
    print("R700 candidate hidden_self full_visible_px=%d" % int(fstats.n))
    await _frames(2)
    for sh in [-2.0, -1.75, -1.5, 1.5, 1.75, 1.875, 2.0, 2.125, 2.25, 2.5, 3.0]:
        var nw: Vector3 = old_origin + lat * float(sh)
        _neighbours_at(nw.x, nw.z, tn, saved, "cand_%+.2f" % float(sh))
        tn.multimesh.set_instance_transform(TREE_IDX, Transform3D(saved.basis, Vector3(nw.x, old_origin.y, nw.z)))
        var img_on: Image = await _grab()
        var pscale := Vector2(float(img_on.get_width()) / vps.x, float(img_on.get_height()) / vps.y)
        var box: Array = _ring_box(cam, pscale, 96, 32)
        var rmin: Vector2 = box[0]
        var rmax: Vector2 = box[1]
        var x0 := int(floor(rmin.x)) - 2
        var y0 := int(floor(rmin.y)) - 2
        var x1 := int(ceil(rmax.x)) + 2
        var y1 := int(ceil(rmax.y)) + 2
        stand.visible = false
        var img_off: Image = await _grab()
        stand.visible = true
        var stats: Dictionary = _ring_visible(img_on, img_off, x0, y0, x1, y1)
        if sh in [1.75, 2.0, 2.25, -1.75] and DisplayServer.get_name() != "headless":
            img_on.save_png(out_dir.path_join("700-cand-%+.2f-arrival.png" % float(sh)))
        print("R700 candidate shift=%+.2f world=(%.3f,%.3f,%.3f) px=%.1fx%.1f bbox=(%.0f,%.0f)-(%.0f,%.0f) visible_px=%d" % [
            float(sh), nw.x, old_origin.y, nw.z, rmax.x - rmin.x, rmax.y - rmin.y, rmin.x, rmin.y, rmax.x, rmax.y, int(stats.n)])
        tn.multimesh.set_instance_transform(TREE_IDX, saved)
        stand.visible = true
        await _frames(2)
