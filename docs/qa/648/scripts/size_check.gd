# 648: prints the real window and viewport size at the launch resolution, so the
# size a windowed probe log was made at is measured, not assumed.
# Run: Godot --main-pack <EXE> --windowed --rendering-driver d3d12 --resolution WxH
#        --position 0,0 --script <this file>
extends SceneTree


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	# Give the window manager time to apply the launch --resolution before reading.
	for i in 40:
		await process_frame
	await create_timer(0.6).timeout
	var w := DisplayServer.window_get_size()
	var vp: Vector2 = root.get_visible_rect().size
	var screen := DisplayServer.screen_get_size()
	print("SIZE655 display=%s screen=%dx%d window=%dx%d viewport=%dx%d" % [DisplayServer.get_name(), screen.x, screen.y, w.x, w.y, int(round(vp.x)), int(round(vp.y))])
	quit(0)
