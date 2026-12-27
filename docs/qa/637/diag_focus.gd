extends "res://tools/qa/qa_base.gd"

## Piece 637 diagnostic (scratch, not in the suite): read the game's own hold
## state on the words find while a real desktop focus-out happens mid-hold.
##
## A helper PowerShell WinForms window is used to move the desktop focus:
##   1. helper shows a form -> the game window gets NOTIFICATION_APPLICATION_FOCUS_OUT;
##      the probe waits until the window is unfocused, writes a.txt, the helper
##      closes the form and the game window gets the focus back;
##   2. the probe presses E and starts the hold; at physics frame 12 it writes
##      b.txt and the helper shows the form again -> real focus-out mid-hold.
## Each frame logs Input.is_action_pressed("zap"), explorer.zap_held(),
## node.holding(), node.hold, node.taken and the window focus flag.

const PS := """
Add-Type -AssemblyName System.Windows.Forms
$dir = '%s'
function Show-Form {
  $f = New-Object System.Windows.Forms.Form
  $f.Width = 40; $f.Height = 40; $f.StartPosition = 'Manual'; $f.Left = 0; $f.Top = 0
  $f.Show(); $f.Activate()
  for ($i = 0; $i -lt 20; $i++) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 20 }
  return $f
}
$f = Show-Form
$n = 0
while (-not (Test-Path (Join-Path $dir 'a.txt')) -and $n -lt 500) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 20; $n++ }
$f.Close(); [System.Windows.Forms.Application]::DoEvents()
$n = 0
while (-not (Test-Path (Join-Path $dir 'b.txt')) -and $n -lt 750) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 20; $n++ }
$f2 = Show-Form
Start-Sleep -Milliseconds 1500
$f2.Close()
"""

func _scenario() -> void:
	var dir := ProjectSettings.globalize_path("user://d637-focus")
	DirAccess.make_dir_recursive_absolute(dir)
	for f in ["a.txt", "b.txt"]:
		DirAccess.remove_absolute(dir.path_join(f))
	await _wait_control()
	_ensure_playing()
	game.progress.story["opening-lantern-ask"] = false
	game.progress.story["star-lantern-lit"] = true
	game.progress.story["star-wick"] = true
	game.progress.write()
	await _seconds(0.4)
	var ok := await _go("words")
	print("D637_GO ok=%s zone=%s" % [str(ok), str(game.island.id)])
	await _seconds(0.4)
	var node: Node3D = null
	for n in root.get_tree().get_nodes_in_group("found_secret"):
		if str(n.flag) == "find-words-shade":
			node = n
	if node == null:
		print("D637_NO_NODE")
		_complete()
		return
	var here: Vector3 = node.centre()
	var away := _approach(here)
	await _stand_at(here + away * 1.8, here + Vector3.UP * 0.20)
	await _frames(4)
	print("D637_START prompt='%s' gap=%.2f focus=%s holding=%s hold=%.2f" % [
		str(game.hud.prompt_text), node.flat_gap(), str(root.has_focus()), str(node.holding()), float(node.hold)])
	OS.create_process("powershell.exe", ["-NoProfile", "-WindowStyle", "Hidden", "-Command", PS % dir.replace("\\", "/")])
	var waited := 0
	while root.has_focus() and waited < 400:
		await physics_frame
		waited += 1
	print("D637_FOCUS_LOST after_frames=%d focus=%s" % [waited, str(root.has_focus())])
	var f := FileAccess.open(dir.path_join("a.txt"), FileAccess.WRITE)
	f.store_string("1")
	f.close()
	waited = 0
	while not root.has_focus() and waited < 600:
		await physics_frame
		waited += 1
	print("D637_FOCUS_BACK after_frames=%d focus=%s" % [waited, str(root.has_focus())])
	await _frames(6)
	await _key(KEY_E, true)
	var fired := false
	var max_hold := 0.0
	var pressed_frames := 0
	var first_drop := -1
	var represses := 0
	var prev_pressed := true
	for i in 300:
		await physics_frame
		var pressed := Input.is_action_pressed("zap")
		var holding := bool(node.holding())
		var h := float(node.hold)
		max_hold = maxf(max_hold, h)
		if holding:
			pressed_frames += 1
		if not pressed and first_drop < 0:
			first_drop = i
		if i < 20 or i % 10 == 0 or pressed != prev_pressed or bool(node.taken):
			print("D637_F frame=%d pressed=%s zap_held=%s holding=%s hold=%.3f taken=%s focus=%s" % [
				i, str(pressed), str(explorer.zap_held()), str(holding), h, str(bool(node.taken)), str(root.has_focus())])
		prev_pressed = pressed
		if bool(node.taken):
			break
		if i == 12 and not fired:
			fired = true
			var fb := FileAccess.open(dir.path_join("b.txt"), FileAccess.WRITE)
			fb.store_string("1")
			fb.close()
			print("D637_STEAL frame=12 fired=true")
		# 637 probe fix under test: if the game no longer sees the held hand,
		# send the same key down again (the probe still means to hold E).
		if not holding:
			_key(KEY_E, true)
			represses += 1
	await _key(KEY_E, false)
	await _seconds(0.4)
	print("D637_END taken=%s max_hold=%.3f pressed_frames=%d first_drop_frame=%d represses=%d focus=%s" % [
		str(bool(node.taken)), max_hold, pressed_frames, first_drop, represses, str(root.has_focus())])
	_complete()


func _approach(here: Vector3, radius := 5.5) -> Vector3:
	var best := Vector3(0.0, 0.0, 1.0)
	var best_score := 1.0e9
	for i in 24:
		var angle := TAU * float(i) / 24.0
		var dir := Vector3(cos(angle), 0.0, sin(angle))
		var p := here + dir * radius
		var ground := float(GroundProbe.height(game.island, p.x, p.z, here.y))
		var slope := absf(ground - here.y)
		var to_middle := Vector2(p.x, p.z).distance_to(Vector2(0.0, 14.0))
		var score := slope * 3.0 + to_middle * 0.04
		if score < best_score:
			best_score = score
			best = dir
	return best


func _stand_at(spot: Vector3, look: Vector3, on_top := false) -> void:
	var place := spot
	if on_top:
		place.y = spot.y + 0.10
	else:
		place.y = float(GroundProbe.height(game.island, spot.x, spot.z, spot.y)) + 0.10
	explorer.global_position = place
	explorer.velocity = Vector3.ZERO
	_ensure_playing()
	await _aim_at(look)
	await _seconds(0.5)
	await _frames(6)
