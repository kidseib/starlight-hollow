class_name DeveloperConsole
extends CanvasLayer

## Local-only diagnostic console for alpha playtests. It is created only when
## developer mode is enabled (--dev/--developer, an editor build, or a
## data/developer.enabled file beside the portable EXE). It never writes normal
## progress: the game boots with the dev profile when this layer exists.

const HELP := """Commands:
  help                 This list
  status | position    Zone, coordinates, camera and save profile
  savepath             Normal/dev save and settings paths
  teleport ZONE        Load a zone through the normal travel path
  respawn              Return to the current safe spawn
  noclip on|off        Toggle player collision
  collision            Show/hide collision shapes
  triggers             Show/hide Area3D trigger volumes
  inspect              Raycast the object under the crosshair
  audio                Recent narration lifecycle events
  audiostop            Stop and clear narration
  quests               Quest progress
  questreset ID        Dev profile: reset one quest and its items
  audioreplay          Replay the last valid narration cue
  legacyimport         Copy an Alpha 7 user:// save into the normal profile
  lighting default     Restore the simple default lighting
  report               Write a local diagnostic report
  unlockall            Dev profile: mark stations and stars complete
  newgame              Dev profile: archive and reset the dev save
  shadows on|off       Toggle the sun shadow
  fog on|off           Toggle environment fog
  fps                  Frame and renderer counters
  screenshot           Save a viewport PNG in the portable data folder
  reload               Reload the current scene
  quit                 Close the game"""

var game
var panel: PanelContainer
var output: RichTextLabel
var input: LineEdit
var history: Array[String] = []
var history_index := -1
var was_active := false
var overlay: Node3D
var noclip_original_mask := 0
var noclip_original_layer := 0
var shadow_original := false
var fog_original := false


func setup(owner_game) -> void:
    game = owner_game
    layer = 128
    process_mode = Node.PROCESS_MODE_ALWAYS
    visible = false
    _build_ui()
    set_process_input(true)


func _build_ui() -> void:
    panel = PanelContainer.new()
    panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
    panel.offset_top = -250
    panel.offset_left = 24
    panel.offset_right = -24
    panel.offset_bottom = -18
    var style := StyleBoxFlat.new()
    style.bg_color = Color("#11151fee")
    style.border_color = Color("#8fd6c7")
    style.set_border_width_all(1)
    style.set_corner_radius_all(10)
    panel.add_theme_stylebox_override("panel", style)
    add_child(panel)
    var stack := VBoxContainer.new()
    stack.add_theme_constant_override("separation", 6)
    panel.add_child(stack)
    var title := Label.new()
    title.text = "STARLIGHT HOLLOW • DEVELOPER MODE  (F10 or ` to close)"
    title.add_theme_color_override("font_color", Color("#8fd6c7"))
    stack.add_child(title)
    output = RichTextLabel.new()
    output.bbcode_enabled = false
    output.fit_content = false
    output.scroll_active = true
    output.custom_minimum_size = Vector2(0, 160)
    output.add_theme_color_override("default_color", Color("#e8eee9"))
    stack.add_child(output)
    input = LineEdit.new()
    input.placeholder_text = "help"
    input.add_theme_color_override("font_color", Color.WHITE)
    input.add_theme_color_override("caret_color", Color("#ffd28a"))
    input.text_submitted.connect(_submit)
    stack.add_child(input)
    _print("Developer console ready. Type help.")


func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        var key: int = event.keycode
        if key == KEY_F10 or key == KEY_QUOTELEFT:
            toggle()
            get_viewport().set_input_as_handled()
            return
        if visible and key == KEY_ESCAPE:
            close()
            get_viewport().set_input_as_handled()
            return
        if visible and key == KEY_UP:
            _history(-1)
            get_viewport().set_input_as_handled()
            return
        if visible and key == KEY_DOWN:
            _history(1)
            get_viewport().set_input_as_handled()
            return
        if visible and key == KEY_TAB:
            _complete()
            get_viewport().set_input_as_handled()


func toggle() -> void:
    if visible:
        close()
    else:
        open()


func open() -> void:
    if visible:
        return
    was_active = is_instance_valid(game.explorer) and game.explorer.active
    visible = true
    if was_active:
        game.explorer.set_active(false)
    Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    input.grab_focus()
    input.clear()
    _print("")


func close() -> void:
    if not visible:
        return
    visible = false
    if was_active and is_instance_valid(game.explorer):
        game.explorer.set_active(true)
    elif is_instance_valid(game.explorer):
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _submit(text: String) -> void:
    var command := text.strip_edges()
    if command.is_empty():
        return
    history.append(command)
    history_index = history.size()
    input.clear()
    _print("> " + command)
    _run(command)


func _run(command: String) -> void:
    var parts := command.split(" ", false)
    var verb := parts[0].to_lower()
    match verb:
        "help":
            _print(HELP)
        "status", "position":
            _print(_status())
        "savepath":
            _print("save: %s\nsettings: %s\nportable: %s\nprofile: %s" % [
                game.progress.base, StoragePaths.settings_path(game.profile), StoragePaths.portable(), game.profile,
            ])
        "teleport":
            _teleport(parts)
        "respawn":
            _respawn()
        "noclip":
            _noclip(parts)
        "collision", "collisions":
            _toggle_overlay(false)
        "triggers":
            _toggle_overlay(true)
        "inspect":
            _inspect()
        "audio":
            _print(NarrationLog.describe())
        "audiostop":
            game._cancel_narration("developer")
            _print("Narration stopped and queued lines cleared.")
        "quests":
            _quests()
        "questreset":
            _quest_reset(parts)
        "audioreplay":
            _audio_replay()
        "legacyimport":
            _legacy_import()
        "lighting":
            _lighting(parts)
        "report":
            _report()
        "unlockall":
            _unlock_all()
        "newgame":
            _new_dev_game()
        "shadows":
            _shadow(parts)
        "fog":
            _fog(parts)
        "fps":
            _print(_stats())
        "screenshot":
            _screenshot()
        "reload":
            get_tree().reload_current_scene()
        "quit":
            _quit_after_audio()
        _:
            _print("Unknown command '%s'. Type help." % verb)


## 605: the developer `quit` verb takes the same way out as a window close: stop
## the audio beds, let about 0.25 s pass (one audio mix step), then quit, so the
## exit does not leak the three beds as `6 ObjectDB instances were leaked`.
func _quit_after_audio() -> void:
    if is_instance_valid(game):
        # 693: write a pending delayed save (roll stand seat) before quitting.
        if game.progress != null and game.progress.write_pending():
            game.progress.write()
        if is_instance_valid(game.voice):
            game.voice.stop()
        if is_instance_valid(game.sound):
            game.sound.stop()
    await get_tree().create_timer(0.25, true, false, true).timeout
    get_tree().quit()


func _status() -> String:
    var player: Explorer = game.explorer
    var zone: String = game.island.id if is_instance_valid(game.island) else "?"
    return "zone=%s pos=%s yaw=%.1f pitch=%.1f active=%s profile=%s\nsave=%s" % [
        zone, player.global_position, rad_to_deg(player.rotation.y), rad_to_deg(player.camera.rotation.x),
        player.active, game.profile, game.progress.base,
    ]


func _teleport(parts: PackedStringArray) -> void:
    if parts.size() < 2:
        _print("Usage: teleport ZONE")
        return
    var zone := parts[1]
    if not game.catalog.zones.has(zone):
        _print("Unknown zone. Known: " + ", ".join(game.catalog.zones.keys()))
        return
    if game.island.id == zone:
        var spawn: Vector3 = AdventureContent.vec(game.catalog.zones[zone].spawn)
        game.explorer.position = spawn + Vector3.UP * 0.2
        game.explorer.velocity = Vector3.ZERO
    else:
        game._travel(zone)
    _print("Teleported to " + zone)


func _respawn() -> void:
    game.explorer.position = game.spawn.origin
    game.explorer.velocity = Vector3.ZERO
    _print("Respawned at " + str(game.spawn.origin))


func _noclip(parts: PackedStringArray) -> void:
    if parts.size() < 2 or parts[1].to_lower() not in ["on", "off"]:
        _print("Usage: noclip on|off")
        return
    var on := parts[1].to_lower() == "on"
    if on:
        noclip_original_mask = game.explorer.collision_mask
        noclip_original_layer = game.explorer.collision_layer
        game.explorer.collision_mask = 0
        game.explorer.collision_layer = 0
    else:
        game.explorer.collision_mask = noclip_original_mask if noclip_original_mask else 3
        game.explorer.collision_layer = noclip_original_layer if noclip_original_layer else 1
    _print("Noclip " + ("on" if on else "off"))


func _toggle_overlay(areas: bool) -> void:
    if is_instance_valid(overlay):
        overlay.queue_free()
        overlay = null
        _print("Overlay hidden.")
        return
    overlay = Node3D.new()
    overlay.name = "DeveloperCollisionOverlay"
    game.add_child(overlay)
    var count := 0
    for shape: CollisionShape3D in game.find_children("*", "CollisionShape3D", true, false):
        if shape.shape == null:
            continue
        var parent := shape.get_parent()
        var is_area := parent is Area3D
        if is_area != areas:
            continue
        if parent is Area3D and not (parent as Area3D).monitoring:
            continue
        var mesh := MeshInstance3D.new()
        mesh.mesh = shape.shape.get_debug_mesh()
        var material := StandardMaterial3D.new()
        material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
        material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
        material.albedo_color = Color("#ff6b7a99") if not is_area else Color("#ffe27a99")
        if not is_area and parent is StaticBody3D:
            var body := parent as StaticBody3D
            if body.collision_layer == 0:
                material.albedo_color = Color("#8d8d8d66")
            elif body.collision_layer & 2:
                material.albedo_color = Color("#78d8ff99")
        mesh.material_override = material
        mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
        overlay.add_child(mesh)
        mesh.global_transform = shape.global_transform
        var label := Label3D.new()
        label.text = "%s  L%d" % [parent.name, (parent as CollisionObject3D).collision_layer if parent is CollisionObject3D else 0]
        label.font_size = 28
        label.no_depth_test = true
        label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
        label.modulate = material.albedo_color
        overlay.add_child(label)
        label.global_position = shape.global_position + Vector3.UP * 0.25
        count += 1
    _print("Showing %d %s shape(s)." % [count, "trigger" if areas else "collision"])


func _inspect() -> void:
    var camera: Camera3D = game.explorer.camera
    var from := camera.global_position
    var to := from + -camera.global_basis.z * 30.0
    var query := PhysicsRayQueryParameters3D.create(from, to, 0xFFFFFFFF)
    var hit: Dictionary = game.get_world_3d().direct_space_state.intersect_ray(query)
    if hit.is_empty():
        _print("Ray hit nothing within 30 m.")
        return
    var collider: Object = hit.collider
    var node := collider as Node
    var shape_info := ""
    if node is CollisionObject3D:
        var bodies := node.find_children("*", "CollisionShape3D", true, false)
        if not bodies.is_empty() and bodies[0].shape:
            shape_info = bodies[0].shape.get_class()
    _print("hit=%s\npath=%s\nscript=%s\nlayer=%s mask=%s shape=%s point=%s normal=%s" % [
        hit.collider.get_class(), node.get_path() if node else "?", node.get_script().resource_path if node and node.get_script() else "none",
        node.collision_layer if node is CollisionObject3D else "?", node.collision_mask if node is CollisionObject3D else "?",
        shape_info, hit.position, hit.normal,
    ])


func _quests() -> void:
    var lines: Array[String] = []
    for id: String in game.catalog.quests:
        var quest: Dictionary = game.catalog.quests[id]
        var found := 0
        for item: Dictionary in quest.get("items", []):
            if game.progress.quest_items.has(item.id):
                found += 1
        lines.append("%s  %s  items=%d/%d" % [
            id, "complete" if game.progress.quests.has(quest.id) else "open",
            found, quest.get("items", []).size(),
        ])
    _print("\n".join(lines))


func _quest_reset(parts: PackedStringArray) -> void:
    if game.profile != "dev":
        _print("Refused: questreset is only available in the dev profile.")
        return
    if parts.size() < 2:
        _print("Usage: questreset ID. Known: " + ", ".join(game.catalog.quests.keys()))
        return
    var id := parts[1]
    var quest: Dictionary = game.catalog.quests.get(id, {})
    if quest.is_empty():
        for candidate: Dictionary in game.catalog.quests.values():
            if candidate.get("id", "") == id:
                quest = candidate
                break
    if quest.is_empty():
        _print("Unknown quest id: " + id)
        return
    game.progress.quests.erase(quest.id)
    for item: Dictionary in quest.get("items", []):
        game.progress.quest_items.erase(item.id)
    game.progress.write()
    _print("Reset quest %s in the dev profile." % id)


func _legacy_import() -> void:
    if game.profile != "dev":
        _print("Refused: legacyimport is only available in the developer profile.")
        return
    var copied := StoragePaths.migrate_legacy("normal")
    if copied > 0:
        _print("Imported %d legacy file(s) into the normal profile. Restart without developer mode." % copied)
    else:
        _print("No legacy save found in Godot user:// storage. Nothing was changed.")


func _audio_replay() -> void:
    if NarrationLog.last_played.is_empty():
        _print("No valid narration cue has played yet.")
        return
    var cue := NarrationLog.last_played.get_basename()
    game._speak(game.catalog.clip(cue), "Developer replay")
    _print("Replaying " + cue)


func _unlock_all() -> void:
    if game.profile != "dev":
        _print("Refused: unlockall is only available in the dev profile.")
        return
    for world: Dictionary in game.catalog.zones.values():
        for station: Dictionary in world.stations + world.puzzles:
            game.progress.solved[station.id] = true
    for id: String in game.catalog.star_order:
        game.progress.stars[id] = true
    game.progress.write()
    _print("Dev profile marked all stations and stars complete.")


func _new_dev_game() -> void:
    if game.profile != "dev":
        _print("Refused: newgame is only available in the dev profile.")
        return
    for slot in 2:
        var source := "%s-%d.json" % [game.progress.base, slot]
        if FileAccess.file_exists(source):
            DirAccess.copy_absolute(source, source + ".bak")
            DirAccess.remove_absolute(source)
    game.progress = AdventureSave.new(game.catalog, game.progress.base)
    game.progress.profile = "dev"
    game._travel("meadow")
    _print("Dev save archived and reset.")


func _lighting(parts: PackedStringArray) -> void:
    if parts.size() < 2 or parts[1].to_lower() != "default":
        _print("Usage: lighting default")
        return
    var env := game.get_node_or_null("Air") as WorldEnvironment
    var sun := game.get_node_or_null("Sun") as DirectionalLight3D
    if env == null or env.environment == null or sun == null:
        _print("No lighting rig in this scene.")
        return
    var palette: Dictionary = game.island.definition.palette
    var horizon := AdventureContent.color(int(palette.skyBottom))
    RenderStyle.apply_environment(env.environment, game.island.id == "meadow", horizon)
    RenderStyle.apply_sun(sun, game.island.id == "meadow", game.island.id == "hollow", AdventureContent.color(int(palette.sun)))
    _print("Restored the simple default lighting.")


func _report() -> void:
    var dir := StoragePaths.log_dir()
    DirAccess.make_dir_recursive_absolute(dir)
    var path := dir.path_join("report-%d.txt" % Time.get_unix_time_from_system())
    var lines: Array[String] = [
        "Starlight Hollow developer report",
        "time=" + Time.get_datetime_string_from_system(),
        _status(),
        _stats(),
        "savepath=" + game.progress.base,
        "portable=" + str(StoragePaths.portable()) + " error=" + str(StoragePaths.portable_error()),
        "--- narration ---",
        NarrationLog.describe(40),
        "--- quests ---",
    ]
    for id: String in game.catalog.quests:
        lines.append("%s=%s" % [id, "complete" if game.progress.quests.has(game.catalog.quests[id].id) else "open"])
    var file := FileAccess.open(path, FileAccess.WRITE)
    if file == null:
        _print("Could not write report: %d" % FileAccess.get_open_error())
        return
    file.store_string("\n".join(lines))
    file.close()
    _print("Saved " + path)


func _shadow(parts: PackedStringArray) -> void:
    var sun := game.get_node_or_null("Sun") as DirectionalLight3D
    if sun == null:
        _print("No sun in this scene.")
        return
    if parts.size() < 2 or parts[1].to_lower() not in ["on", "off"]:
        _print("Shadows currently " + ("on" if sun.shadow_enabled else "off") + ". Usage: shadows on|off")
        return
    sun.shadow_enabled = parts[1].to_lower() == "on"
    _print("Shadows " + ("on" if sun.shadow_enabled else "off"))


func _fog(parts: PackedStringArray) -> void:
    var env := game.get_node_or_null("Air") as WorldEnvironment
    if env == null or env.environment == null:
        _print("No environment in this scene.")
        return
    if parts.size() < 2 or parts[1].to_lower() not in ["on", "off"]:
        _print("Fog currently " + ("on" if env.environment.fog_enabled else "off") + ". Usage: fog on|off")
        return
    env.environment.fog_enabled = parts[1].to_lower() == "on"
    _print("Fog " + ("on" if env.environment.fog_enabled else "off"))


func _stats() -> String:
    return "fps=%.1f process=%.2f ms physics=%.2f ms draw_calls=%d objects=%d" % [
        Engine.get_frames_per_second(),
        Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
        Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0,
        Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
        Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
    ]


func _screenshot() -> void:
    if DisplayServer.get_name() == "headless":
        _print("Screenshot unavailable: the headless renderer draws no frames.")
        return
    var dir := StoragePaths.screenshot_dir()
    DirAccess.make_dir_recursive_absolute(dir)
    var path := dir.path_join("starlight-%d.png" % Time.get_unix_time_from_system())
    var image := get_viewport().get_texture().get_image()
    if image == null or image.is_empty():
        _print("Screenshot unavailable in this renderer.")
        return
    var error := image.save_png(path)
    _print(("Saved " + path) if error == OK else ("Screenshot failed: %d" % error))


func _history(step: int) -> void:
    if history.is_empty():
        return
    history_index = clampi(history_index + step, 0, history.size() - 1)
    input.text = history[history_index]
    input.caret_column = input.text.length()


func _complete() -> void:
    var typed := input.text.strip_edges().to_lower()
    var names := ["help", "status", "savepath", "teleport", "respawn", "noclip", "collision", "triggers", "inspect", "audio", "audiostop", "audioreplay", "quests", "questreset", "lighting", "report", "unlockall", "newgame", "shadows", "fog", "fps", "screenshot", "reload", "quit"]
    var matches: Array[String] = []
    for name in names:
        if name.begins_with(typed):
            matches.append(name)
    if matches.size() == 1:
        input.text = matches[0] + " "
        input.caret_column = input.text.length()
        return
    _print("  ".join(matches) if not matches.is_empty() else "No matching command.")


func _print(text: String) -> void:
    if output.text.is_empty():
        output.text = text
    else:
        output.text += "\n" + text
    output.scroll_to_line(output.get_line_count())
