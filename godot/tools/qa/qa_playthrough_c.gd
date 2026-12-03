# Playthrough C: stress player. Repeated island travel, jumping, zapping, tool
# switching, pause open/close, save and reload cycles. Islands are unlocked up
# front so the loop can hammer every transition; this is a stability scenario,
# not a claim about normal campaign progression.
extends "res://tools/qa/qa_base.gd"

var node_baseline := 0
var mem_baseline := 0.0


func _scenario() -> void:
        await _skip_cinematic()
        await _frames(10)
        _unlock_all()
        await _frames(4)
        node_baseline = get_node_count()
        mem_baseline = Performance.get_monitor(Performance.MEMORY_STATIC)
        _note("baseline nodes=%d mem=%.1fMB" % [node_baseline, mem_baseline / 1048576.0])
        var base_time := 0.0
        for i in 60:
                await process_frame
                base_time += Performance.get_monitor(Performance.TIME_PROCESS)
        _note("baseline process time avg %.2f ms over 60 frames" % (base_time / 60.0 * 1000.0))

        for cycle in 8:
                for id: String in game.catalog.star_order:
                        _cross_arch(id)
                        await _frames(26)
                        _check(game.island.id == id, "Cycle %d reaches %s" % [cycle, id])
                        await _jump()
                        await _frames(6)
                        await _tap(KEY_Q)
                        await _tap(KEY_E)
                        await _tap(KEY_R)
                        _cross_arch("meadow")
                        await _frames(24)
                await _frames(4)
                _check(game.island.id == "meadow", "Cycle %d returns to the meadow" % cycle)
                _check(explorer.active, "Cycle %d leaves the explorer in control" % cycle)
                _check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Cycle %d keeps the mouse captured" % cycle)

        var nodes: int = get_node_count()
        var orphans := int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
        var mem := Performance.get_monitor(Performance.MEMORY_STATIC)
        _note("after stress nodes=%d orphans=%d mem=%.1fMB" % [nodes, orphans, mem / 1048576.0])
        _check(nodes < node_baseline * 1.5 + 200, "Travel stress does not accumulate scene nodes")
        _check(orphans < 60, "Travel stress does not leak orphan nodes")
        _check(mem < mem_baseline + 96.0 * 1048576.0, "Travel stress does not leak memory")

        # Pause open and close must restore control every time.
        for i in 3:
                await _tap(KEY_ESCAPE)
                await _frames(4)
                await _tap(KEY_ESCAPE)
                await _frames(6)
        _check(explorer.active, "Pause open and close keeps the explorer active")
        _check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Pause open and close restores mouse capture")

        # Save, reload and confirm progress survives.
        game.progress.write()
        var sparkles: int = game.progress.sparkles()
        await _shutdown()
        await _boot()
        await _skip_cinematic()
        await _frames(8)
        _check(game.progress.sparkles() == sparkles, "Reload after stress keeps sparkle progress")
        _check(game.progress.stars.is_empty(), "Forged star flags are rejected on reload")

        var frame_total := 0.0
        for i in 120:
                await process_frame
                frame_total += Performance.get_monitor(Performance.TIME_PROCESS)
        _note("process time avg %.2f ms over 120 frames (software renderer)" % (frame_total / 120.0 * 1000.0))
        _capture("C99-after-stress")


func _shutdown() -> void:
        if is_instance_valid(game):
                game.explorer.set_active(false)
                if is_instance_valid(game.voice):
                        game.voice.stop()
                if is_instance_valid(game.sound):
                        game.sound.stop()
                await process_frame
                OS.delay_msec(60)
                await process_frame
                game.queue_free()
                await process_frame
