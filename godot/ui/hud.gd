extends Control

signal entered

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
var caption_time := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	intro_shade = ColorRect.new()
	intro_shade.color = Color("#14152a50")
	add_child(intro_shade)
	intro_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	intro_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE

	start_card = PanelContainer.new()
	start_card.add_theme_stylebox_override("panel", _panel(Color("#22263deb"), Color("#f0c883")))
	add_child(start_card)
	start_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	start_card.offset_left = 54
	start_card.offset_top = -133
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 12)
	start_card.add_child(stack)
	title = _label("SUNBEAM MEADOW", 17, Color("#f5c98c"))
	stack.add_child(title)
	heading = _label("Starlight Hollow", 44, Color("#fff8ea"))
	stack.add_child(heading)
	enter_button = Button.new()
	enter_button.text = "Explore"
	enter_button.custom_minimum_size = Vector2(0, 56)
	enter_button.add_theme_font_size_override("font_size", 26)
	enter_button.add_theme_color_override("font_color", Color("#252642"))
	enter_button.add_theme_color_override("font_hover_color", Color("#252642"))
	enter_button.add_theme_color_override("font_pressed_color", Color("#252642"))
	enter_button.add_theme_stylebox_override("normal", _panel(Color("#ffcc85"), Color("#ffdc9b"), 13))
	enter_button.add_theme_stylebox_override("hover", _panel(Color("#ffe3aa"), Color("#fff1d0"), 13))
	enter_button.add_theme_stylebox_override("pressed", _panel(Color("#edac6e"), Color("#fff1d0"), 13))
	enter_button.pressed.connect(func() -> void: entered.emit())
	stack.add_child(enter_button)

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


func _process(delta: float) -> void:
	var playing := is_instance_valid(explorer) and explorer.active
	if playing:
		caption_time = maxf(0, caption_time - delta)
	caption_card.visible = caption_time > 0 and playing
	if caption_card.visible:
		var width := minf(670, size.x - 36)
		caption_card.size = Vector2(width, 90)
		var bottom := 172.0 if explorer.touch_mode else 60.0
		caption_card.position = Vector2((size.x - width) * 0.5, size.y - bottom - caption_card.size.y)
	queue_redraw()


func show_menu(is_pause: bool) -> void:
	intro_shade.show()
	start_card.show()
	heading.text = "Take a little break" if is_pause else "Starlight Hollow"
	enter_button.text = "Keep exploring" if is_pause else "Explore"


func hide_menu() -> void:
	start_card.hide()
	intro_shade.hide()


func say(line: String, duration: float) -> void:
	caption.text = line
	caption_time = maxf(2.0, duration + 0.35)


func _draw() -> void:
	if not is_instance_valid(explorer) or not explorer.active:
		return
	var center := size * 0.5
	var ink := Color("#25273e")
	var cream := Color("#fff2d2")
	var reticle := Color("#ffd18a") if aiming else cream
	draw_circle(center, 8, ink, true, -1, true)
	draw_circle(center, 5.5, reticle, false, 2.2, true)
	if complete:
		_badge(Vector2(112, 47), "✓  Shapes", 20, Color("#c8f1a5"))
	if explorer.touch_mode:
		var spots := explorer.controls()
		draw_circle(spots.move, 66, Color("#24263d99"), true, -1, true)
		draw_circle(spots.move, 66, cream, false, 2, true)
		draw_circle(Vector2(spots.move) + explorer.thumb * 44, 24, cream, true, -1, true)
		_touch_button(spots.zap, 49, "✦", 40, Color("#ffcc85"))
		_touch_button(spots.jump, 36, "↑", 32, cream)
		_touch_button(spots.replay, 31, "♪", 30, cream)
		_touch_button(spots.pause, 31, "Ⅱ", 25, cream)
	else:
		var hint := "WASD  Walk    •    Mouse  Look    •    Space  Hop    •    Click  Zap    •    R  Listen    •    Esc  Pause"
		if not Input.get_connected_joypads().is_empty():
			hint = "Sticks  Walk / Look    •    A  Hop    •    X  Zap    •    Y  Listen    •    Start  Pause"
		_badge(Vector2(size.x * 0.5, size.y - 28), hint, 16, cream)


func _touch_button(at: Vector2, radius: float, icon: String, font_size: int, color: Color) -> void:
	draw_circle(at, radius, Color("#25273edf"), true, -1, true)
	draw_circle(at, radius, color, false, 2.4, true)
	_text(at, icon, font_size, color)


func _badge(at: Vector2, label: String, font_size: int, color: Color) -> void:
	var width := get_theme_default_font().get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x + 32
	draw_style_box(_panel(Color("#25273edf"), Color("#726582"), 14), Rect2(at - Vector2(width * 0.5, 19), Vector2(width, 38)))
	_text(at, label, font_size, color)


func _text(at: Vector2, label: String, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(font, at + Vector2(-width * 0.5, font.get_ascent(font_size) * 0.48), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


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
