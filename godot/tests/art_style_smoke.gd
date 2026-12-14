extends SceneTree

const GAME := preload("res://world/meadow.tscn")

var game
var errors := 0
var base := "user://art-style-smoke-%d" % Time.get_ticks_usec()


func _initialize() -> void:
        call_deferred("_run")


func _run() -> void:
        game = GAME.instantiate()
        game.save_base = base
        root.add_child(game)
        await _frames(5)
        game._begin_play()
        await _frames(5)
        for zone in ["meadow", "grove", "falls", "peaks", "words", "cove", "hollow"]:
                game._travel(zone)
                await _frames(10)
                var environment: Environment = game.get_node("Air").environment
                _check(not environment.glow_enabled, zone + " has no bloom")
                _check(not environment.ssao_enabled and not environment.ssil_enabled, zone + " has no heavy screen-space effects")
                # 306: the exposure and the fog ceiling are asked of RenderStyle,
                # which owns one exact value per grade: GL 0.86 / 0.0010 and
                # Forward+ 0.96 / 0.0016. 304 gave the second backend its own
                # grade, 305's suite caught these two checks still pinning the GL
                # numbers, and the owner accepted the thicker air on that backend.
                _check(environment.fog_density <= RenderStyle.fog_ceiling_for(), zone + " keeps fog light")
                var shadows: Array = game.island.find_children("ContactShadow", "MeshInstance3D", true, false)
                _check(shadows.size() > 0, zone + " has a contact shadow")
                _check(is_equal_approx(environment.tonemap_exposure, RenderStyle.exposure_for()),
                        zone + " uses the shared exposure baseline")
                _check(RenderStyle.EXPOSURE <= 1.05, "The shared exposure stays near neutral")
        await _stop()
        print("Art style smoke: %d failure(s)" % errors)
        quit(1 if errors else 0)


func _frames(count: int) -> void:
        for i in count:
                await physics_frame


func _stop() -> void:
        if is_instance_valid(game):
                game.queue_free()
        await process_frame
        for slot in 2:
                DirAccess.remove_absolute("%s-%d.json" % [base, slot])


func _check(ok: bool, label: String) -> void:
        if ok:
                print("PASS: ", label)
        else:
                errors += 1
                printerr("FAIL: ", label)
