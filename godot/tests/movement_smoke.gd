extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var explorer: Explorer
var errors := 0
var base := "user://movement-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        game = GAME.instantiate()
        game.save_base = base
        root.add_child(game)
        await _frames(4)
        game._begin_play()
        await _frames(4)
        explorer = game.explorer
        explorer.position = game.spawn.origin + Vector3.UP * 0.05
        explorer.velocity = Vector3.ZERO
        await _frames(45)
        # The tool models live in the first-person rig; the third-person view has
        # its own probe. Ask for first person once the game is really playing.
        if explorer.active and explorer.third_person:
                explorer.toggle_view()
                await _frames(3)
        _check(explorer.is_on_floor(), "Explorer starts on the meadow floor")
        _check(explorer.blaster.visible and explorer.blaster.is_visible_in_tree(), "The Starbolt model is visible on boot")
        # 450: the rebuilt Starbolt is one named mesh with one atlas; keep the
        # full-model guard by checking that mesh and its triangle budget
        # (glTF 3,442; the engine splits flat-shaded corners to ~4,114).
        var star_model := explorer.blaster.find_child("StarBlaster", true, false) as MeshInstance3D
        var blaster_tris := 0
        if star_model != null and star_model.mesh != null:
                var bmesh: Mesh = star_model.mesh
                for s in bmesh.get_surface_count():
                        var arrays := bmesh.surface_get_arrays(s)
                        var indices = arrays[Mesh.ARRAY_INDEX]
                        if indices != null and indices.size() > 0:
                                blaster_tris += indices.size() / 3
                        else:
                                blaster_tris += arrays[Mesh.ARRAY_VERTEX].size() / 3
        _check(star_model != null and blaster_tris >= 3000 and blaster_tris <= 4500, "The Starbolt ships its full model (%d triangles)" % blaster_tris)

        Input.action_press("forward")
        await _frames(40)
        var moving_speed := Vector2(explorer.velocity.x, explorer.velocity.z).length()
        _check(moving_speed > 4.6, "Walking reaches near full speed promptly (%.2f m/s)" % moving_speed)
        Input.action_release("forward")
        await _frames(24)
        var stopped_speed := Vector2(explorer.velocity.x, explorer.velocity.z).length()
        _check(stopped_speed < 0.5, "Releasing movement stops promptly (%.2f m/s)" % stopped_speed)

        var walk_start := explorer.position
        Input.action_press("forward")
        await _frames(210)
        Input.action_release("forward")
        _check(explorer.is_on_floor() and walk_start.distance_to(explorer.position) > 8.0, "A ground-level walk stays on the meadow")

        var start_y := explorer.position.y
        var peak_y := start_y
        var landed := false
        explorer.pending_jump = true
        Input.action_press("jump")
        for i in 120:
                await physics_frame
                peak_y = maxf(peak_y, explorer.position.y)
                if i == 30:
                        Input.action_release("jump")
                if i > 20 and explorer.is_on_floor():
                        landed = true
                        break
        _check(peak_y - start_y > 0.55, "Jump has a child-readable arc (%.2f m)" % (peak_y - start_y))
        _check(landed, "Jump lands back on the floor")

        var touch_start := explorer.position.y
        var touch_peak := touch_start
        explorer.jump_hold = true
        explorer.pending_jump = true
        for i in 100:
                await physics_frame
                touch_peak = maxf(touch_peak, explorer.position.y)
                if i == 20:
                        explorer.jump_hold = false
                if i > 20 and explorer.is_on_floor():
                        break
        _check(touch_peak - touch_start > 0.55, "Touch jump hold works without a keyboard action")

        explorer._look(Vector2(0.0, -10000.0))
        _check(explorer.camera.rotation.x <= 1.3201, "Camera pitch clamps looking up")
        explorer._look(Vector2(0.0, 10000.0))
        _check(explorer.camera.rotation.x >= -1.3201, "Camera pitch clamps looking down")

        explorer._switch_tool()
        _check(explorer.using_whisk and explorer.whisk.visible, "Tool switch shows the Leafwhisk")
        explorer._switch_tool()
        _check(not explorer.using_whisk and not explorer.whisk.visible, "Tool switch returns to the Starbolt")
        _check(explorer.blaster.visible and explorer.blaster.is_visible_in_tree(), "Tool switch restores the Starbolt model")
        explorer.set_active(false)
        _check(not explorer.blaster.visible, "Pausing stows the Starbolt")
        explorer.set_active(true)
        _check(explorer.blaster.visible, "Resuming shows the Starbolt again")

        explorer._switch_tool()
        explorer.reduced_motion = true
        explorer.zap_finger = 0
        await _frames(4)
        _check(not explorer.whisk_particles.emitting, "Reduced motion stops whisk suction particles")
        explorer.zap_finger = -1
        explorer.reduced_motion = false

        game.queue_free()
        await process_frame
        print("Movement smoke: %d failure(s)" % errors)
        quit(1 if errors else 0)


func _frames(count: int) -> void:
        for i in count:
                await physics_frame


func _check(result: bool, message: String) -> void:
        if result:
                print("PASS: ", message)
        else:
                errors += 1
                push_error(message)
