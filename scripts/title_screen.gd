extends Control

const NIGHT := Color("#172638")
const MOON := Color("#f8e6bd")
const WARM := Color("#f5d399")


func _ready() -> void:
	_build_menu()


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), NIGHT)
	draw_circle(Vector2(size.x * 0.79, size.y * 0.2), 64.0, Color("#f8e6bd", 0.12))
	draw_circle(Vector2(size.x * 0.79, size.y * 0.2), 47.0, MOON)
	draw_circle(Vector2(size.x * 0.805, size.y * 0.183), 4.0, Color("#e0cba6"))
	draw_circle(Vector2(size.x * 0.77, size.y * 0.23), 3.0, Color("#e0cba6"))
	for i in 28:
		var x := fposmod(float(i) * 157.0 + 29.0, size.x)
		var y := fposmod(float(i) * 79.0 + 17.0, size.y * 0.67)
		draw_circle(Vector2(x, y), 1.5 if i % 4 == 0 else 1.0, Color("#f9e9c7", 0.58))
	_draw_tree_line(size, size.y * 0.72, Color("#20364a"), 90.0, 12.0)
	_draw_tree_line(size, size.y * 0.84, Color("#1b3043"), 115.0, 16.0)
	draw_rect(Rect2(0, size.y * 0.88, size.x, size.y * 0.12), Color("#172638"))
	for i in 10:
		var x := 42.0 + float(i) * size.x / 9.0
		draw_circle(Vector2(x, size.y * 0.91 + sin(float(i) * 2.2) * 7.0), 3.0, Color("#f4ce8d", 0.62))


func _draw_tree_line(size: Vector2, top: float, color: Color, spacing: float, height: float) -> void:
	for i in int(size.x / spacing) + 2:
		var x := float(i) * spacing - 30.0
		var y := top + sin(float(i) * 1.9) * 10.0
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(x - height, size.y),
				Vector2(x, y),
				Vector2(x + height, size.y)
			]),
			color
		)


func _build_menu() -> void:
	var stack := VBoxContainer.new()
	stack.anchor_left = 0.5
	stack.anchor_top = 0.5
	stack.anchor_right = 0.5
	stack.anchor_bottom = 0.5
	stack.offset_left = -228.0
	stack.offset_top = -166.0
	stack.offset_right = 228.0
	stack.offset_bottom = 178.0
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 13)
	add_child(stack)

	var eyebrow := _make_label("A MOONLIT FOREST WALK", 14, Color("#c7d4d7"))
	eyebrow.add_theme_color_override("font_color", Color("#c7d4d7"))
	stack.add_child(eyebrow)

	var title := _make_label("Lantern Lane", 58, WARM)
	stack.add_child(title)

	var subtitle := _make_label("A little fox. A long way home. A forest full of friends.", 17, Color("#e7e0d1"))
	stack.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 10.0)
	stack.add_child(spacer)

	var start_button := Button.new()
	start_button.text = "  Begin your walk  "
	start_button.custom_minimum_size = Vector2(230.0, 52.0)
	start_button.add_theme_font_size_override("font_size", 19)
	start_button.add_theme_color_override("font_color", Color("#2d3940"))
	start_button.add_theme_color_override("font_hover_color", Color("#24323a"))
	start_button.add_theme_stylebox_override("normal", _button_style(Color("#f4cf94")))
	start_button.add_theme_stylebox_override("hover", _button_style(Color("#ffe0ae")))
	start_button.add_theme_stylebox_override("pressed", _button_style(Color("#eabb7b")))
	start_button.pressed.connect(GameFlow.start_new_walk)
	stack.add_child(start_button)

	var controls := _make_label("WASD / arrows to wander     SHIFT or J to hop     SPACE to light", 13, Color("#c0cbd0"))
	controls.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(controls)

	var footer := _make_label("No rush. The woods will wait for you.", 13, Color("#92a5ad"))
	stack.add_child(footer)


func _make_label(text: String, size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_shadow_color", Color("#101a28", 0.65))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)
	return label


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 15
	style.corner_radius_top_right = 15
	style.corner_radius_bottom_left = 15
	style.corner_radius_bottom_right = 15
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 10.0
	style.content_margin_bottom = 10.0
	return style
