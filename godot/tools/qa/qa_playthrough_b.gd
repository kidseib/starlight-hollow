# Playthrough B: exploratory player. Islands are unlocked up front so the tour
# can run backwards through the campaign, stopping for curios, friends, lessons
# and every optional interaction along the way.
extends "res://tools/qa/qa_base.gd"

var spoken: Array = []


func _scenario() -> void:
        await _skip_cinematic()
        await _frames(8)
        _unlock_all()
        await _frames(4)

        var order := ["cove", "words", "peaks", "falls", "grove"]
        for id: String in order:
                _cross_arch(id)
                await _frames(26)
                _check(game.island.id == id, "Explorer wanders to %s out of order" % id)
                var island = game.island
                island.narrated.connect(func(line: Array) -> void: spoken.append(line))
                var curios := 0
                for item: Dictionary in island.curios:
                        spoken.clear()
                        island._zap_curio(item)
                        _check(_spoke(), "%s %s curio speaks when inspected" % [id, item.spec.kind])
                        spoken.clear()
                        island._zap_curio(item)
                        _check(_spoke(), "%s %s curio answers a second look" % [id, item.spec.kind])
                        curios += 1
                _note("%s curios inspected=%d" % [id, curios])
                var greeted := 0
                for friend: Node3D in island.friends:
                        for child in friend.get_children():
                                if child is ZapTarget:
                                        spoken.clear()
                                        (child as ZapTarget).zap()
                                        _check(_spoke(), "%s friend answers a zap" % id)
                                        greeted += 1
                _note("%s friends greeted=%d" % [id, greeted])
                _check(greeted > 0, "%s has friends to meet" % id)
                _check(island.quest != null and not island.quest.complete, "%s quest is still waiting" % id)
                _note("capture island=%s title=%s in_tree=%s visible=%s children=%d world=%s" % [
                        game.island.id, game.hud.adventure_title, str(game.island.is_inside_tree()),
                        str(game.island.visible), game.island.get_child_count(), str(game.world.visible)])
                _capture("B-%s-explored" % id)
                _cross_arch("meadow")
                await _frames(20)

        # Optional systems reachable from the hub.
        await _tap(KEY_C)
        await _frames(8)
        _check(game.hud.codex_open(), "C opens the Explorer's Codex")
        _check(Input.mouse_mode == Input.MOUSE_MODE_VISIBLE, "The codex frees the mouse")
        await _tap(KEY_C)
        await _frames(8)
        _check(not game.hud.codex_open(), "C closes the codex again")
        _check(explorer.active, "Closing the codex returns control")
        _check(Input.mouse_mode == Input.MOUSE_MODE_CAPTURED, "Closing the codex recaptures the mouse")

        await _tap(KEY_C)
        await _frames(8)
        await _tap(KEY_ESCAPE)
        await _frames(8)
        _check(not game.hud.codex_open(), "Escape closes the codex instead of stacking menus")

        await _tap(KEY_R)
        await _frames(4)
        _check(explorer.active, "Replay line keeps the explorer in control")
        await _capture("B99-hub")


func _spoke() -> bool:
        if spoken.is_empty():
                return false
        var line: Array = spoken[0]
        return line.size() > 1 and not str(line[1]).is_empty()
