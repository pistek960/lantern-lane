extends Control


func _ready() -> void:
	_build_ending()


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("#172638"))
	draw_circle(Vector2(size.x * 0.5, size.y * 0.41), 190.0, Color("#f8dea8", 0.045))
	draw_circle(Vector2(size.x * 0.5, size.y * 0.41), 138.0, Color("#f8dea8", 0.07))
	for i in 42:
		var x := fposmod(float(i) * 157.0 + 29.0, size.x)
		var y := fposmod(float(i) * 79.0 + 17.0, size.y * 0.8)
		draw_circle(Vector2(x, y), 1.4 if i % 4 == 0 else 0.9, Color("#f9e9c7", 0.5))
	draw_rect(Rect2(0.0, size.y * 0.86, size.x, size.y * 0.14), Color("#1c3041"))
	for i in 13:
		var x := float(i) * size.x / 12.0
		draw_colored_polygon(
			PackedVector2Array([
				Vector2(x - 45.0, size.y),
				Vector2(x, size.y * 0.72 + sin(float(i) * 1.6) * 12.0),
				Vector2(x + 45.0, size.y)
			]),
			Color("#20364a")
		)


func _build_ending() -> void:
	var stack := VBoxContainer.new()
	stack.anchor_left = 0.5
	stack.anchor_top = 0.5
	stack.anchor_right = 0.5
	stack.anchor_bottom = 0.5
	stack.offset_left = -300.0
	stack.offset_top = -145.0
	stack.offset_right = 300.0
	stack.offset_bottom = 150.0
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 14)
	add_child(stack)

	var title := Label.new()
	title.text = "You walked home"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 44)
	title.add_theme_color_override("font_color", Color("#f5d399"))
	stack.add_child(title)

	var message := Label.new()
	message.text = "Every little light made the forest feel a bit more like home."
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.add_theme_font_size_override("font_size", 17)
	message.add_theme_color_override("font_color", Color("#e7e0d1"))
	stack.add_child(message)

	var total := Label.new()
	total.text = "%d mushroom lanterns are glowing tonight." % GameFlow.total_lanterns_lit
	total.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	total.add_theme_font_size_override("font_size", 15)
	total.add_theme_color_override("font_color", Color("#c0cbd0"))
	stack.add_child(total)

	var replay := Button.new()
	replay.text = "  Take another little walk  "
	replay.custom_minimum_size = Vector2(245.0, 50.0)
	replay.add_theme_font_size_override("font_size", 17)
	replay.add_theme_color_override("font_color", Color("#2d3940"))
	replay.add_theme_stylebox_override("normal", _button_style(Color("#f4cf94")))
	replay.add_theme_stylebox_override("hover", _button_style(Color("#ffe0ae")))
	replay.pressed.connect(GameFlow.start_new_walk)
	stack.add_child(replay)

	var note := Label.new()
	note.text = "A quiet evening, just as it should be."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_font_size_override("font_size", 13)
	note.add_theme_color_override("font_color", Color("#92a5ad"))
	stack.add_child(note)


func _button_style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 14
	style.corner_radius_top_right = 14
	style.corner_radius_bottom_left = 14
	style.corner_radius_bottom_right = 14
	style.content_margin_top = 9.0
	style.content_margin_bottom = 9.0
	return style
