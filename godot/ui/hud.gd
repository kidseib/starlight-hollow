extends Control

const VideoQuality = preload("res://ui/video_quality.gd")

signal entered
signal legacy_imported(code: String)
## 643: the story's closing card closed (button, cancel or its own timer).
signal ending_card_closed

var explorer: Explorer
var title: Label
var heading: Label
var enter_button: Button
var start_card: PanelContainer
var intro_shade: ColorRect
var caption: Label
var caption_card: Panel
var complete := false
var aiming := false
var aim_pulse := 0.0
var hit_flash := 0.0
## 491: third-person reticle telemetry. `third_reticle_draws` counts the frames
## the dot was actually painted; `last_third_reticle_state` is what it showed
## (clear, empty, blocked). The guard reads these next to the drawn pixels.
var third_reticle_draws := 0
var last_third_reticle_state := ""
var caption_time := 0.0
## 270: milliseconds the last `say()` took to set the text and fit the card.
var last_say_ms := 0.0
var adventure_title := ""
var adventure_goal := ""
## The opening arc has no objective card. Its goal is the lit lantern in the
## world and Honey's ask, not a quest log in the top-left corner.
var adventure_hidden := false
var berries := 0
var sparkles := 0
## 331: the opening-arc star tally and the star tokens that fly into it. It counts
## FunPass ORBS taken this visit (not save sparkles, which are the adventure card
## counter and stay unchanged). The tally only shows in the three opening zones.
var pickup_tally := 0
var pickup_tally_visible := false
var pickup_zone := "__initial__"
var star_flights: Array = []
var tally_bump := 0.0
var tally_flash := 0.0
## 634: every fifth pickup of a visit pulses the chip once and shows a short
## star line under it. One pulse per milestone, never a screen or a menu.
var milestone_text := ""
var milestone_timer := 0.0
var milestone_pulses := 0
var streak_text := ""
var streak_timer := 0.0
var star_flights_started := 0
var star_flights_landed := 0
var tally_bumps := 0
var using_whisk := false
var basket_count := 0
var import_button: Button
var import_window: PanelContainer
var import_text: TextEdit
var import_error: Label
var practice_step := -1
var opening_count := 0
var opening_total := 0
var prompt_text := ""
## 545: seconds left on a prompt that would otherwise clear (the same window as
## Explorer.ZAP_TOLERANCE); -1 when no hold is running.
var prompt_hold_left := -1.0
## 495: first-puzzle guide (the hub's three sunbeams). One objective card,
## one small persistent prompt, and an edge arrow to the next thing. All of it
## is plain HUD drawing like the adventure card and the prompt band.
const GUIDE_FAR := 11.0
var guide_active := false
var guide_title := ""
var guide_objective := ""
var guide_step := ""
var guide_prompt := ""
var guide_target := Vector3.INF
var guide_arrow_enabled := false
var guide_arrow_pos := Vector2.ZERO
var guide_arrow_angle := 0.0
var guide_arrow_visible := false
var guide_arrow_label := "Guide"
var guide_arrow_label_rect := Rect2()
var guide_arrow_target_screen := Vector2.ZERO
var guide_target_on_screen := false
var guide_card_rect := Rect2()
var guide_prompt_rect := Rect2()
var guide_arrow_rect := Rect2()
var guide_draws := 0
## One short first-time line, drawn in the prompt's own band. It is taught once
## and it follows the caption card, not the caption timer (piece 232's rule).
var hint_text := ""
var hint_time := 0.0
## 636: one clear "you did it" banner for the first sign completed in a save.
var first_done_title := ""
var first_done_sub := ""
var first_done_timer := 0.0
## Preview text drawn for one covered warmup frame so every glyph the task
## card, goal, prompt and solve badge need is rasterized at the real sizes.
var glyph_warm_text := ""
var glyph_warm_pickup := false
var options_button: Button
var grownups_button: Button
var options: PanelContainer
var comfort: PanelContainer
var report: Label
var gate: PanelContainer
var gate_expression: Label
var gate_entry: LineEdit
var gate_error: Label
var gate_answer := 0
var parent_unlocked := false
var celebration_book: PanelContainer
var celebration_return: Button
var celebration_totals: Label
## 643: the story's closing card, shown once at the end of the ending.
var ending_card: PanelContainer
var ending_card_return: Button
var ending_card_left := 0.0
var codex: PanelContainer
var codex_content: VBoxContainer
var codex_page := 0
var codex_title: Label
var codex_prev: Button
var codex_next: Button
var codex_was_active := false
## The cards that are up, in the order they opened. The last entry is the one on
## top: it draws above the others and it is the one B or Escape closes. Before
## piece 253 the close order was a fixed list with the Codex first, so with the
## gate over the Codex the press closed the covered card and left the one the
## child was looking at, and the Codex then handed play back under it.
var open_modals: Array[PanelContainer] = []
var save: AdventureSave
var voice_player: AudioStreamPlayer
var settings := ConfigFile.new()
var quality := "low"
var quality_button: Button
var fullscreen_button: Button
var view_button: Button
var captions_enabled := true
## Held by the opening cinematic: captions must stay readable while the
## explorer is deliberately inactive, or every spoken cinematic line is silent
## text-wise as well as spoken. This is private so a scene cannot leave the
## override behind by writing a public flag; the cinematic owns the hold through
## methods and releases it in finish().
var _captioned_hold := false
## 657: false from the moment `say()` sets a new caption until a processed frame
## has drawn it. The game reads this through `caption_unseen()` so a queued line
## never replaces a caption that has not had a frame on screen (a long frame
## stall can outlast the voice clip that set it).
var _caption_drawn := false
var large_ui := false
## Caption size is a separate accessibility axis from the large control HUD:
## a child may need the words bigger without changing every prompt and button.
var caption_size := 1
var caption_size_button: Button
var key_window: PanelContainer
var key_buttons: Dictionary = {}
var default_keys: Dictionary = {}
var _capture_action := ""
var _capture_button: Button
## The control that opened the key screen, so B puts the focus back on the row
## the player left from instead of dropping it on the first control in the list.
var _key_return: Control
const KEY_ACTIONS := [
	{"action": "forward", "label": "Walk forward"},
	{"action": "back", "label": "Walk back"},
	{"action": "left", "label": "Walk left"},
	{"action": "right", "label": "Walk right"},
	{"action": "jump", "label": "Hop"},
	{"action": "crouch", "label": "Crouch"},
	{"action": "zap", "label": "Use / zap"},
	{"action": "puff", "label": "Puff the wind"},
	{"action": "tool", "label": "Switch tool"},
	{"action": "replay", "label": "Listen again"},
	{"action": "codex", "label": "Codex"},
	{"action": "pause", "label": "Pause"},
]
const CAPTION_FONT_SIZES := [22, 27, 33]
const CAPTION_WIDTHS := [670.0, 720.0, 760.0]
## Minimum caption card heights. 581: the card also grows past these when a
## long line needs the room, so a 217-character line still fits (see
## `_fit_caption_card`).
const CAPTION_HEIGHTS := [90.0, 112.0, 136.0]
## Shared visual palette for the prompt badge. The contrast test reads these
## constants instead of restating them, so a colour change cannot silently
## leave the audit measuring yesterday's look.
const PROMPT_TEXT := Color("#ffe0a3")
const HINT_TEXT := Color("#fff2d2")
## 581: denser badge fill (was #25273edf) so a bright meadow or pink Peaks sky
## does not wash the badge out, plus a dark outline on every drawn label.
const BADGE_FILL := Color("#25273ef2")
const BADGE_RIM := Color("#8b7ba3")
## 581: legibility at 1200x690. The prompt used to be 17 px on a 38 px badge,
## the control strip 16 px and the adventure card 20/16/17 px, which the 578
## walk read as small and faint on bright scenes. Same palette and shapes, one
## step up in size, and the counter/tally text brought in line.
const BADGE_HEIGHT := 42.0
const BADGE_PAD_X := 40.0
const PROMPT_FONT := 21
const PROMPT_FONT_LARGE := 23
const CONTROL_FONT := 18
const CONTROL_FONT_LARGE := 22
const CARD_TITLE_FONT := 22
const CARD_GOAL_FONT := 19
const CARD_STATUS_FONT := 19
const TALLY_FONT := 24
const STREAK_FONT := 20
const WHISK_CHIP_FONT := 19
const TEXT_OUTLINE_SIZE := 4
const TEXT_OUTLINE := Color("#181a2c")
## One band above the bottom edge: the prompt sits at PROMPT_BAND_LIFT up from
## the bottom, the control strip at CONTROL_BAND_LIFT, and a caption card sits
## above whichever prompt band is in use with CAPTION_GAP between them.
const PROMPT_BAND_LIFT := 76.0
const CONTROL_BAND_LIFT := 28.0
const CAPTION_GAP := 10.0
const GUIDE_PROMPT_TOP_LIFT := 124.0
## True once the child uses the controller, false again on any key or mouse
## input. Drives which control legend the HUD draws.
var pad_active := false
## The device the Codex was opened with: its how-to view lists only that
## device's controls, and stays put while the card is open.
var codex_device := "keyboard_mouse"
var effects_volume := 0.7
var effects_changed: Callable
var menu_stack: VBoxContainer
var display_font: Font
var body_font: Font
var tagline: Label
var storage_notice: Label


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	display_font = load("res://assets/fonts/Fredoka.ttf")
	body_font = load("res://assets/fonts/Nunito.ttf")
	# Fredoka and Nunito carry no pictographs, so every icon in the HUD (star,
	# sun, heart, arrows, music note) used to render as an empty box. DejaVu
	# Sans is the silent fallback for those code points only.
	var symbols := load("res://assets/fonts/DejaVuSans.ttf") as Font
	if symbols:
		var glyphs: Array[Font] = [symbols]
		for font in [display_font, body_font]:
			if font is FontFile:
				(font as FontFile).fallbacks = glyphs
	var ui_theme := Theme.new()
	ui_theme.default_font = body_font
	ui_theme.default_font_size = 20
	theme = ui_theme
	intro_shade = ColorRect.new()
	intro_shade.color = Color("#10142655")
	add_child(intro_shade)
	intro_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE

	start_card = PanelContainer.new()
	start_card.add_theme_stylebox_override("panel", _panel(Color("#1d2138f2"), Color("#f0c883"), 26))
	add_child(start_card)
	start_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	start_card.offset_left = 54
	start_card.offset_top = -158
	start_card.custom_minimum_size = Vector2(430, 0)
	var stack := VBoxContainer.new()
	menu_stack = stack
	stack.add_theme_constant_override("separation", 10)
	start_card.add_child(stack)
	title = _label("✦  SUNBEAM MEADOW  ✦", 16, Color("#f5c98c"))
	title.add_theme_font_override("font", display_font)
	stack.add_child(title)
	heading = _label("Starlight Hollow", 47, Color("#fff8ea"))
	heading.add_theme_font_override("font", display_font)
	stack.add_child(heading)
	tagline = _label("A gentle adventure for curious explorers.", 18, Color("#f3ddba"))
	tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(tagline)
	enter_button = Button.new()
	enter_button.text = "Play"
	enter_button.custom_minimum_size = Vector2(0, 58)
	enter_button.add_theme_font_override("font", display_font)
	enter_button.add_theme_font_size_override("font_size", 28)
	enter_button.add_theme_color_override("font_color", Color("#252642"))
	enter_button.add_theme_color_override("font_hover_color", Color("#252642"))
	enter_button.add_theme_color_override("font_pressed_color", Color("#252642"))
	enter_button.add_theme_stylebox_override("normal", _panel(Color("#ffcc85"), Color("#ffdc9b"), 13))
	enter_button.add_theme_stylebox_override("hover", _panel(Color("#ffe3aa"), Color("#fff1d0"), 13))
	enter_button.add_theme_stylebox_override("pressed", _panel(Color("#edac6e"), Color("#fff1d0"), 13))
	enter_button.pressed.connect(func() -> void: entered.emit())
	stack.add_child(enter_button)
	import_button = Button.new()
	import_button.text = "Grown-ups • Import a beta save"
	import_button.hide()
	stack.add_child(import_button)
	import_window = _modal()
	var fields := VBoxContainer.new()
	fields.add_theme_constant_override("separation", 10)
	import_window.add_child(fields)
	fields.add_child(_label("Import beta progress", 27, Color("#fff2d2")))
	fields.add_child(_label("Paste the SH1 code from the beta pause screen.", 18, Color.WHITE))
	import_text = TextEdit.new()
	import_text.custom_minimum_size = Vector2(440, 96)
	import_text.placeholder_text = "SH1.…"
	import_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	fields.add_child(import_text)
	import_error = _label("", 16, Color("#ffae94"))
	fields.add_child(import_error)
	var actions := HBoxContainer.new()
	fields.add_child(actions)
	_button(actions, "Back", func() -> void: _close_modal(import_window))
	_button(actions, "Import progress", func() -> void: legacy_imported.emit(import_text.text))
	import_button.pressed.connect(func() -> void:
		import_error.text = ""
		_open_modal(import_window)
		import_text.grab_focus()
	)
	grownups_button = _button(stack, "Grown-ups", _grownups_pressed)
	options_button = _button(stack, "Comfort settings", _show_comfort)
	var hint := _label("Ages 5–7   •   Sound on   •   No reading needed", 14, Color("#b9c0d8"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(hint)
	storage_notice = _label("", 14, Color("#ffae94"))
	storage_notice.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	storage_notice.hide()
	stack.add_child(storage_notice)

	caption_card = Panel.new()
	caption_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption_card.add_theme_stylebox_override("panel", _panel(Color("#25263bed"), Color("#e8ba75"), 15))
	add_child(caption_card)
	caption = _label("", 22, Color("#fff8ea"))
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption_card.add_child(caption)
	caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	caption.offset_left = 16
	caption.offset_right = -16
	caption.offset_top = 6
	caption.offset_bottom = -6
	caption_card.hide()
	# The title card is shown before any menu call runs, so it hands focus to
	# Play here; otherwise the very first screen has no reachable button.
	enter_button.call_deferred("grab_focus")


func hold_captions() -> void:
	_captioned_hold = true


func release_captions() -> void:
	_captioned_hold = false


func captions_held() -> bool:
	return _captioned_hold


## 657: true while the caption on the card has not been drawn on any frame yet.
func caption_unseen() -> bool:
	return caption_time > 0.0 and caption_card.visible and not _caption_drawn


func _process(delta: float) -> void:
	var playing := is_instance_valid(explorer) and explorer.active
	aim_pulse = fmod(aim_pulse + delta * 2.4, 1.0) if aiming else 0.0
	hit_flash = maxf(0.0, hit_flash - delta * 4.5)
	if playing or _captioned_hold:
		caption_time = maxf(0, caption_time - delta)
	if playing:
		# The hint's own short life, not a caption's: it is up for a few seconds
		# on the first fall that has room for it, and never again.
		hint_time = maxf(0.0, hint_time - delta)
		if hint_time <= 0.0:
			hint_text = ""
		# 545: hold the last prompt for the window, so stepping to the edge of
		# reach does not take the words away before the child can press again.
		if prompt_hold_left >= 0.0:
			prompt_hold_left = maxf(0.0, prompt_hold_left - delta)
			if prompt_hold_left <= 0.0:
				prompt_hold_left = -1.0
				prompt_text = ""
		tally_bump = maxf(0.0, tally_bump - delta * 3.2)
		tally_flash = maxf(0.0, tally_flash - delta * 2.2)
		streak_timer = maxf(0.0, streak_timer - delta)
		if streak_timer <= 0.0:
			streak_text = ""
		milestone_timer = maxf(0.0, milestone_timer - delta)
		if milestone_timer <= 0.0:
			milestone_text = ""
		if first_done_timer > 0.0:
			first_done_timer = maxf(0.0, first_done_timer - delta)
			if first_done_timer <= 0.0:
				first_done_title = ""
				first_done_sub = ""
		for flight: Dictionary in star_flights:
			flight["age"] = float(flight["age"]) + delta
		for i in range(star_flights.size() - 1, -1, -1):
			var done: Dictionary = star_flights[i]
			if float(done["age"]) >= float(done["dur"]):
				star_flights.remove_at(i)
				_land_star(done)
	if ending_card_open():
		ending_card_left = maxf(0.0, ending_card_left - delta)
		if ending_card_left <= 0.0:
			close_ending_card()
	caption_card.visible = caption_time > 0 and (playing or _captioned_hold) and captions_enabled and not startup_cover()
	if caption_card.visible:
		_caption_drawn = true
	caption.add_theme_font_size_override("font_size", CAPTION_FONT_SIZES[clampi(caption_size, 1, 3) - 1])
	if caption_card.visible:
		_fit_caption_card()
	queue_redraw()


## The card's own size and place in the caption band. `_process` runs it on
## every visible frame; `say()` runs it too, because a line can land after this
## frame's `_process` and must be drawn at its real size on the first frame it
## plays on (piece 247).
## 581: the caption card's bottom margin. The card sits ABOVE the prompt band
## (or the guide's small prompt, or the touch prompt band), so a caption never
## covers the prompt or the click pill and the prompt never hides behind it.
func caption_bottom_margin() -> float:
	if is_instance_valid(explorer) and explorer.touch_mode:
		return 286.0 + BADGE_HEIGHT * 0.5 + CAPTION_GAP
	if guide_active and not guide_prompt.is_empty():
		return GUIDE_PROMPT_TOP_LIFT + 19.0 + CAPTION_GAP
	return PROMPT_BAND_LIFT + BADGE_HEIGHT * 0.5 + CAPTION_GAP


func _fit_caption_card() -> void:
	# Grow the card with the words, not past the viewport. 581: the card sits
	# above the prompt band and grows taller than its minimum when a long line
	# needs the room; the prompt stays on screen underneath it.
	var step := clampi(caption_size, 1, 3) - 1
	var width := minf(CAPTION_WIDTHS[step], maxf(240.0, size.x - 36.0))
	var font_size: int = CAPTION_FONT_SIZES[step]
	var font: Font = caption.get_theme_font("font")
	if font == null:
		font = get_theme_default_font()
	var inner_width := maxf(60.0, width - 32.0)
	var text_height: float = font.get_multiline_string_size(caption.text, HORIZONTAL_ALIGNMENT_LEFT, inner_width, font_size).y
	var min_tall: float = CAPTION_HEIGHTS[step]
	var bottom := caption_bottom_margin()
	var room: float = maxf(min_tall, size.y - bottom - 16.0)
	var tall: float = minf(maxf(min_tall, text_height + 18.0), room)
	caption_card.size = Vector2(width, tall)
	caption_card.position = Vector2((size.x - width) * 0.5, size.y - bottom - caption_card.size.y)


## The handhelds this game targets have a controller permanently attached, so
## "is a pad connected" is the wrong question: prompts must follow the device
## the child actually just used, and switch the instant they switch.
func _input(event: InputEvent) -> void:
	# A player-facing remap capture owns the next key press. Escape cancels,
	# every other key is written to InputMap and to the profile settings.
	if not _capture_action.is_empty() and event is InputEventKey and event.pressed and not event.echo:
		var pressed: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if pressed == KEY_ESCAPE:
			_cancel_key_capture()
		else:
			remap_key(_capture_action, pressed, true)
		_capture_action = ""
		_capture_button = null
		get_viewport().set_input_as_handled()
		return
	# The celebration book pauses the explorer, and the explorer is what normally
	# forwards Escape, so the credits could not be closed with a controller or
	# keyboard at all. Catch cancel here, where it is always heard.
	if celebration_book_open() and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel")):
		close_celebration_book()
		get_viewport().set_input_as_handled()
		return
	if ending_card_open() and (event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept")):
		close_ending_card()
		get_viewport().set_input_as_handled()
		return
	# B is the pad's cancel. It closes the panel it is on, so a child never has
	# to find a Back button to get out of settings.
	# Escape is bound to `pause`, not to `ui_cancel`, on this build: while a card
	# is up it must close the top card like B does, or it leaves the card the
	# child is looking at. With no card up it stays the pause key (piece 253).
	var cancel: bool = event.is_action_pressed("ui_cancel") \
		or (event.is_action_pressed("pause") and modal_open()) \
		or (event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_B)
	if cancel and _close_top_modal():
		get_viewport().set_input_as_handled()
		return
	if event is InputEventJoypadButton:
		pad_active = true
	elif event is InputEventJoypadMotion:
		if absf((event as InputEventJoypadMotion).axis_value) > 0.35:
			pad_active = true
	elif event is InputEventKey or event is InputEventMouseButton or event is InputEventMouseMotion:
		pad_active = false
	elif event is InputEventScreenTouch or event is InputEventScreenDrag:
		# 637: a touch is never the pad, even after a pad press; the explorer's
		# touch_mode then decides between touch and keyboard words.
		pad_active = false
	# This Godot build's GUI never forwards a joypad accept to the focused
	# control, so A answered nothing in every menu. Press the focused button
	# here, on the real event, and mark it handled so no second path repeats it.
	if event is InputEventJoypadButton and event.pressed and event.button_index == JOY_BUTTON_A:
		if _press_focused():
			get_viewport().set_input_as_handled()


## B and the back button close the screen the player is on. The key screen comes
## first and owns its own exit: a row waiting for a key is cancelled by the same
## press (the old key stays, nothing is bound), and the next press closes the
## screen. A pad press is never stored as a key, because a capture only accepts
## InputEventKey.
func _close_top_modal() -> bool:
	if is_instance_valid(key_window) and key_window.visible:
		if not _capture_action.is_empty():
			_cancel_key_capture()
		else:
			_close_keys()
		return true
	# Whatever opened last is what the child is looking at, so that is what
	# closes. The Codex is a play overlay: it closes through its own path, which
	# hands control back only when no card is left under it (piece 253).
	for i in range(open_modals.size() - 1, -1, -1):
		var top: PanelContainer = open_modals[i]
		if is_instance_valid(top) and top.visible:
			_dismiss_panel(top)
			return true
		open_modals.remove_at(i)
	# A card opened before the stack kept it still closes the way it always did.
	for panel in [comfort, options, gate, import_window]:
		if is_instance_valid(panel) and panel.visible:
			_close_modal(panel)
			return true
	return false


## Close one card through the path it owns, so a card on top of another never
## takes the layer under it with it.
func _dismiss_panel(panel: PanelContainer) -> void:
	if panel == codex:
		_close_codex()
	elif is_instance_valid(celebration_book) and panel == celebration_book:
		close_celebration_book()
	elif ending_card_open() and panel == ending_card:
		close_ending_card()
	else:
		_close_modal(panel)
	if not open_modals.is_empty() and is_instance_valid(open_modals.back()):
		_focus_first(open_modals.back())


func _press_focused() -> bool:
	var owner := get_viewport().gui_get_focus_owner()
	if owner == null or not owner.is_visible_in_tree():
		return false
	if owner is CheckButton:
		var check := owner as CheckButton
		check.button_pressed = not check.button_pressed
		return true
	if owner is BaseButton:
		var button := owner as BaseButton
		if button.disabled or button is OptionButton:
			return false
		button.pressed.emit()
		return true
	return false


## The Comfort row follows every view change, not only its own button: the
## child may switch with V, the pad's RB or the touch button while the card is
## open, and the label must already be right when they look at it.
func _on_view_changed(_third_person: bool) -> void:
	if is_instance_valid(view_button):
		view_button.text = "Camera: " + ("Third person" if explorer.third_person else "First person")


## The one-line control legend, in whichever device's words apply right now.
func control_hint() -> String:
	if practice_step >= 0:
		return ["✧", "↑  ←  ↓  →", "↔     Look around"][practice_step]
	if pad_active:
		return "Sticks  Walk / Look  •  A  Hop  •  X  Use  •  B  Tool  •  Y  Listen  •  LB  Codex  •  Start  Pause"
	return "✦  Click     ↻  Q     ♪  R     ▤  C     Ⅱ  Esc"


## Gives a modal keyboard/dpad navigation the moment it opens: without an
## initial focus, a controller can never reach it.
func _focus_first(node: Node) -> void:
	var target := _first_focusable(node)
	if target:
		target.grab_focus()


func _first_focusable(node: Node) -> Control:
	for child in node.get_children():
		var control := child as Control
		if control and control.focus_mode != Control.FOCUS_NONE:
			return control
		var inner := _first_focusable(child)
		if inner:
			return inner
	return null


func show_menu(is_pause: bool) -> void:
	intro_shade.show()
	start_card.show()
	parent_unlocked = false
	for panel in [import_window, options, comfort, gate, codex, celebration_book, key_window]:
		if is_instance_valid(panel):
			panel.hide()
	open_modals.clear()
	# A capture that outlives its screen would swallow the next key press.
	_cancel_key_capture()
	import_button.hide()
	grownups_button.visible = true
	options_button.visible = true
	heading.text = "Take a little break" if is_pause else "Starlight Hollow"
	enter_button.text = "Keep exploring" if is_pause else "Play"
	enter_button.grab_focus()


func codex_open() -> bool:
	return is_instance_valid(codex) and codex.visible


func modal_open() -> bool:
	return import_window.visible or (is_instance_valid(options) and options.visible) \
		or (is_instance_valid(comfort) and comfort.visible) \
		or (is_instance_valid(gate) and gate.visible) \
		or (is_instance_valid(key_window) and key_window.visible) \
		or (is_instance_valid(codex) and codex.visible) or celebration_book_open() \
		or ending_card_open()


func hide_menu() -> void:
	start_card.hide()
	intro_shade.hide()
	parent_unlocked = false
	for panel in [import_window, options, comfort, gate, codex, celebration_book, ending_card, key_window]:
		if is_instance_valid(panel):
			panel.hide()
	open_modals.clear()
	ending_card_left = 0.0
	_cancel_key_capture()


func say(line: String, duration: float) -> void:
	# 281: every spoken line with its wall time, so a clock-driven stall can be put
	# beside it. Off in play; `STARLIGHT_QA_CLOCK=1` turns it on.
	if OS.get_environment("STARLIGHT_QA_CLOCK") == "1":
		print("CLOCK281 say at=%.2f text=%s" % [float(Time.get_ticks_msec()) / 1000.0, line.substr(0, 40)])
	# 261: caption work (text set, card fit, first glyph draws) gets a mark so a
	# stall frame at a new line can be named instead of assumed.
	var mark_started := Time.get_ticks_usec()
	# 637: every caption goes through the device-word helper, like prompts and
	# hints. Keyboard text is unchanged; a pad reads X where a line says
	# "hold E" and a touch screen reads ✦.
	line = _device_words(line)
	# 261 measurement only, default off: an A/B on whether a stall rides on the
	# caption. The line is still spoken; only the words on screen are skipped.
	if OS.get_environment("STARLIGHT_QA_NO_CAPTION") == "1":
		caption.text = ""
		caption_time = 0.0
		_caption_drawn = false
		caption_card.hide()
		queue_redraw()
		return
	# A blank line asks for no words, so it is a clear and not a beat: it starts
	# no timer, shows no card and takes no prompt slot. The only caller is the
	# cold open, which speaks its first real line on the same frame, so no pause
	# is lost (piece 247).
	if line.strip_edges().is_empty():
		caption.text = ""
		caption_time = 0.0
		_caption_drawn = false
		caption_card.hide()
		queue_redraw()
		return
	caption.text = line
	_caption_drawn = false
	caption_time = maxf(2.0, duration + 0.35)
	# The line can land after this frame's `_process`, so show and fit the card
	# here as well: the first frame it is drawn on is the first frame it plays
	# on, at its real size, with the prompt badge already out of its band. The
	# pre-control opening speaks over a black cover with no active explorer, and
	# `_captioned_hold` is how `_process` permits that (176 audit, piece 247).
	var playing := is_instance_valid(explorer) and explorer.active
	if captions_enabled and (playing or _captioned_hold):
		caption_card.visible = true
		_fit_caption_card()
		queue_redraw()
	# 270: the cost of setting and fitting one line, so a trace frame can say
	# whether the caption layout ran on it and what it cost.
	last_say_ms = (Time.get_ticks_usec() - mark_started) / 1000.0
	QaFirstFive.mark("hud.say", mark_started)


## A tap that misses every button advances the line that is up.
func advance_caption() -> void:
	if caption_time > 0.4:
		caption_time = 0.05


## 593 (item 9): true while the launch title (the loading splash on the warm-up
## veil) is still up or fading. The HUD waits instead of painting under it, so
## the task card never ghosts through the fading title.
func startup_cover() -> bool:
	return get_node_or_null("FirstViewWarmupVeil") != null


func _draw() -> void:
	# The warmup runs before the explorer becomes active, so this must sit above
	# the gameplay guard: the whole point is to rasterize HUD glyphs on the
	# covered frame, not on the first story beat.
	if not glyph_warm_text.is_empty():
		var warm_font := get_theme_default_font()
		for warm_size in [16, 17, 19, 20, 26, 34, 40]:
			draw_string(warm_font, Vector2(24, 140 + warm_size), glyph_warm_text, HORIZONTAL_ALIGNMENT_LEFT, -1, warm_size, Color.WHITE)
	if glyph_warm_pickup:
		# 343: every glyph and font size the star flight, tally chip bump and
		# "N in a row!" pill draw: pill 18, chip 22-34, star 28-40.
		var pickup_font := get_theme_default_font()
		var pickup_text := "✦ 0123456789 in a row!"
		draw_string(pickup_font, Vector2(24, 158), pickup_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
		for pickup_size in range(22, 41):
			draw_string(pickup_font, Vector2(24, 170 + pickup_size), pickup_text, HORIZONTAL_ALIGNMENT_LEFT, -1, pickup_size, Color.WHITE)
	if not is_instance_valid(explorer) or not explorer.active:
		return
	if startup_cover():
		return
	if is_instance_valid(start_card) and start_card.visible:
		return
	var center := size * 0.5
	var ink := Color("#25273e")
	var cream := HINT_TEXT
	var reticle := Color("#9df4de") if using_whisk else (Color("#ffd18a") if aiming else cream)
	if using_whisk:
		_badge(Vector2(size.x * 0.5, 38), "Leafwhisk  •  Basket %d" % basket_count, WHISK_CHIP_FONT, Color("#9df4de"))
	# The reticle belongs to the first-person eye.
	if not explorer.third_person:
		draw_circle(center, 8, ink, true, -1, true)
		draw_circle(center, 5.5, reticle, false, 2.2, true)
		if aiming:
			var pulse := 0.5 + 0.5 * sin(aim_pulse * TAU)
			draw_arc(center, 13.0 + pulse * 4.0, 0.0, TAU, 28, Color(reticle, 0.30 + 0.30 * pulse), 1.6, true)
			draw_circle(center, 1.7, reticle, true, -1, true)
		if hit_flash > 0.0:
			var reach := 15.0 + (1.0 - hit_flash) * 6.0
			var hit_color := Color(reticle, hit_flash)
			for direction in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
				draw_line(center + direction * 9.0, center + direction * reach, hit_color, 2.0, true)
	else:
		# 491: a small centre dot in third person. Clear solid dot when a target
		# is under the camera ray and nothing blocks it; dim hollow ring when the
		# line is blocked or nothing is in range. Ink backing keeps it readable
		# on grass, sky and the child's cream body at 1280x720 and on touch.
		var state := third_reticle_state()
		third_reticle_draws += 1
		last_third_reticle_state = state
		# 579: a slightly larger dot and ring (still a dot, not a sight): the walker
		# read the old 3.2 px dot as a speck against grass and the child's cream
		# body. The states and what they mean are unchanged.
		if state == "clear":
			draw_circle(center, 10.0, ink, true, -1, true)
			draw_circle(center, 4.4, reticle, true, -1, true)
			if hit_flash > 0.0:
				var hit_reach := 15.0 + (1.0 - hit_flash) * 6.0
				var hit_color := Color(reticle, hit_flash)
				for direction in [Vector2(1, 0), Vector2(-1, 0), Vector2(0, 1), Vector2(0, -1)]:
					draw_line(center + direction * 9.0, center + direction * hit_reach, hit_color, 2.0, true)
		else:
			draw_circle(center, 10.0, Color(ink, 0.62), true, -1, true)
			draw_circle(center, 6.0, Color(reticle, 0.72), false, 2.4, true)
			draw_circle(center, 1.6, Color(reticle, 0.50), true, -1, true)
	if first_done_timer > 0.0 and not first_done_title.is_empty():
		# 636: the first sign's "you did it". Fades in, holds, fades out; drawn
		# only while its timer runs. All glyphs and sizes are warmed at boot.
		var age := 1.0 - clampf(first_done_timer / 2.6, 0.0, 1.0)
		var appear := clampf(age / 0.07, 0.0, 1.0)
		var done_alpha := clampf(first_done_timer / 0.4, 0.0, 1.0) * appear
		var pop := 0.88 + 0.12 * appear
		var done_center := Vector2(size.x * 0.5, size.y * 0.30)
		var done_font := get_theme_default_font()
		var done_w := maxf(
			done_font.get_string_size(first_done_title, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x,
			done_font.get_string_size(first_done_sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x) + 76.0
		var done_box := Rect2(done_center - Vector2(done_w * 0.5, 46.0) * pop, Vector2(done_w, 92.0) * pop)
		draw_style_box(_panel(Color(0.145, 0.153, 0.243, 0.92 * done_alpha), Color(1.0, 0.85, 0.55, done_alpha), 22), done_box)
		_text(Vector2(done_center.x, done_center.y - 5.0), first_done_title, int(round(40.0 * pop)), Color(1.0, 0.95, 0.80, done_alpha))
		_text(Vector2(done_center.x, done_center.y + 29.0), first_done_sub, 20, Color(1.0, 0.82, 0.62, done_alpha))
	if guide_active:
		_draw_first_guide()
	if not adventure_title.is_empty() and not adventure_hidden:
		var font := get_theme_default_font()
		var status_line := "%s  •  ✦ %d" % ["♥".repeat(berries) + "♡".repeat(5 - berries), sparkles]
		if opening_total > 0:
			status_line += "  •  ☀ %d/%d" % [opening_count, opening_total]
		var width := maxf(font.get_string_size(adventure_title, 0, -1, CARD_TITLE_FONT).x,
				maxf(font.get_string_size(adventure_goal, 0, -1, CARD_GOAL_FONT).x,
				font.get_string_size(status_line, 0, -1, CARD_STATUS_FONT).x)) + 38.0
		draw_style_box(_panel(BADGE_FILL, Color("#726582"), 14), Rect2(Vector2(18, 18), Vector2(width, 104)))
		var middle := 18 + width * 0.5
		_text(Vector2(middle, 40), adventure_title, CARD_TITLE_FONT, cream)
		_text(Vector2(middle, 69), adventure_goal, CARD_GOAL_FONT, cream)
		_text(Vector2(middle, 97), status_line, CARD_STATUS_FONT, Color("#ffd29e"))
	elif complete and not adventure_hidden:
		_badge(Vector2(112, 47), "✓  Shapes", 20, Color("#c8f1a5"))
	# 331: each orb taken sends one star from the orb's place on screen up to this
	# top-right tally. The tally appears on the first landing and bumps and flashes
	# with each one; every third quick take adds a short "N in a row!" line.
	if pickup_tally_visible and pickup_tally > 0:
		var chip_center := Vector2(size.x - 82.0, 52.0)
		var grow := 1.0 + tally_bump * 0.35
		var label := "✦ %d" % pickup_tally
		var chip_font_size := int(round(float(TALLY_FONT) * grow)) + int(round(tally_bump * 4.0))
		var chip_font := get_theme_default_font()
		var chip_w := chip_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, chip_font_size).x
		var box := Rect2(chip_center - Vector2(chip_w * 0.5 + 18.0, 18.0 * grow), Vector2(chip_w + 36.0, 36.0 * grow))
		var rim := Color("#ffd98b").lerp(Color("#fff7d6"), tally_flash)
		var fill := Color("#25273ee8").lerp(Color("#4a3a2ae8"), tally_flash * 0.7)
		draw_style_box(_panel(fill, rim, int(16.0 + tally_bump * 6.0)), box)
		if tally_bump > 0.01:
			var ring_r := 26.0 + (1.0 - tally_bump) * 34.0
			draw_arc(chip_center, ring_r, 0.0, TAU, 28, Color("#ffe7aa", tally_bump * 0.85), 2.5, true)
		if milestone_timer > 0.0:
			# 634: one wider slow ring on each fifth take.
			var m_t := 1.0 - clampf(milestone_timer / 1.2, 0.0, 1.0)
			draw_arc(chip_center, 30.0 + m_t * 52.0, 0.0, TAU, 32, Color("#fff0b8", (1.0 - m_t) * 0.75), 3.0, true)
		_text(chip_center, label, chip_font_size, Color("#ffe7aa").lerp(Color("#ffffff"), tally_flash))
		if milestone_timer > 0.0 and not milestone_text.is_empty():
			var m_font := get_theme_default_font()
			var m_w := m_font.get_string_size(milestone_text, HORIZONTAL_ALIGNMENT_LEFT, -1, STREAK_FONT).x
			var m_alpha := clampf(milestone_timer * 2.5, 0.0, 1.0)
			var m_x := minf(chip_center.x, size.x - m_w * 0.5 - 26.0)
			var m_y := chip_center.y + 48.0 if (streak_timer <= 0.0 or streak_text.is_empty()) else chip_center.y + 84.0
			var m_box_w := m_w + 26.0
			draw_style_box(_panel(Color(0.11, 0.12, 0.20, 0.86 * m_alpha), Color(1.0, 0.88, 0.58, 0.85 * m_alpha), 12), Rect2(m_x - m_box_w * 0.5, m_y - 16.0, m_box_w, 32.0))
			_text(Vector2(m_x, m_y), milestone_text, STREAK_FONT, Color(1.0, 0.95, 0.80, m_alpha))
		if streak_timer > 0.0 and not streak_text.is_empty():
			var s_font := get_theme_default_font()
			var s_w := s_font.get_string_size(streak_text, HORIZONTAL_ALIGNMENT_LEFT, -1, STREAK_FONT).x
			var s_x := minf(chip_center.x, size.x - s_w * 0.5 - 26.0)
			var s_alpha := clampf(streak_timer * 2.5, 0.0, 1.0)
			var badge_w := s_w + 26.0
			draw_style_box(_panel(Color(0.11, 0.12, 0.20, 0.86 * s_alpha), Color(1.0, 0.85, 0.55, 0.85 * s_alpha), 12), Rect2(s_x - badge_w * 0.5, chip_center.y + 32.0, badge_w, 32.0))
			_text(Vector2(s_x, chip_center.y + 48.0), streak_text, STREAK_FONT, Color(1.0, 0.95, 0.80, s_alpha))
	for flight: Dictionary in star_flights:
		var t := clampf(float(flight["age"]) / float(flight["dur"]), 0.0, 1.0)
		var e := t * t * (3.0 - 2.0 * t)
		var from: Vector2 = flight["from"]
		var to: Vector2 = flight["to"]
		var lift := 80.0 + (34.0 if bool(flight["big"]) else 0.0)
		var control := Vector2(lerpf(from.x, to.x, 0.5), minf(from.y, to.y) - lift)
		var p := from.lerp(control, e).lerp(control.lerp(to, e), e)
		var star_size := (34.0 if bool(flight["big"]) else 28.0) + sin(t * PI) * 6.0
		draw_circle(p, star_size * 0.62, Color(1.0, 0.86, 0.46, 0.24 * (1.0 - t * 0.6)))
		var star_fs := int(round(star_size))
		var glyph_font := get_theme_default_font()
		var glyph_w := glyph_font.get_string_size("✦", HORIZONTAL_ALIGNMENT_LEFT, -1, star_fs).x
		var glyph_color := Color("#fff2b4").lerp(Color("#ffffff"), e * 0.55)
		draw_string(glyph_font, p + Vector2(-glyph_w * 0.5, glyph_font.get_ascent(star_fs) * 0.42), "✦", HORIZONTAL_ALIGNMENT_LEFT, -1, star_fs, glyph_color)
	# 581: the prompt stays up while a caption plays. The caption card now sits
	# above the prompt band (`caption_bottom_margin`), so the two never overlap,
	# and a child at the book or the seed still sees the click pill under the
	# words. Piece 231's rule still holds when no caption card is on screen.
	if not hint_text.is_empty():
		# A first-time line takes the band while it is up; the prompt returns when
		# it goes, so a child never reads two prompts at once.
		_badge(Vector2(size.x * 0.5, size.y - (286.0 if explorer.touch_mode else PROMPT_BAND_LIFT)), hint_text, prompt_font_size(), HINT_TEXT)
	elif not prompt_text.is_empty():
		_badge(Vector2(size.x * 0.5, size.y - (286.0 if explorer.touch_mode else PROMPT_BAND_LIFT)), prompt_text, prompt_font_size(), PROMPT_TEXT)
	if explorer.touch_mode:
		var spots := explorer.controls()
		draw_circle(spots.move, 66, Color("#24263d99"), true, -1, true)
		draw_circle(spots.move, 66, cream, false, 2, true)
		draw_circle(Vector2(spots.move) + explorer.thumb * 44, 24, cream, true, -1, true)
		_touch_button(spots.zap, 49, "✦" if not using_whisk else "◎", 40, Color("#ffcc85"))
		_touch_button(spots.tool, 34, "↻", 28, cream)
		_touch_button(spots.jump, 36, "↑", 32, cream)
		_touch_button(spots.puff, 36, "✧", 30, Color("#cfe9ff"))
		_touch_button(spots.crouch, 32, "▼", 24, cream)
		_touch_button(spots.replay, 31, "♪", 30, cream)
		_touch_button(spots.pause, 31, "Ⅱ", 25, cream)
		_touch_button(spots.view, 31, "◉", 25, cream)
		_touch_button(spots.codex, 31, "▤", 25, cream)
	else:
		_badge(Vector2(size.x * 0.5, size.y - CONTROL_BAND_LIFT), _control_hint_text(), control_font_size(), cream)


## 581: the control strip's words (keyboard, pad or the one-time movement
## practice). Shared by the drawing and the rect the legibility guard reads.
func _control_hint_text() -> String:
	var hint := "✦  Click    ✧  F    ↻  Q    ♪  R    ▤  C    Ⅱ  Esc"
	if practice_step >= 0:
		hint = ["✧", "↑  ←  ↓  →", "↔     Look around"][practice_step]
	elif pad_active:
		hint = "Sticks  Walk / Look  •  A  Hop  •  X  Use  •  D↑  Puff  •  B  Tool  •  Y  Listen  •  LB  Codex  •  Start  Pause"
	return hint


## 581: the sizes the HUD draws its prompt and control strip at, so the
## legibility guard reads the same numbers the pixels come from.
func prompt_font_size() -> int:
	return PROMPT_FONT_LARGE if large_ui else PROMPT_FONT


func control_font_size() -> int:
	return CONTROL_FONT_LARGE if large_ui or practice_step >= 0 else CONTROL_FONT


func prompt_badge_rect() -> Rect2:
	var label := hint_text if not hint_text.is_empty() else prompt_text
	return _badge_rect(Vector2(size.x * 0.5, size.y - (286.0 if explorer.touch_mode else PROMPT_BAND_LIFT)), label, prompt_font_size())


func control_badge_rect() -> Rect2:
	return _badge_rect(Vector2(size.x * 0.5, size.y - CONTROL_BAND_LIFT), _control_hint_text(), control_font_size())


## 495: the first-puzzle guide's geometry for one view size. Pure layout so the
## suite guard can measure both 1280x720 (the 1152x648 canvas inside it) and a
## smaller handheld canvas with the same code the HUD draws.
func guide_layout(view: Vector2, dir: Vector2, show_arrow: bool, touch: bool) -> Dictionary:
	var compact := view.x < 1050.0
	var title_size := 22 if compact else 23
	var objective_size := 21 if compact else 22
	var step_size := 19 if compact else 20
	var prompt_size := 20 if compact else 20
	var font := get_theme_default_font()
	var title_text := guide_title.to_upper()
	var card_w := maxf(font.get_string_size(title_text, HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x,
			maxf(font.get_string_size(guide_objective, HORIZONTAL_ALIGNMENT_LEFT, -1, objective_size).x,
			font.get_string_size(guide_step, HORIZONTAL_ALIGNMENT_LEFT, -1, step_size).x)) + 44.0
	card_w = minf(card_w, view.x - 36.0)
	var card_h := 128.0 if not compact else 122.0
	var card := Rect2(Vector2(18.0, 18.0), Vector2(card_w, card_h))
	var prompt_w := minf(font.get_string_size(guide_prompt, HORIZONTAL_ALIGNMENT_LEFT, -1, prompt_size).x + 32.0, view.x - 32.0)
	# On a handheld the bottom centre is crowded by touch controls and the
	# caption band, so the small prompt sits under the card at the top-left;
	# on desktop it sits just above the existing prompt band. Neither can reach
	# the reticle.
	var prompt := Rect2(Vector2(18.0, card.end.y + 10.0), Vector2(prompt_w, 38.0)) if touch \
		else Rect2(Vector2((view.x - prompt_w) * 0.5, view.y - 124.0 - 19.0), Vector2(prompt_w, 38.0))
	var safe_top := card.end.y + 14.0 + 17.0
	var safe_bottom := 250.0 if touch else 132.0
	var safe := Rect2(52.0, safe_top, maxf(20.0, view.x - 104.0), maxf(20.0, view.y - safe_top - safe_bottom))
	var d := dir
	if d.length() < 0.0001:
		d = Vector2(0, 1)
	d = d.normalized()
	# The arrow sits on the screen edge (34 px inset) along the target bearing.
	# If that spot is behind the top-left card or its prompt, nudge it along the
	# same edge to the nearest clear spot; the chevron still points along d.
	var margin := 34.0
	var c := view * 0.5
	var t := minf((c.x - margin) / maxf(absf(d.x), 0.0001), (c.y - margin) / maxf(absf(d.y), 0.0001))
	var pos := c + d * t
	var arrow_rect := Rect2(pos - Vector2(17, 17), Vector2(34, 34))
	if arrow_rect.intersects(card):
		if pos.y <= card.end.y + 17.0:
			pos = Vector2(card.end.x + 20.0, margin)
		else:
			pos = Vector2(margin, card.end.y + 20.0)
		arrow_rect = Rect2(pos - Vector2(17, 17), Vector2(34, 34))
	if touch and arrow_rect.intersects(prompt):
		if prompt.end.y + 20.0 <= view.y - margin:
			pos.y = prompt.end.y + 20.0
		else:
			pos.x = prompt.end.x + 20.0
		arrow_rect = Rect2(pos - Vector2(17, 17), Vector2(34, 34))
	return {
		"compact": compact,
		"card": card, "card_title_y": card.position.y + (28.0 if not compact else 27.0),
		"card_objective_y": card.position.y + (60.0 if not compact else 57.0),
		"card_step_y": card.position.y + (92.0 if not compact else 88.0),
		"title_size": title_size, "objective_size": objective_size, "step_size": step_size,
		"prompt": prompt, "prompt_size": prompt_size,
		"show_arrow": show_arrow, "arrow_pos": pos, "arrow_dir": d,
		"arrow_angle": atan2(d.y, d.x), "arrow_rect": arrow_rect,
		"safe_rect": safe,
	}


func _guide_projection() -> Dictionary:
	var view := Vector2(size)
	var target := guide_target
	var cam: Camera3D = explorer.camera if is_instance_valid(explorer) else null
	if cam == null or not target.is_finite():
		return {"screen": Vector2.ZERO, "dir": Vector2(0, 1), "behind": false, "on_screen": false, "dist": 0.0, "show": false}
	var behind := cam.is_position_behind(target)
	var screen := cam.unproject_position(target)
	var dist := cam.global_position.distance_to(target)
	var local := cam.global_transform.affine_inverse() * target
	var dir := Vector2(local.x, -local.y) if behind else screen - view * 0.5
	if dir.length() < 0.0001:
		dir = Vector2(0, 1)
	dir = dir.normalized()
	var on_screen := not behind and screen.x >= 0.0 and screen.y >= 0.0 and screen.x <= view.x and screen.y <= view.y
	var show := guide_arrow_enabled and (not on_screen or dist > GUIDE_FAR)
	return {"screen": screen, "dir": dir, "behind": behind, "on_screen": on_screen, "dist": dist, "show": show}


func _draw_first_guide() -> void:
	guide_draws += 1
	var view := Vector2(size)
	var proj := _guide_projection()
	var touch := is_instance_valid(explorer) and explorer.touch_mode
	var lay := guide_layout(view, proj.dir, proj.show, touch)
	var ink := Color("#25273e")
	var cream := HINT_TEXT
	var card: Rect2 = lay.card
	guide_card_rect = card
	guide_arrow_target_screen = proj.screen
	guide_target_on_screen = proj.on_screen
	draw_style_box(_panel(BADGE_FILL, Color("#8f7fa6"), 16), card)
	var middle := card.position.x + card.size.x * 0.5
	_text(Vector2(middle, lay.card_title_y), guide_title.to_upper(), lay.title_size, cream)
	_text(Vector2(middle, lay.card_objective_y), guide_objective, lay.objective_size, cream)
	_text(Vector2(middle, lay.card_step_y), guide_step, lay.step_size, Color("#ffd29e"))
	if not guide_prompt.is_empty() and hint_text.is_empty():
		# 581: stays up under a caption too; the caption card sits above it.
		# 636: while the one-time controls line is in the band, the small guide
		# prompt waits, so the child reads one controls line at a time.
		var prompt: Rect2 = lay.prompt
		guide_prompt_rect = prompt
		draw_style_box(_panel(BADGE_FILL, BADGE_RIM, 14), prompt)
		_text(prompt.position + prompt.size * 0.5, guide_prompt, lay.prompt_size, PROMPT_TEXT)
	guide_arrow_visible = lay.show_arrow
	guide_arrow_pos = lay.arrow_pos
	guide_arrow_angle = lay.arrow_angle
	guide_arrow_rect = lay.arrow_rect
	guide_arrow_label_rect = Rect2()
	if lay.show_arrow:
		var pos: Vector2 = lay.arrow_pos
		var d: Vector2 = lay.arrow_dir
		var perp := Vector2(-d.y, d.x)
		draw_circle(pos, 16.0, Color("#25273ee6"), true, -1, true)
		draw_circle(pos, 16.0, Color("#ffd98b"), false, 2.0, true)
		draw_colored_polygon(PackedVector2Array([
			pos + d * 10.0, pos - d * 5.0 + perp * 7.0, pos - d * 1.0, pos - d * 5.0 - perp * 7.0,
		]), Color("#fff2cc"))
		# 599: the arrow stays on desktop, so it carries its own word: a small
		# pill just inside the edge that says what the circular chip is for.
		var label_font := get_theme_default_font()
		var label_size := 14
		var text_w := label_font.get_string_size(guide_arrow_label, HORIZONTAL_ALIGNMENT_LEFT, -1, label_size).x
		var pill_size := Vector2(text_w + 16.0, 22.0)
		var center := pos - d * 46.0
		center.x = clampf(center.x, pill_size.x * 0.5 + 6.0, view.x - pill_size.x * 0.5 - 6.0)
		center.y = clampf(center.y, pill_size.y * 0.5 + 6.0, view.y - pill_size.y * 0.5 - 6.0)
		guide_arrow_label_rect = Rect2(center - pill_size * 0.5, pill_size)
		draw_style_box(_panel(BADGE_FILL, Color("#8f7fa6"), 10), guide_arrow_label_rect)
		_text(center, guide_arrow_label, label_size, Color("#fff2cc"))


## 495: set the first-puzzle guide's words and target in one call.
func set_first_guide(active: bool, title: String, objective: String, step: String, prompt: String, target: Vector3, arrow: bool) -> void:
	guide_active = active
	guide_title = title
	guide_objective = objective
	guide_step = step
	guide_prompt = _device_words(prompt)
	guide_target = target
	guide_arrow_enabled = arrow
	queue_redraw()


func _touch_button(at: Vector2, radius: float, icon: String, font_size: int, color: Color) -> void:
	draw_circle(at, radius, BADGE_FILL, true, -1, true)
	draw_circle(at, radius, color, false, 2.4, true)
	_text(at, icon, font_size, color)


func _badge_rect(at: Vector2, label: String, font_size: int) -> Rect2:
	var width := get_theme_default_font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + BADGE_PAD_X
	return Rect2(at - Vector2(width * 0.5, BADGE_HEIGHT * 0.5), Vector2(width, BADGE_HEIGHT))


func _badge(at: Vector2, label: String, font_size: int, color: Color) -> void:
	draw_style_box(_panel(BADGE_FILL, BADGE_RIM, 14), _badge_rect(at, label, font_size))
	_text(at, label, font_size, color)


func _text(at: Vector2, label: String, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var pos := at + Vector2(-width * 0.5, font.get_ascent(font_size) * 0.48)
	# 581: a dark outline keeps every drawn label readable on a bright meadow or
	# a pink Peaks sky, with the same warm text colour as before.
	draw_string_outline(font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, TEXT_OUTLINE_SIZE, TEXT_OUTLINE)
	draw_string(font, pos, label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func _panel(fill: Color, rim: Color, radius := 23) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = rim
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 13
	style.content_margin_bottom = 13
	return style


func _label(value: String, font_size: int, color: Color) -> Label:
	var result := Label.new()
	result.text = value
	result.add_theme_font_size_override("font_size", font_size)
	result.add_theme_color_override("font_color", color)
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


func warm_glyphs(text: String) -> void:
	glyph_warm_text = text
	queue_redraw()


func warm_pickup_glyphs() -> void:
	glyph_warm_pickup = true
	queue_redraw()


func clear_warm_pickup_glyphs() -> void:
	glyph_warm_pickup = false
	queue_redraw()


func set_adventure(area: String, goal: String, starberries: int, collected_sparkles: int) -> void:
	adventure_title = area
	adventure_goal = goal
	berries = starberries
	sparkles = collected_sparkles
	title.text = area.to_upper()


func set_opening(found: int, total: int) -> void:
	opening_count = found
	opening_total = total


## 331: reset the opening-arc star tally when the zone changes. A flight already
## in the air belongs to the zone that sent it; the zone leaving drops it.
func sync_pickup_tally(zone_id: String, count: int) -> void:
	if zone_id == pickup_zone:
		return
	pickup_zone = zone_id
	pickup_tally = maxi(0, count)
	pickup_tally_visible = zone_id in ["meadow", "grove", "words"]
	star_flights.clear()
	tally_bump = 0.0
	tally_flash = 0.0
	streak_text = ""
	streak_timer = 0.0
	milestone_text = ""
	milestone_timer = 0.0
	queue_redraw()


## 331: one orb was taken. Start a star at the orb's screen position and arc it
## to the top-right tally. The tally itself only goes up when the star lands, so
## the bump is seen at the same moment as the number.
func prize_flight(world_pos: Vector3, big: bool, streak: int, total: int) -> void:
	if not is_instance_valid(explorer) or not is_instance_valid(explorer.camera):
		return
	var start := Vector2(size.x * 0.5, size.y * 0.62)
	if not explorer.camera.is_position_behind(world_pos):
		start = explorer.camera.unproject_position(world_pos)
	start.x = clampf(start.x, 28.0, size.x - 28.0)
	start.y = clampf(start.y, 28.0, size.y - 28.0)
	var target := Vector2(size.x - 78.0, 50.0)
	if star_flights.size() >= 8:
		star_flights.pop_front()
	# 634: the chip hears the take at once (a small bump and flash on the take
	# frame); the number still goes up when the star lands, and the flight is
	# shorter (0.56 -> 0.42 s, big 0.68 -> 0.52 s) so the change reads quickly.
	# A fast double take only raises the same capped pulse, never stacks rings.
	tally_bump = maxf(tally_bump, 0.35)
	tally_flash = maxf(tally_flash, 0.45)
	star_flights.append({
		"from": start, "to": target, "age": 0.0,
		"dur": 0.42 if not big else 0.52,
		"big": big, "streak": streak, "total": total,
	})
	star_flights_started += 1
	queue_redraw()


## 636: one clear "you did it" banner for the first sign a save completes.
func first_done(title: String, sub: String) -> void:
	first_done_title = title
	first_done_sub = sub
	first_done_timer = 2.6
	queue_redraw()


## 634: every fifth pickup of a visit. One pulse of the top-right chip, one
## short star line under it. `total` pulses, never more, for a burst of takes.
func pickup_milestone(total: int) -> void:
	if not pickup_tally_visible:
		return
	milestone_text = "\u2726 %d!" % total
	milestone_timer = 1.2
	milestone_pulses += 1
	tally_bump = 1.0
	tally_flash = 1.0
	queue_redraw()


func _land_star(flight: Dictionary) -> void:
	pickup_tally += 1
	tally_bump = 1.0
	tally_flash = 1.0
	tally_bumps += 1
	star_flights_landed += 1
	var streak := int(flight.get("streak", 1))
	if streak >= 3 and streak % 3 == 0:
		streak_text = "%d in a row!" % streak
		streak_timer = 1.15


## The world writes its prompts with keyboard words. A pad shows its own.
## 545: `hold` is for the world's own prompt update (`meadow._update_prompt`):
## when it comes back empty the last prompt stays up for the press window, so a
## child at the edge of reach can still press again. A plain `set_prompt("")`
## (probes, clean-up) still clears at once.
func set_prompt(value: String, hold := false) -> void:
	var text := _device_words(value)
	if not text.is_empty():
		prompt_text = text
		prompt_hold_left = -1.0
		return
	if hold and not prompt_text.is_empty():
		# 545: the prompt is clearing; keep it up for the press window (the
		# hold ticks down in `_process` and then clears the text).
		if prompt_hold_left < 0.0:
			prompt_hold_left = Explorer.ZAP_TOLERANCE
		return
	prompt_text = ""
	prompt_hold_left = -1.0


## One short teaching line in the prompt's band, for the first fall with room to
## glide. The words are picked by the caller; a pad sees the pad's own button.
func show_hint(value: String, seconds := 6.0) -> void:
	hint_text = _device_words(value)
	hint_time = seconds
	queue_redraw()


func clear_hint() -> void:
	hint_text = ""
	hint_time = 0.0


## 491: what the third-person reticle is showing right now. `clear` is a target
## under the camera centre with no blocker; `blocked` is scenery stopping the
## camera ray before the child's look point; `empty` is no target in range;
## `hidden` when it is not drawn (not playing, first person, or a title card).
func third_reticle_state() -> String:
	if not is_instance_valid(explorer) or not explorer.active or not explorer.third_person:
		return "hidden"
	if is_instance_valid(start_card) and start_card.visible:
		return "hidden"
	if explorer.aim_blocked:
		return "blocked"
	var locked: bool = is_instance_valid(explorer.current_target)
	if locked:
		return "clear"
	return "empty"


func _device_words(value: String) -> String:
	if pad_active:
		return value.replace("Q  ", "B  ").replace("Q:", "B:").replace("Press Q", "Press B").replace("✦  ", "X  ").replace("✧  ", "D↑  ").replace("↑  ", "A  ").replace("↻  ", "B  ").replace("Click", "X").replace("Shift  ", "D↓  ").replace("WASD", "Left stick").replace("Mouse", "Right stick").replace("Space", "A").replace("hold E", "hold X")
	if is_instance_valid(explorer) and explorer.touch_mode:
		return value.replace("Q  ", "↻  ").replace("Q:", "↻:").replace("Press Q", "Press ↻").replace("Shift  ", "▼  ").replace("WASD", "Left pad").replace("Mouse", "Drag").replace("Space", "↑").replace("Click", "✦").replace("hold E", "hold ✦")
	return value


func set_quality(value: String) -> void:
	quality = VideoQuality.normalize(value)
	VideoQuality.apply(quality, get_tree(), explorer.camera)
	if is_instance_valid(quality_button):
		quality_button.text = "Video quality: " + VideoQuality.label(quality)
	_store_video("quality", quality)


func _cycle_quality() -> void:
	var at := VideoQuality.LEVELS.find(quality)
	set_quality(VideoQuality.LEVELS[(at + 1) % VideoQuality.LEVELS.size()])


func _toggle_fullscreen() -> void:
	var on := not VideoQuality.is_fullscreen()
	VideoQuality.set_fullscreen(on)
	if is_instance_valid(fullscreen_button):
		fullscreen_button.text = "Fullscreen: " + ("On" if on else "Off")
	_store_video("fullscreen", on)


func _store_video(key: String, value: Variant) -> void:
	settings.set_value("video", key, value)
	_save_settings()



func set_tool(whisk: bool, bundles: Dictionary) -> void:
	using_whisk = whisk
	basket_count = int(bundles.petal) + int(bundles.dust) + int(bundles.mote)


func show_import_error() -> void:
	import_error.text = "That code could not be read. Copy the whole SH1 code."
	_open_modal(import_window)


func show_storage_error(message: String) -> void:
	storage_notice.text = message
	storage_notice.show()


## 594 (item 11): the default look sensitivity for a new profile. 578 measured
## about 0.12 deg/px, so a half turn needed a full desk sweep; 2.0 doubles it,
## and the comfort slider now reaches 3.0 for a child who wants more.
const DEFAULT_SENSITIVITY := 2.0
const SENSITIVITY_MAX := 3.0


func bind_settings(player: Explorer, checkpoint: AdventureSave, voice: AudioStreamPlayer) -> void:


	explorer = player
	if not explorer.view_changed.is_connected(_on_view_changed):
		explorer.view_changed.connect(_on_view_changed)
	save = checkpoint
	voice_player = voice
	var settings_path := StoragePaths.settings_path(save.profile)
	StoragePaths.ensure_parent(settings_path)
	settings.load(settings_path)
	captions_enabled = settings.get_value("comfort", "captions", true)
	large_ui = settings.get_value("comfort", "large", false)
	caption_size = clampi(int(settings.get_value("comfort", "caption_size", 2 if large_ui else 1)), 1, 3)
	explorer.aim_assist = settings.get_value("comfort", "aim", true)
	explorer.reduced_motion = settings.get_value("comfort", "motion", false)
	explorer.sensitivity = settings.get_value("comfort", "sensitivity", DEFAULT_SENSITIVITY)
	voice_player.volume_db = linear_to_db(maxf(settings.get_value("comfort", "voice", 1.0), 0.0001))
	effects_volume = settings.get_value("comfort", "effects", 0.7)
	quality = VideoQuality.normalize(settings.get_value("video", "quality", "low"))
	VideoQuality.apply(quality, get_tree(), explorer.camera)
	VideoQuality.set_fullscreen(bool(settings.get_value("video", "fullscreen", false)))
	_start_window.call_deferred()
	# Capture the project defaults once, before any saved remap. A later
	# profile/bind reload must not treat an already-remapped key as the default,
	# otherwise Reset to defaults would preserve the remap it is meant to undo.
	if default_keys.is_empty():
		for spec: Dictionary in KEY_ACTIONS:
			default_keys[str(spec.action)] = key_for_action(str(spec.action))
	for spec: Dictionary in KEY_ACTIONS:
		var action := str(spec.action)
		if settings.has_section_key("keys", action):
			remap_key(action, int(settings.get_value("keys", action)), false)


## 259: open the game in the window it is played in — the display's usable area,
## capped to the display — so the child does not start in the 1280x720 window the
## entry sweep is slowest in. Skipped when a runner asked for a size on the
## command line (a QA route passes `--resolution`, and its sizes are the point of
## that run) and when the child chose fullscreen. A refused or clamped request
## leaves the window where it was, which is the old 1280x720 start.
func _start_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var args: Array = OS.get_cmdline_args()
	args.append_array(OS.get_cmdline_user_args())
	# A QA runner owns its window: every runner sets this marker, and every route
	# or capture run passes its own size.
	if OS.get_environment("STARLIGHT_QA_GRABBER") != "":
		print("START_WINDOW skipped=qa window=%dx%d vsync=%d" % [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y, DisplayServer.window_get_vsync_mode()])
		return
	for arg in args:
		var text := str(arg)
		if text.begins_with("--resolution") or text.begins_with("--position") or text.begins_with("--fullscreen"):
			print("START_WINDOW skipped=cmdline arg=%s window=%dx%d" % [text, DisplayServer.window_get_size().x, DisplayServer.window_get_size().y])
			return
	if VideoQuality.is_fullscreen():
		print("START_WINDOW skipped=fullscreen window=%dx%d" % [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y])
		return
	var result := {}
	var before := DisplayServer.window_get_size()
	# A runner that asked for a size on the command line owns the window; the
	# engine consumes `--resolution` before scripts see the arguments, so the
	# size itself is the signal. The project's own start is 1280x720.
	var project_start := Vector2i(
		int(ProjectSettings.get_setting("display/window/size/window_width_override", 1152)),
		int(ProjectSettings.get_setting("display/window/size/window_height_override", 648)))
	if before != project_start:
		print("START_WINDOW skipped=runner sized it window=%dx%d project=%s" % [before.x, before.y, str(project_start)])
		return
	# The first size request after boot is sometimes swallowed, and a window
	# manager may clamp one: ask again, then report what the window really is.
	for attempt in 3:
		result = VideoQuality.start_window()
		if bool(result.get("ok", false)):
			break
		await get_tree().process_frame
	var got: Vector2i = result.get("got", DisplayServer.window_get_size())
	# 261: a clamped request shows what the desktop gave back before the old
	# window was restored, so a clamp is visible in the log instead of silent.
	var clamped := " clamped=%s" % str(result["clamped"]) if result.has("clamped") else ""
	print("START_WINDOW before=%dx%d ask=%s got=%dx%d ok=%s screen=%s usable=%s mode=%s vsync=%d%s" % [
		before.x, before.y, str(result.get("ask", Vector2i.ZERO)), got.x, got.y,
		str(result.get("ok", false)), str(result.get("screen", Vector2i.ZERO)),
		str(result.get("usable", Vector2i.ZERO)), str(DisplayServer.window_get_mode()),
		DisplayServer.window_get_vsync_mode(), clamped])


func _grownups_pressed() -> void:
	if parent_unlocked:
		_show_settings()
	else:
		_open_gate()


func _open_gate() -> void:
	if not is_instance_valid(gate):
		gate = _modal()
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 10)
		gate.add_child(list)
		list.add_child(_label("Grown-ups only", 27, Color("#fff2d2")))
		list.add_child(_label("Solve this to open learning and save tools.", 17, Color.WHITE))
		gate_expression = _label("", 30, Color("#ffe1a5"))
		gate_expression.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		list.add_child(gate_expression)
		gate_entry = LineEdit.new()
		gate_entry.custom_minimum_size = Vector2(330, 44)
		gate_entry.alignment = HORIZONTAL_ALIGNMENT_CENTER
		gate_entry.placeholder_text = "Type the answer"
		gate_entry.add_theme_font_size_override("font_size", 24)
		# 197: a LineEdit keeps the d-pad for its own caret, so a grown-up holding
		# only a pad could never leave it and reach the keypad. The keypad is the
		# pad's way to type, so it takes the focus and the entry never holds it.
		gate_entry.focus_mode = Control.FOCUS_NONE
		gate_entry.text_submitted.connect(func(_text: String) -> void: _check_gate())
		list.add_child(gate_entry)
		var keypad := GridContainer.new()
		keypad.columns = 3
		keypad.add_theme_constant_override("h_separation", 8)
		keypad.add_theme_constant_override("v_separation", 6)
		list.add_child(keypad)
		for digit in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "⌫", "0", "Clear"]:
			var key := _button(keypad, digit, func() -> void: _gate_key(digit))
			key.custom_minimum_size = Vector2(72, 40)
			key.add_theme_font_size_override("font_size", 20)
		gate_error = _label("", 16, Color("#ffae94"))
		list.add_child(gate_error)
		var actions := HBoxContainer.new()
		list.add_child(actions)
		_button(actions, "Check", _check_gate)
		_button(actions, "New problem", _new_gate)
		_button(actions, "Cancel", func() -> void: _close_modal(gate))
	_new_gate()
	_open_modal(gate)
	_focus_first(gate)


func _new_gate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var answer := 0
	var expression := ""
	match rng.randi_range(0, 3):
		0:
			var a := rng.randi_range(4, 12)
			var b := rng.randi_range(4, 12)
			var d := rng.randi_range(2, 9)
			var q := rng.randi_range(2, 9)
			answer = a * b + q
			expression = "(%d × %d) + %d ÷ %d" % [a, b, d * q, d]
		1:
			var a := rng.randi_range(3, 9)
			var b := rng.randi_range(3, 9)
			var c := rng.randi_range(2, 8)
			var d := rng.randi_range(1, 20)
			answer = (a + b) * c - d
			expression = "(%d + %d) × %d − %d" % [a, b, c, d]
		2:
			var a := rng.randi_range(3, 9)
			var b := rng.randi_range(2, 8)
			var c := rng.randi_range(2, 8)
			var d := rng.randi_range(1, 20)
			answer = a * (b + c) - d
			expression = "%d × (%d + %d) − %d" % [a, b, c, d]
		_:
			var a := rng.randi_range(3, 9)
			var b := rng.randi_range(2, 8)
			var c := rng.randi_range(2, 9)
			answer = a * a + b * c
			expression = "%d² + (%d × %d)" % [a, b, c]
	gate_answer = answer
	gate_expression.text = expression + " = ?"
	gate_error.text = ""
	gate_entry.text = ""
	_focus_first(gate)


func _gate_key(value: String) -> void:
	if value == "⌫":
		gate_entry.text = gate_entry.text.substr(0, maxi(0, gate_entry.text.length() - 1))
	elif value == "Clear":
		gate_entry.text = ""
	else:
		gate_entry.text += value
	gate_entry.caret_column = gate_entry.text.length()
	# 197: the keypad keeps the focus — the entry never takes it (see _open_gate).


func _check_gate() -> void:
	var typed := gate_entry.text.strip_edges()
	if not typed.is_valid_int():
		gate_error.text = "Please type a whole number."
		return
	if int(typed) == gate_answer:
		parent_unlocked = true
		_close_modal(gate)
		_show_settings()
	else:
		gate_error.text = "Not quite. Try again, or choose a new problem."
		gate_entry.text = ""
		_focus_first(gate)


func _show_comfort() -> void:
	if not is_instance_valid(comfort):
		comfort = _modal()
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 8)
		comfort.add_child(list)
		list.add_child(_label("Comfort settings", 27, Color("#fff2d2")))
		_toggle(list, "Captions", captions_enabled, func(value: bool) -> void: captions_enabled = value, "captions")
		_toggle(list, "Large captions and controls", large_ui, func(value: bool) -> void: large_ui = value, "large")
		caption_size_button = Button.new()
		caption_size_button.custom_minimum_size = Vector2(0, 40)
		caption_size_button.text = _caption_size_label()
		caption_size_button.pressed.connect(_cycle_caption_size)
		list.add_child(caption_size_button)
		_toggle(list, "Reduced camera motion", explorer.reduced_motion, func(value: bool) -> void: explorer.reduced_motion = value, "motion")
		_toggle(list, "Gentle aim assistance", explorer.aim_assist, func(value: bool) -> void: explorer.aim_assist = value, "aim")
		_slider(list, "Look sensitivity", 0.25, SENSITIVITY_MAX, explorer.sensitivity, func(v: float) -> void: explorer.sensitivity = v, "sensitivity")
		_slider(list, "Dialogue", 0.0, 1.0, settings.get_value("comfort", "voice", 1.0), func(v: float) -> void: voice_player.volume_db = linear_to_db(maxf(v, 0.0001)), "voice")
		_slider(list, "Music and effects", 0.0, 1.0, effects_volume, func(v: float) -> void:
			effects_volume = v
			if effects_changed.is_valid():
				effects_changed.call(v)
		, "effects")
		quality_button = _button(list, "Video quality: " + VideoQuality.label(quality), _cycle_quality)
		fullscreen_button = _button(list, "Fullscreen: " + ("On" if VideoQuality.is_fullscreen() else "Off"), _toggle_fullscreen)
		view_button = _button(list, "Camera: " + ("Third person" if explorer.third_person else "First person"), func() -> void:
			explorer.toggle_view())
		_button(list, "Change keyboard keys", _show_keys)
		_button(list, "Back", func() -> void: _close_modal(comfort))
	_open_modal(comfort)
	_focus_first(comfort)



func _caption_size_label() -> String:
	return "Caption size: %s" % ["Normal", "Large", "Largest"][clampi(caption_size, 1, 3) - 1]


func set_caption_size(value: int, store := true) -> void:
	caption_size = clampi(value, 1, 3)
	if is_instance_valid(caption_size_button):
		caption_size_button.text = _caption_size_label()
	if store:
		_store_setting("caption_size", caption_size)


func _cycle_caption_size() -> void:
	set_caption_size(caption_size + 1 if caption_size < 3 else 1)


func _show_keys() -> void:
	_key_return = get_viewport().gui_get_focus_owner()
	if is_instance_valid(comfort):
		comfort.hide()
	if not is_instance_valid(key_window):
		key_window = _modal()
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 8)
		key_window.add_child(list)
		list.add_child(_label("Keyboard keys", 27, Color("#fff2d2")))
		var note := _label("Choose a key, then press a new one. Escape or B cancels, B again goes back.", 16, Color("#f5d59f"))
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		list.add_child(note)
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(520, 330)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		list.add_child(scroll)
		var rows := VBoxContainer.new()
		rows.add_theme_constant_override("separation", 5)
		rows.custom_minimum_size.x = 490
		scroll.add_child(rows)
		for spec: Dictionary in KEY_ACTIONS:
			var action := str(spec.action)
			var row := HBoxContainer.new()
			rows.add_child(row)
			var name := _label(str(spec.label), 17, Color.WHITE)
			name.custom_minimum_size.x = 245
			row.add_child(name)
			var button := Button.new()
			button.custom_minimum_size = Vector2(160, 32)
			button.pressed.connect(_begin_key_capture.bind(action, button))
			row.add_child(button)
			key_buttons[action] = button
		_refresh_key_buttons()
		_button(list, "Reset to defaults", _reset_keys)
		_button(list, "Back", _close_keys)
	_open_modal(key_window)
	var panel_size := Vector2(minf(600.0, maxf(380.0, size.x - 60.0)), minf(620.0, maxf(420.0, size.y - 60.0)))
	_focus_first(key_window)
	# Focus-scrolling inside the key list can ask the panel to grow; set the
	# final size after focus and let the deferred center use it.
	key_window.set_deferred("size", panel_size)
	_center_modal.call_deferred(key_window)


func _close_keys() -> void:
	_close_modal(key_window)
	if is_instance_valid(comfort):
		_open_modal(comfort)
		# Back where the player left from: the row that opened this screen.
		var back := _key_return
		_key_return = null
		if is_instance_valid(back) and back.is_visible_in_tree() and back.focus_mode != Control.FOCUS_NONE:
			back.grab_focus()
		else:
			_focus_first(comfort)
	else:
		start_card.hide()


func _begin_key_capture(action: String, button: Button) -> void:
	_capture_action = action
	_capture_button = button
	button.text = "Press a key…"


func _cancel_key_capture() -> void:
	if is_instance_valid(_capture_button):
		_capture_button.text = _key_label(key_for_action(_capture_action))
	_capture_action = ""
	_capture_button = null


func key_for_action(action: String) -> int:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			var code := (event as InputEventKey).physical_keycode
			if code == 0:
				code = (event as InputEventKey).keycode
			if code != 0:
				return code
	return 0


func _key_label(code: int) -> String:
	if code == 0:
		return "Unset"
	return OS.get_keycode_string(code)


func remap_key(action: String, keycode: int, store := true) -> void:
	if not InputMap.has_action(action) or keycode == 0:
		return
	for event in InputMap.action_get_events(action):
		if event is InputEventKey:
			InputMap.action_erase_event(action, event)
	var key := InputEventKey.new()
	key.physical_keycode = keycode
	InputMap.action_add_event(action, key)
	if store and is_instance_valid(save):
		settings.set_value("keys", action, keycode)
		_save_settings()
	_refresh_key_buttons()


func _refresh_key_buttons() -> void:
	for spec: Dictionary in KEY_ACTIONS:
		var action := str(spec.action)
		var button: Button = key_buttons.get(action)
		if is_instance_valid(button):
			button.text = _key_label(key_for_action(action))


func _reset_keys() -> void:
	for spec: Dictionary in KEY_ACTIONS:
		var action := str(spec.action)
		if default_keys.has(action):
			remap_key(action, int(default_keys[action]), false)
			settings.set_value("keys", action, int(default_keys[action]))
	_save_settings()
	_refresh_key_buttons()


func reset_keys() -> void:
	_reset_keys()


func _save_settings() -> void:
	if not is_instance_valid(save):
		return
	var settings_path := StoragePaths.settings_path(save.profile)
	StoragePaths.ensure_parent(settings_path)
	settings.save(settings_path)


## The four values the grown-up corner offers. The ids are the save's own
## `difficulty` strings, so nothing about the value or its behaviour changes.
const DIFFICULTY_MODES := ["auto", "gentle", "normal", "stretch"]
var difficulty_buttons := {}


func _choose_difficulty(mode: String) -> void:
	save.difficulty = mode
	save.write()
	_refresh_difficulty_rows()


func _refresh_difficulty_rows() -> void:
	for mode: String in difficulty_buttons:
		var row: Button = difficulty_buttons[mode]
		if is_instance_valid(row):
			var chosen: bool = save.difficulty == mode
			row.text = ("✓  " if chosen else "     ") + mode.capitalize()


func _show_settings() -> void:
	if not is_instance_valid(options):
		options = _modal()
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 8)
		options.add_child(list)
		list.add_child(_label("Grown-up corner", 27, Color("#fff2d2")))
		list.add_child(_label("Learning report and puzzle help", 17, Color("#f5d59f")))
		list.add_child(_label("Puzzle help", 17, Color.WHITE))
		# 197: an OptionButton opens a mouse popup that a pad cannot reach — the
		# HUD's own A handler refuses it, and a controller cannot step a popup. The
		# four values are rows now: the d-pad walks them, A chooses, a thumb taps,
		# and all four are readable at once.
		var choices := VBoxContainer.new()
		choices.add_theme_constant_override("separation", 4)
		list.add_child(choices)
		for mode: String in DIFFICULTY_MODES:
			var picked: String = mode
			var row := _button(choices, "", func() -> void: _choose_difficulty(picked))
			row.custom_minimum_size.y = 34
			row.alignment = HORIZONTAL_ALIGNMENT_LEFT
			difficulty_buttons[mode] = row
		_refresh_difficulty_rows()
		report = _label("", 16, Color("#f5d59f"))
		list.add_child(report)
		_button(list, "Import beta progress", func() -> void:
			options.hide()
			import_error.text = ""
			_open_modal(import_window)
			import_text.grab_focus()
		)
		_button(list, "Back", func() -> void: _close_modal(options))
	var rows: Array[String] = []
	for subject: String in save.SUBJECTS:
		var entry: Dictionary = save.learning[subject]
		rows.append("%s   %d solved  •  %d first try" % [subject.capitalize(), entry.attempts, entry.firstTry])
	report.text = "\n".join(rows)
	_open_modal(options)
	_focus_first(options)


func toggle_codex() -> void:
	if not is_instance_valid(codex):
		codex = _modal()
		var list := VBoxContainer.new()
		list.add_theme_constant_override("separation", 8)
		codex.add_child(list)
		codex_title = _label("Explorer's Codex", 27, Color("#fff2d2"))
		list.add_child(codex_title)
		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2(560, 360)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		list.add_child(scroll)
		codex_content = VBoxContainer.new()
		codex_content.add_theme_constant_override("separation", 7)
		codex_content.custom_minimum_size.x = 530
		scroll.add_child(codex_content)
		var nav := HBoxContainer.new()
		nav.add_theme_constant_override("separation", 8)
		list.add_child(nav)
		codex_prev = _button(nav, "◀", func() -> void: _turn_codex(-1))
		codex_next = _button(nav, "▶", func() -> void: _turn_codex(1))
		_button(nav, "Close", _close_codex)
	if codex.visible:
		_close_codex()
		return
	if modal_open():
		return
	codex_was_active = is_instance_valid(explorer) and explorer.active
	codex_page = 0
	codex_device = active_device()
	_render_codex()
	_open_modal(codex)
	_focus_first(codex)
	if is_instance_valid(explorer):
		explorer.set_active(false)


func _turn_codex(step: int) -> void:
	codex_page = clampi(codex_page + step, 0, 2)
	_render_codex()


func _render_codex() -> void:
	for child in codex_content.get_children():
		child.free()
	codex_title.text = ["Explorer's Codex — island trail", "Explorer's Codex — treasures", "Explorer's Codex — how to play"][codex_page]
	codex_prev.disabled = codex_page == 0
	codex_next.disabled = codex_page == 2
	if codex_page == 0:
		_render_islands()
	elif codex_page == 1:
		_render_treasures()
	else:
		_render_how_to()


func _render_islands() -> void:
	var count := save.stars.size()
	var row := _label("★".repeat(count) + "☆".repeat(maxi(0, save.content.star_order.size() - count)), 38, Color("#ffd27a"))
	row.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	codex_content.add_child(row)
	codex_content.add_child(_label("%d of %d Starberries found" % [count, save.content.star_order.size()], 17, Color("#fff8ea")))
	for zone_id: String in save.content.star_order:
		var zone: Dictionary = save.content.zones[zone_id]
		var solved_count := 0
		for lesson: Dictionary in zone.stations:
			if save.solved.has(lesson.id):
				solved_count += 1
		var mark := "★" if save.stars.has(zone_id) else ("▶" if save.island_unlocked(zone_id) else "✧")
		var state := "open" if save.island_unlocked(zone_id) else "asleep"
		codex_content.add_child(_label("%s  %s   %d / %d signs   %s" % [mark, zone.name, solved_count, zone.stations.size(), state], 18, Color("#fff8ea")))
	codex_content.add_child(_label("Finish the meadow signs to wake the first island.", 16, Color("#f5d59f")))


func _render_treasures() -> void:
	# One owner for the two totals: every authored secret is a treasure, while
	# the thirteen shelf keepsakes are only the ones the Moonwell unlocks.
	var ledger: Dictionary = save.treasure_totals()
	var found := int(ledger.get("found", 0))
	var total := int(ledger.get("total", 0))
	codex_content.add_child(_label("Treasures   %d / %d" % [found, total], 22, Color("#ffd27a")))
	codex_content.add_child(_label("Shelf keepsakes   %d / %d" % [int(ledger.get("shelf", 0)), int(ledger.get("shelf_total", 0))], 19, Color("#fff8ea")))
	codex_content.add_child(_label("Story pages   %d" % (save.pages.size() + save.story_pages.size()), 19, Color("#fff8ea")))
	if save.story_pages.has(AdventureSave.STORY_PAGE_GROVE_MOSSY) or save.story_pages.has(AdventureSave.STORY_PAGE_GROVE_STARRY):
		var ending := "The Sleepy Ending" if save.story_pages.has(AdventureSave.STORY_PAGE_GROVE_MOSSY) else "The Daring Ending"
		codex_content.add_child(_label("Page Puff's ending   " + ending, 17, Color("#ffd9a1")))
	codex_content.add_child(_label("Sparkles   %d" % save.sparkles(), 19, Color("#fff8ea")))
	codex_content.add_child(_label("Wishes   %d" % save.wishes, 19, Color("#fff8ea")))
	if total > found:
		codex_content.add_child(_label("%d still hidden. Some treasures only appear at a certain hour." % (total - found), 16, Color("#f5d59f")))
	elif total > 0:
		codex_content.add_child(_label("Every treasure found. The shelf is very proud of you.", 16, Color("#f5d59f")))


## The active input for the how-to view: a pad event wins, then a touch tap or
## a touch handheld before any key or mouse press, else keyboard and mouse.
func active_device() -> String:
	if is_instance_valid(explorer):
		if not explorer.input_device_seen:
			return "touch" if explorer.touch_mode else "keyboard_mouse"
		return explorer.input_device
	return "pad" if pad_active else "keyboard_mouse"


func _render_how_to() -> void:
	var device := codex_device
	var titles := {"keyboard_mouse": "Controls for: Keyboard and mouse", "pad": "Controls for: Controller", "touch": "Controls for: Touch"}
	var rows := {
		"keyboard_mouse": [
			"✦  Zap — click or E",
			"↻  Tool — Q",
			"♪  Listen again — R",
			"▤  Codex — C",
			"Ⅱ  Pause — Esc",
			"Walk with the arrow keys or WASD.",
			"Look around with the mouse.",
		],
		"pad": [
			"✦  Zap — X",
			"↻  Tool — B",
			"♪  Listen again — Y",
			"▤  Codex — LB",
			"Ⅱ  Pause — Start",
			"Walk with the left stick.",
			"Look around with the right stick.",
		],
		"touch": [
			"✦  Zap — the big star",
			"↻  Tool — the round arrow",
			"♪  Listen again — the note button",
			"▤  Codex — the book button",
			"Ⅱ  Pause — the pause button",
			"Walk with the thumb pad.",
			"Look around by dragging.",
		],
	}
	codex_content.add_child(_label(str(titles.get(device, titles.keyboard_mouse)), 17, Color("#f5d59f")))
	for line: String in rows.get(device, rows.keyboard_mouse):
		codex_content.add_child(_label(line, 18, Color("#fff8ea")))
	codex_content.add_child(_label("There is no wrong answer that takes a star away. Honey will wait for you.", 16, Color("#f5d59f")))


func _close_codex() -> void:
	if is_instance_valid(codex):
		codex.hide()
		codex.z_index = 10
	open_modals.erase(codex)
	# Control returns only when nothing else is still up. A gate under the Codex
	# keeps the child in the grown-up corner; before piece 253 the Codex handed
	# play back with that card still on screen.
	if codex_was_active and open_modals.is_empty() and is_instance_valid(explorer):
		explorer.set_active(true)


func celebration_book_open() -> bool:
	return is_instance_valid(celebration_book) and celebration_book.visible


func show_celebration_book() -> void:
	if not explorer.active or modal_open():
		return
	if not is_instance_valid(celebration_book):
		celebration_book = _modal()
		var stack := VBoxContainer.new()
		stack.custom_minimum_size.x = clampf(size.x - 78.0, 220.0, 416.0)
		stack.add_theme_constant_override("separation", 11)
		celebration_book.add_child(stack)
		var cover := _label("★   The Wishing Lights", 31, Color("#ffdc95"))
		cover.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(cover)
		var greeting := _label("Thank you for bringing the light home.", 22, Color("#fff0d7"))
		greeting.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(greeting)
		celebration_totals = _label("", 17, Color("#e2c3e6"))
		celebration_totals.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(celebration_totals)
		var note := _label("Return lanterns wake on each island once the Star Tree wakes.\nCome back and zap them to light them.", 15, Color("#e3c5d9"))
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(note)
		stack.add_child(HSeparator.new())
		stack.add_child(_label("Created by kidseib and the Starlight Hollow team", 16, Color("#fff0d7")))
		stack.add_child(_label("Godot Engine · Kokoro voice synthesis", 16, Color("#e3c5d9")))
		stack.add_child(_label("See the download for full asset credits.", 16, Color("#e3c5d9")))
		celebration_return = _button(stack, "Keep exploring", close_celebration_book)
	celebration_totals.text = "Starberries found: %d of %d\nDiscoveries found: %d of %d\nReturn lanterns lit: %d of %d" % [
		save.stars.size(), save.content.star_order.size(),
		save.discoveries.size(), save.discovery_total(),
		save.lantern_count(), save.lantern_total(),
	]
	_open_modal(celebration_book)
	intro_shade.show()
	explorer.set_active(false)
	celebration_return.grab_focus()


func close_celebration_book() -> void:
	if celebration_book_open():
		celebration_book.hide()
		celebration_book.z_index = 10
		open_modals.erase(celebration_book)
		intro_shade.hide()
		if open_modals.is_empty():
			explorer.set_active(true)


func ending_card_open() -> bool:
	return is_instance_valid(ending_card) and ending_card.visible


## 643: the story's closing card. One card, plain words, no control names in the
## text; it closes on its button, on cancel, or by itself after `seconds` so the
## title always comes back even if nobody presses anything.
func show_ending_card(seconds: float) -> void:
	if not is_instance_valid(ending_card):
		ending_card = _modal()
		var card_width := clampf(size.x - 78.0, 220.0, 416.0)
		var stack := VBoxContainer.new()
		stack.custom_minimum_size.x = card_width
		stack.add_theme_constant_override("separation", 11)
		ending_card.add_child(stack)
		var cover := _label("✦   Starlight Hollow   ✦", 31, Color("#ffdc95"))
		cover.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(cover)
		var greeting := _label("Every lantern is lit. The night is soft now.", 22, Color("#fff0d7"))
		greeting.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		greeting.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# 645: give the wrapped labels their real width before the panel's first
		# reset_size(). With width 0 the wrapped labels measured one character per
		# line, the panel's minimum height grew to 2471 px, and after it was
		# centred the labels sat above the top edge (y -891 at 1200x690).
		greeting.custom_minimum_size.x = card_width
		stack.add_child(greeting)
		var thanks := _label("You brought the light home. Come back any time.", 17, Color("#e2c3e6"))
		thanks.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		thanks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		thanks.custom_minimum_size.x = card_width
		stack.add_child(thanks)
		ending_card_return = _button(stack, "Back to the title", close_ending_card)
		_open_modal(ending_card)
		_refit_ending_card.call_deferred()
		intro_shade.show()
		explorer.set_active(false)
		ending_card_left = seconds
		if is_instance_valid(ending_card_return):
			ending_card_return.grab_focus()


## 645: one frame after the card opens the wrapped labels have their real
## widths and heights; re-fit the panel to that content and centre it again so
## the whole card stays inside the viewport (it is never wider than 460 px and
## its height is now the sum of its own lines, not 2471 px).
func _refit_ending_card() -> void:
	await get_tree().process_frame
	if not is_instance_valid(ending_card) or not ending_card.visible:
		return
	ending_card.reset_size()
	_center_modal(ending_card)



func close_ending_card() -> void:
	if not ending_card_open():
		return
	ending_card.hide()
	ending_card.z_index = 10
	open_modals.erase(ending_card)
	intro_shade.hide()
	ending_card_left = 0.0
	ending_card_closed.emit()


func _modal() -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel(Color("#24253dfc"), Color("#e9bc79")))
	add_child(panel)
	panel.set_anchors_preset(Control.PRESET_TOP_LEFT)
	panel.hide()
	return panel


func _open_modal(panel: PanelContainer) -> void:
	start_card.hide()
	panel.show()
	panel.reset_size()
	_center_modal(panel)
	_center_modal.call_deferred(panel)
	# Draw order follows open order, so the card the child sees on top is the
	# one the cancel press closes.
	open_modals.erase(panel)
	open_modals.append(panel)
	panel.z_index = 10 + open_modals.size()


func _close_modal(panel: PanelContainer) -> void:
	panel.hide()
	panel.z_index = 10
	open_modals.erase(panel)
	# The card under it keeps its own screen: showing the pause card here would
	# put a menu behind a card that is still up.
	if open_modals.is_empty():
		start_card.show()
	elif is_instance_valid(open_modals.back()):
		_focus_first(open_modals.back())


func _button(root: Control, text: String, action: Callable) -> Button:
	var button := Button.new()
	# A pad's A press never reaches a release-mode button through the GUI, so a
	# child holding only a controller could not press anything. Press mode is
	# also the quicker feel: the button answers the moment the thumb moves.
	button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	button.text = text
	button.custom_minimum_size.y = 37
	root.add_child(button)
	button.pressed.connect(action)
	return button


func _toggle(root: Control, text: String, value: bool, update: Callable, key: String) -> void:
	var check := CheckButton.new()
	check.text = text
	check.button_pressed = value
	root.add_child(check)
	check.toggled.connect(func(enabled: bool) -> void:
		update.call(enabled)
		_store_setting(key, enabled)
	)


func _slider(root: Control, text: String, low: float, high: float, value: float, update: Callable, key: String) -> void:
	var row := HBoxContainer.new()
	root.add_child(row)
	var label := _label(text, 17, Color.WHITE)
	label.custom_minimum_size.x = 175
	row.add_child(label)
	var track := HSlider.new()
	track.custom_minimum_size.x = 160
	track.min_value = low
	track.max_value = high
	track.step = 0.05
	track.value = value
	row.add_child(track)
	track.value_changed.connect(func(amount: float) -> void:
		update.call(amount)
		_store_setting(key, amount)
	)


func _store_setting(key: String, value: Variant) -> void:
	settings.set_value("comfort", key, value)
	var settings_path := StoragePaths.settings_path(save.profile)
	StoragePaths.ensure_parent(settings_path)
	settings.save(settings_path)


func _center_modal(panel: PanelContainer) -> void:
	panel.position = (size - panel.size) * 0.5
