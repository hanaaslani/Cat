extends Control
## Welcome screen for Whisker Home.
## Builds its UI in code: a cozy background, the title, a cat you can tap,
## and a Play button (the next screens come in later steps).

const CAT_TEX: Texture2D = preload("res://assets/cat.svg")
const CAT_HAPPY_TEX: Texture2D = preload("res://assets/cat_happy.svg")
const HEART_TEX: Texture2D = preload("res://assets/heart.svg")
const PAW_TEX: Texture2D = preload("res://assets/paw.svg")

const COLOR_BG_TOP := Color("#FFE9D6")
const COLOR_BG_BOTTOM := Color("#FFC9C9")
const COLOR_TEXT := Color("#6B3A22")
const COLOR_BUTTON := Color("#FF8A5B")
const COLOR_BUTTON_PRESSED := Color("#E86F42")

const MEOWS := ["Meow!", "Mrrp?", "Purr...", "Mew!", "Prrrt!"]

var _cat_holder: Control
var _cat: TextureRect
var _bubble: Label
var _hint: Label
var _toast: Label
var _breath_tween: Tween
var _happy_until := 0.0
var _taps := 0


func _ready() -> void:
	_build_background_paws()
	_build_layout()
	_start_breathing()
	_schedule_blink()


func _draw() -> void:
	# Soft vertical gradient background.
	var steps := 48
	var h := size.y / steps
	for i in steps:
		var c := COLOR_BG_TOP.lerp(COLOR_BG_BOTTOM, float(i) / float(steps - 1))
		draw_rect(Rect2(0, i * h, size.x, h + 1.0), c)
	# A warm "floor" glow under the cat.
	draw_circle(Vector2(size.x * 0.5, size.y * 1.05), size.x * 0.75, Color(1, 1, 1, 0.25))


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		queue_redraw()


func _build_background_paws() -> void:
	# Faint paw prints scattered in the background.
	var spots := [
		Vector2(0.10, 0.08), Vector2(0.85, 0.14), Vector2(0.18, 0.30),
		Vector2(0.88, 0.42), Vector2(0.08, 0.62), Vector2(0.80, 0.70),
		Vector2(0.22, 0.88), Vector2(0.90, 0.92),
	]
	for i in spots.size():
		var paw := TextureRect.new()
		paw.texture = PAW_TEX
		paw.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		paw.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		paw.size = Vector2(90, 90)
		paw.pivot_offset = paw.size * 0.5
		paw.rotation = deg_to_rad(-30.0 + 20.0 * (i % 4))
		paw.modulate = Color(1, 1, 1, 0.35)
		paw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paw.set_anchors_preset(Control.PRESET_TOP_LEFT)
		paw.anchor_left = spots[i].x
		paw.anchor_right = spots[i].x
		paw.anchor_top = spots[i].y
		paw.anchor_bottom = spots[i].y
		paw.offset_left = -45
		paw.offset_right = 45
		paw.offset_top = -45
		paw.offset_bottom = 45
		add_child(paw)


func _build_layout() -> void:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	margin.add_theme_constant_override("margin_top", 140)
	margin.add_theme_constant_override("margin_bottom", 110)
	add_child(margin)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 24)
	margin.add_child(box)

	var title := _make_label("Whisker Home", 120, COLOR_TEXT)
	title.add_theme_color_override("font_outline_color", Color.WHITE)
	title.add_theme_constant_override("outline_size", 28)
	box.add_child(title)

	box.add_child(_make_label("Your cozy cat companion", 48, COLOR_TEXT.lightened(0.2)))

	# The cat, inside a holder so we can float hearts and a speech bubble around it.
	_cat_holder = Control.new()
	_cat_holder.custom_minimum_size = Vector2(0, 900)
	_cat_holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_cat_holder.mouse_filter = Control.MOUSE_FILTER_STOP
	_cat_holder.gui_input.connect(_on_cat_input)
	box.add_child(_cat_holder)

	_cat = TextureRect.new()
	_cat.texture = CAT_TEX
	_cat.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_cat.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_cat.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cat.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cat_holder.add_child(_cat)
	_cat.resized.connect(func() -> void: _cat.pivot_offset = Vector2(_cat.size.x * 0.5, _cat.size.y))

	_bubble = _make_label("", 54, COLOR_TEXT)
	var bubble_style := StyleBoxFlat.new()
	bubble_style.bg_color = Color.WHITE
	bubble_style.set_corner_radius_all(40)
	bubble_style.content_margin_left = 36
	bubble_style.content_margin_right = 36
	bubble_style.content_margin_top = 16
	bubble_style.content_margin_bottom = 16
	bubble_style.shadow_color = Color(0, 0, 0, 0.12)
	bubble_style.shadow_size = 10
	_bubble.add_theme_stylebox_override("normal", bubble_style)
	_bubble.modulate.a = 0.0
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cat_holder.add_child(_bubble)

	_hint = _make_label("Tap the kitty!", 42, COLOR_TEXT.lightened(0.3))
	box.add_child(_hint)

	var play := Button.new()
	play.text = "Play"
	play.custom_minimum_size = Vector2(520, 150)
	play.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	play.add_theme_font_size_override("font_size", 64)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		play.add_theme_color_override(state, Color.WHITE)
	play.add_theme_stylebox_override("normal", _button_style(COLOR_BUTTON))
	play.add_theme_stylebox_override("hover", _button_style(COLOR_BUTTON))
	play.add_theme_stylebox_override("focus", _button_style(COLOR_BUTTON))
	play.add_theme_stylebox_override("pressed", _button_style(COLOR_BUTTON_PRESSED))
	play.pressed.connect(_on_play_pressed)
	box.add_child(play)

	# Small toast message near the bottom.
	_toast = _make_label("", 40, Color.WHITE)
	var toast_style := StyleBoxFlat.new()
	toast_style.bg_color = Color(0.42, 0.23, 0.13, 0.85)
	toast_style.set_corner_radius_all(30)
	toast_style.content_margin_left = 30
	toast_style.content_margin_right = 30
	toast_style.content_margin_top = 14
	toast_style.content_margin_bottom = 14
	_toast.add_theme_stylebox_override("normal", toast_style)
	_toast.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_toast.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_toast.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_toast.offset_bottom = -40
	_toast.modulate.a = 0.0
	_toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_toast)

	var version := _make_label("v" + str(ProjectSettings.get_setting("application/config/version", "0.1.0")), 28, COLOR_TEXT.lightened(0.45))
	version.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	version.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	version.grow_vertical = Control.GROW_DIRECTION_BEGIN
	version.offset_right = -24
	version.offset_bottom = -12
	add_child(version)


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(75)
	style.border_color = color.darkened(0.25)
	style.border_width_bottom = 10
	style.shadow_color = Color(0, 0, 0, 0.15)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0, 6)
	return style


# --- Cat animation -----------------------------------------------------------

func _start_breathing() -> void:
	_breath_tween = create_tween().set_loops()
	_breath_tween.tween_property(_cat, "scale", Vector2(1.02, 0.985), 1.4).set_trans(Tween.TRANS_SINE)
	_breath_tween.tween_property(_cat, "scale", Vector2.ONE, 1.4).set_trans(Tween.TRANS_SINE)


func _schedule_blink() -> void:
	await get_tree().create_timer(randf_range(2.5, 5.0)).timeout
	if _now() >= _happy_until:
		_cat.texture = CAT_HAPPY_TEX
		await get_tree().create_timer(0.15).timeout
		if _now() >= _happy_until:
			_cat.texture = CAT_TEX
	_schedule_blink()


func _on_cat_input(event: InputEvent) -> void:
	var tapped := false
	if event is InputEventScreenTouch and event.pressed:
		tapped = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tapped = true
	if tapped:
		_pet_cat()


func _pet_cat() -> void:
	_taps += 1
	_happy_until = _now() + 1.2
	_cat.texture = CAT_HAPPY_TEX
	Input.vibrate_handheld(30)

	# Squish and bounce back.
	var squish := create_tween()
	squish.tween_property(_cat, "scale", Vector2(1.08, 0.9), 0.08)
	squish.tween_property(_cat, "scale", Vector2(0.96, 1.06), 0.12)
	squish.tween_property(_cat, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	for i in 3:
		_spawn_heart(i * 0.08)
	_show_bubble(MEOWS[randi() % MEOWS.size()])

	if _taps == 1:
		create_tween().tween_property(_hint, "modulate:a", 0.0, 0.4)

	get_tree().create_timer(1.25).timeout.connect(func() -> void:
		if _now() >= _happy_until:
			_cat.texture = CAT_TEX
	)


func _spawn_heart(delay: float) -> void:
	var heart := TextureRect.new()
	heart.texture = HEART_TEX
	heart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	heart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	heart.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var s := randf_range(70.0, 110.0)
	heart.size = Vector2(s, s)
	heart.pivot_offset = heart.size * 0.5
	var area := _cat_holder.size
	var start := Vector2(area.x * randf_range(0.3, 0.7) - s * 0.5, area.y * 0.25)
	heart.position = start
	heart.modulate.a = 0.0
	heart.rotation = deg_to_rad(randf_range(-20.0, 20.0))
	_cat_holder.add_child(heart)

	var t := create_tween().set_parallel()
	t.tween_property(heart, "modulate:a", 1.0, 0.15).set_delay(delay)
	t.tween_property(heart, "position", start + Vector2(randf_range(-120.0, 120.0), -320.0), 1.1).set_delay(delay).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(heart, "modulate:a", 0.0, 0.4).set_delay(delay + 0.7)
	t.chain().tween_callback(heart.queue_free)


func _show_bubble(text: String) -> void:
	_bubble.text = text
	_bubble.reset_size()
	var area := _cat_holder.size
	_bubble.position = Vector2(area.x * 0.72 - _bubble.size.x * 0.5, area.y * 0.02)
	_bubble.pivot_offset = _bubble.size * 0.5
	_bubble.scale = Vector2(0.6, 0.6)
	var t := create_tween()
	t.set_parallel()
	t.tween_property(_bubble, "modulate:a", 1.0, 0.12)
	t.tween_property(_bubble, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.chain().tween_property(_bubble, "modulate:a", 0.0, 0.3).set_delay(0.9)


func _on_play_pressed() -> void:
	Input.vibrate_handheld(20)
	_show_toast("Coming soon: choose your cat!")


func _show_toast(text: String) -> void:
	_toast.text = text
	_toast.reset_size()
	_toast.offset_left = -_toast.size.x * 0.5
	_toast.offset_right = _toast.size.x * 0.5
	var t := create_tween()
	t.tween_property(_toast, "modulate:a", 1.0, 0.2)
	t.tween_interval(1.8)
	t.tween_property(_toast, "modulate:a", 0.0, 0.4)


func _now() -> float:
	return Time.get_ticks_msec() / 1000.0
